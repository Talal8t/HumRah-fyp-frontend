import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/location_service.dart';

import 'offline_map.dart';

class OfflineLocationPicker extends StatefulWidget {
  final String expectedSessionId;
  final LatLng? initialPoint;
  const OfflineLocationPicker({
    super.key,
    required this.expectedSessionId,
    this.initialPoint,
  });
  @override
  State<OfflineLocationPicker> createState() => _OfflineLocationPickerState();
}

class _OfflineLocationPickerState extends State<OfflineLocationPicker>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  final name = TextEditingController();
  late final locations = LocationService(
    protectedApi: ProtectedApiService(api: api, session: session),
  );
  LatLng? point;
  bool lookingUp = false;
  bool foreground = true;
  int generation = 0;
  String? error;
  @override
  void initState() {
    super.initState();
    point = widget.initialPoint;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) {
      setState(() => foreground = state == AppLifecycleState.resumed);
    }
  }

  Future<void> select(LatLng value) async {
    final version = ++generation;
    setState(() {
      point = value;
      lookingUp = true;
      error = null;
      name.clear();
    });
    try {
      if (await session.getSessionId() != widget.expectedSessionId) {
        throw StateError('Session changed. Reopen this form.');
      }
      final result = await locations.reverseGeocode(value);
      if (!mounted || version != generation) return;
      if (await session.getSessionId() != widget.expectedSessionId) {
        throw StateError('Session changed. Reopen this form.');
      }
      if (!mounted || version != generation) return;
      // Naam local geocoder se lein; tap ki asal coordinates tabdeel na karein.
      name.text = result?.name ?? '';
      if (result == null) {
        error = 'No local address found. Enter a location name.';
      }
    } catch (e) {
      if (mounted && version == generation) {
        setState(() => error = e.toString());
      }
    } finally {
      if (mounted && version == generation) setState(() => lookingUp = false);
    }
  }

  Future<void> confirm() async {
    if (point == null || lookingUp || name.text.trim().isEmpty) return;
    if (await session.getSessionId() != widget.expectedSessionId) {
      if (mounted) setState(() => error = 'Session changed. Reopen this form.');
      return;
    }
    if (!mounted) return;
    Navigator.pop(context, <String, dynamic>{
      'locationName': name.text.trim(),
      'latitude': point!.latitude,
      'longitude': point!.longitude,
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Choose on offline map')),
    body: Column(
      children: [
        Expanded(
          child: foreground
              ? OfflineMap(
                  center: point ?? const LatLng(33.5973, 73.0551),
                  onMapTap: select,
                  markers: point == null
                      ? const []
                      : [
                          OfflineMapMarker(
                            point: point!,
                            color: '#E86A2A',
                            label: 'Selected',
                          ),
                        ],
                )
              : const Center(child: Text('Map paused')),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tap the map to select the exact location.'),
              if (point != null)
                Text(
                  '${point!.latitude.toStringAsFixed(5)}, ${point!.longitude.toStringAsFixed(5)}',
                ),
              if (lookingUp) const LinearProgressIndicator(),
              TextField(
                controller: name,
                maxLength: 200,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Location name'),
              ),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
              FilledButton(
                onPressed:
                    point != null && !lookingUp && name.text.trim().isNotEmpty
                    ? confirm
                    : null,
                child: const Text('Use location'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  @override
  void dispose() {
    generation++;
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    name.dispose();
    super.dispose();
  }
}
