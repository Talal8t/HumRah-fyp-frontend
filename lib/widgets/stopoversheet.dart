import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/helpers/route_corridor_validator.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/location_picker.dart';
import 'package:fyp/widgets/routemap.dart';

class StopoverSheet extends StatefulWidget {
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;

  // Original pickup-to-destination road geometry
  final List<LatLng> routePoints;

  final List<Stopover> otherStops;
  final Stopover? initialStopover;

  const StopoverSheet({
    super.key,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.routePoints,
    required this.otherStops,
    this.initialStopover,
  });

  @override
  State<StopoverSheet> createState() => _StopoverSheetState();
}

class _StopoverSheetState extends State<StopoverSheet> {
  late final TextEditingController _nameController;

  PlaceResult? _selectedPlace;
  String? _error;

  @override
  void initState() {
    super.initState();

    final existing = widget.initialStopover;

    _selectedPlace = existing == null
        ? null
        : PlaceResult(
            address: existing.name,
            point: existing.point,
            source: 'existing',
          );

    _nameController = TextEditingController(text: existing?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // =========================================
  // OPEN SEARCH + FULL ROUTE PICKER
  // =========================================

  Future<void> _chooseLocation() async {
    if (widget.routePoints.length < 2) {
      setState(() {
        _error = 'Road route is not ready yet';
      });
      return;
    }

    final result = await Navigator.push<PlaceResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          title: 'Select Stopover',
          initialQuery: _nameController.text,
          initialPlace: _selectedPlace,

          // SAME ROUTE PICKER KO PASS HO RAHI HAI
          routePoints: widget.routePoints,
          routePickupPoint: widget.pickupPoint,
          routeDestinationPoint: widget.destinationPoint,

          // STRICT 500M RULE
          restrictToRoute: true,
          maxDistanceMeters: RouteCorridorValidator.maxDistanceMeters,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _selectedPlace = result;
      _nameController.text = result.address;
      _error = null;
    });
  }

  // =========================================
  // DUPLICATE LOCATION VALIDATION
  // =========================================

  bool _isDuplicate(LatLng point) {
    final distance = Distance();

    // 50m se kam distance par duplicate stop
    if (widget.pickupPoint != null &&
        distance.as(LengthUnit.Meter, point, widget.pickupPoint!) < 50) {
      return true;
    }

    if (widget.destinationPoint != null &&
        distance.as(LengthUnit.Meter, point, widget.destinationPoint!) < 50) {
      return true;
    }

    for (final stop in widget.otherStops) {
      if (distance.as(LengthUnit.Meter, point, stop.point) < 50) {
        return true;
      }
    }

    return false;
  }

  // =========================================
  // SAVE WITH CORRIDOR VALIDATION
  // =========================================

  void _saveStopover() {
    final place = _selectedPlace;
    final name = _nameController.text.trim();

    if (place == null || name.isEmpty) {
      setState(() {
        _error = 'Select a location and enter its name';
      });
      return;
    }

    // Map search aur save dono par validation.
    final measurement = RouteCorridorValidator.measure(
      point: place.point,
      routePoints: widget.routePoints,
    );

    if (measurement == null) {
      setState(() {
        _error = 'Road route unavailable. Cannot save stopover.';
      });
      return;
    }

    if (!measurement.isWithin(RouteCorridorValidator.maxDistanceMeters)) {
      setState(() {
        _error =
            'Stopover is ${measurement.distanceMeters.toStringAsFixed(0)}m '
            'away. Maximum allowed is 500m.';
      });
      return;
    }

    if (_isDuplicate(place.point)) {
      setState(() {
        _error = 'Stopover is too close to another location';
      });
      return;
    }

    // Valid stopover parent screen ko return karo
    Navigator.pop(context, Stopover(name: name, point: place.point));
  }

  // =========================================
  // MAIN UI
  // =========================================

  @override
  Widget build(BuildContext context) {
    final editing = widget.initialStopover != null;

    final previewStops = [
      ...widget.otherStops,
      if (_selectedPlace != null)
        Stopover(name: _selectedPlace!.address, point: _selectedPlace!.point),
    ];

    final measurement = _selectedPlace == null
        ? null
        : RouteCorridorValidator.measure(
            point: _selectedPlace!.point,
            routePoints: widget.routePoints,
          );

    final validDistance =
        measurement != null &&
        measurement.isWithin(RouteCorridorValidator.maxDistanceMeters);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      editing ? 'Edit stopover' : 'Add stopover',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'Select a stopover within 500 meters '
                'of your original road route.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
              ),

              const SizedBox(height: 18),

              // OPEN INTERACTIVE SEARCH PICKER
              InkWell(
                onTap: _chooseLocation,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: AppColors.orange),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedPlace?.address ?? 'Search or pick on map',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Stopover name',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: _nameController,
                onChanged: (_) {
                  setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText: 'e.g. Faizabad Stop',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // FULL ROAD ROUTE PREVIEW
              SizedBox(
                height: 225,
                child: RouteMap(
                  pickupPoint: widget.pickupPoint,
                  destinationPoint: widget.destinationPoint,
                  stopovers: previewStops,

                  // Ab sirf markers nahi, road route bhi
                  routePoints: widget.routePoints,
                ),
              ),

              const SizedBox(height: 12),

              if (measurement != null)
                Row(
                  children: [
                    Icon(
                      validDistance ? Icons.check_circle : Icons.error_outline,
                      size: 18,
                      color: validDistance ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${measurement.distanceMeters.toStringAsFixed(0)}m '
                      'from route',
                      style: TextStyle(
                        color: validDistance ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveStopover,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(editing ? 'Save Changes' : 'Add Stopover'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
