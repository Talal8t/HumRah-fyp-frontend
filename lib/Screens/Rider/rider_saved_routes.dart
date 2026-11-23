import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/rider_screen_layout.dart';
import 'package:fyp/Screens/Rider/rider_search_flow.dart';

class RiderSavedRoutesScreen extends StatefulWidget {
  final RiderRideService service;
  const RiderSavedRoutesScreen({super.key, required this.service});
  @override
  State<RiderSavedRoutesScreen> createState() => _RiderSavedRoutesScreenState();
}

class _RiderSavedRoutesScreenState extends State<RiderSavedRoutesScreen> {
  RiderRideService get service => widget.service;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await service.loadSavedRoutes();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _edit(BuildContext context, SavedRiderRoute? route) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RiderSaveRouteScreen(service: service, route: route),
    ),
  );
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: service,
    builder: (context, _) => RiderPage(
      title: 'Saved Routes',
      children: [
        riderNote('Quickly reuse the routes you travel most. '),
        AppButton(
          title: '+ Save New Route',
          variant: AppButtonVariant.outlined,
          onPressed: () => _edit(context, null),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_error != null)
          TextButton(onPressed: _load, child: Text('$_error\nRetry'))
        else if (service.savedRoutes.isEmpty)
          const RiderCard(
            children: [
              Text(
                'No saved routes yet. Save a route to reuse it for your next search.',
              ),
            ],
          ),
        ...service.savedRoutes.map(
          (route) => RiderCard(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      route.name.isEmpty ? 'Saved Route' : route.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit route',
                    onPressed: () => _edit(context, route),
                    icon: const Icon(Icons.more_horiz),
                  ),
                ],
              ),
              riderInfo('FROM', route.pickup.address),
              riderInfo('TO', route.destination.address),
              AppButton(
                title: 'Find a Ride',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RiderSeatSelectionScreen(
                      service: service,
                      pickup: route.pickup,
                      destination: route.destination,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class RiderSaveRouteScreen extends StatefulWidget {
  final RiderRideService service;
  final SavedRiderRoute? route;
  const RiderSaveRouteScreen({super.key, required this.service, this.route});
  @override
  State<RiderSaveRouteScreen> createState() => _RiderSaveRouteScreenState();
}

class _RiderSaveRouteScreenState extends State<RiderSaveRouteScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.route?.name,
  );
  late PlaceResult? _pickup = widget.route?.pickup;
  late PlaceResult? _destination = widget.route?.destination;
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _select(bool pickup) async {
    final place = await chooseRiderLocation(
      context,
      pickup ? 'Select pickup' : 'Select destination',
      pickup ? _pickup : _destination,
    );
    if (!mounted || place == null) return;
    setState(() {
      if (pickup) {
        _pickup = place;
      } else {
        _destination = place;
      }
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_pickup == null ||
        _destination == null ||
        _pickup!.point == _destination!.point) {
      setState(
        () => _error = 'Select different pickup and destination locations.',
      );
      return;
    }
    await _mutate(
      () => widget.service.saveRoute(
        SavedRiderRoute(
          id:
              widget.route?.id ??
              'DEMO-ROUTE-${DateTime.now().microsecondsSinceEpoch}',
          name: _name.text.trim(),
          pickup: _pickup!,
          destination: _destination!,
        ),
      ),
    );
  }

  Future<void> _mutate(Future<void> Function() action) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Route?'),
        content: const Text('Remove this route from your saved routes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Route'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete Route'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _mutate(() => widget.service.deleteRoute(widget.route!.id));
  }

  @override
  Widget build(BuildContext context) => RiderPage(
    title: widget.route == null ? 'Save Route' : 'Edit Route',
    footer: AppButton(
      title: widget.route == null ? 'Save Route' : 'Save Changes',
      onPressed: _saving ? null : _save,
    ),
    children: [
      riderNote(
        widget.route == null
            ? 'Save a route you travel often for quicker ride searches.'
            : 'Update this saved route or remove it from your saved routes.',
      ),
      RiderCard(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('FROM'),
            subtitle: Text(_pickup?.address ?? 'Select pickup'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _select(true),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('TO'),
            subtitle: Text(_destination?.address ?? 'Select destination'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _select(false),
          ),
        ],
      ),
      TextField(
        controller: _name,
        maxLength: 60,
        decoration: const InputDecoration(
          labelText: 'Route name (optional)',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      riderNote('You can use this route anytime from Saved Routes.'),
      if (_error != null)
        Text(_error!, style: const TextStyle(color: Colors.red)),
      if (widget.route != null)
        TextButton(
          onPressed: _saving ? null : _delete,
          child: const Text('Delete Route'),
        ),
    ],
  );
}

class RiderPreferencesScreen extends StatefulWidget {
  final RiderRideService service;
  const RiderPreferencesScreen({super.key, required this.service});
  @override
  State<RiderPreferencesScreen> createState() => _RiderPreferencesScreenState();
}

class _RiderPreferencesScreenState extends State<RiderPreferencesScreen> {
  late final Set<String> _preferences = Set.of(widget.service.preferences);
  @override
  Widget build(BuildContext context) => RiderPage(
    title: 'Rider Preferences',
    footer: AppButton(
      title: 'Save Preferences',
      onPressed: () {
        if (widget.service is IisRiderRideService) {
          ScaffoldMessenger.of(context).showSnackBar(
            HumrahSnackBar(
              source: 'rider_saved_routes.dart:291',
              content: Text('Preference saving is unavailable on this screen.'),
            ),
          );
          return;
        }
        widget.service.savePreferences(_preferences);
        Navigator.pop(context);
      },
    ),
    children: [
      riderNote(
        'Preferences help match suitable shared journeys. All are optional.',
      ),
      RiderCard(
        children:
            [
                  'Prefer quiet rides',
                  'Prefer conversation',
                  'Prefer non-smoking',
                  'Prefer AC',
                  'Flexible pickup',
                ]
                .map(
                  (label) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(label),
                    value: _preferences.contains(label),
                    onChanged: (selected) => setState(() {
                      if (selected == true) {
                        _preferences.add(label);
                        if (label == 'Prefer quiet rides') {
                          _preferences.remove('Prefer conversation');
                        }
                        if (label == 'Prefer conversation') {
                          _preferences.remove('Prefer quiet rides');
                        }
                      } else {
                        _preferences.remove(label);
                      }
                    }),
                  ),
                )
                .toList(),
      ),
      riderNote(
        'Preferences are saved for this session and filter the sample ride matches. Actual matches require the backend.',
      ),
    ],
  );
}
