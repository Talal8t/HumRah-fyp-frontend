import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fyp/services/gps_service.dart';
import 'package:fyp/theme/app_colors.dart';

// Temporary screen: sirf device GPS test karna hai.
// Koi location backend ko send nahi hoti.
class GpsTestScreen extends StatefulWidget {
  const GpsTestScreen({super.key});

  @override
  State<GpsTestScreen> createState() => _GpsTestScreenState();
}

class _GpsTestScreenState extends State<GpsTestScreen>
    with WidgetsBindingObserver {
  final gpsService = GpsService();
  StreamSubscription<Position>? positionSubscription;
  Position? position;
  bool isStarting = false;
  bool isTracking = false;
  String? errorMessage;
  int sampleCount = 0;
  // Permission request ke dauran app background ho toh purana start ignore karo.
  int trackingVersion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> startTracking() async {
    if (isStarting || isTracking) return;
    final version = ++trackingVersion;
    setState(() {
      isStarting = true;
      errorMessage = null;
      position = null;
      sampleCount = 0;
    });

    try {
      // User se permission hasil karo.
      await gpsService.checkPermission();
      if (!mounted || version != trackingVersion) return;
      final appState = WidgetsBinding.instance.lifecycleState;
      if (appState != null && appState != AppLifecycleState.resumed) {
        throw StateError('Return to the app and start GPS again.');
      }

      // Har new GPS sample UI mein show karo.
      positionSubscription = gpsService.getPositionStream().listen(
        (Position newPosition) {
          if (!mounted || version != trackingVersion) return;
          setState(() {
            position = newPosition;
            sampleCount++;
          });
        },
        onError: (Object error) {
          if (!mounted || version != trackingVersion) return;
          stopTracking(message: 'GPS unavailable. Check device settings.');
        },
        onDone: () {
          if (!mounted || version != trackingVersion) return;
          stopTracking(message: 'GPS stream ended. Start again if needed.');
        },
      );
      setState(() {
        isTracking = true;
      });
    } catch (e) {
      if (!mounted || version != trackingVersion) return;
      setState(() {
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to start GPS.';
      });
    } finally {
      if (mounted && version == trackingVersion) {
        setState(() {
          isStarting = false;
        });
      }
    }
  }

  // Stream cancel karna zaroori hai, warna GPS active reh sakta hai.
  Future<void> stopTracking({String? message}) async {
    trackingVersion++;
    final subscription = positionSubscription;
    positionSubscription = null;
    if (mounted) {
      setState(() {
        isStarting = false;
        isTracking = false;
        position = null;
        errorMessage = message;
      });
    }
    await subscription?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Background tracking is lecture mein implement nahi kar rahe.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      stopTracking();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    trackingVersion++;
    positionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = position;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('GPS Test'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Local GPS test — no backend upload.'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isStarting
                          ? 'Checking permission...'
                          : isTracking
                          ? 'GPS active'
                          : 'GPS stopped',
                    ),
                    const SizedBox(height: 12),
                    Text('Samples received: $sampleCount'),
                    if (current != null) ...[
                      const SizedBox(height: 12),
                      Text('Latitude: ${current.latitude.toStringAsFixed(6)}'),
                      Text(
                        'Longitude: ${current.longitude.toStringAsFixed(6)}',
                      ),
                      Text(
                        'Accuracy: ${current.accuracy.toStringAsFixed(1)} m',
                      ),
                      // Geolocator speed meters per second mein deta hai.
                      Text(
                        'Speed: ${(current.speed * 3.6).toStringAsFixed(1)} km/h',
                      ),
                      Text('Heading: ${current.heading.toStringAsFixed(1)}°'),
                      Text(
                        'Captured: ${current.timestamp.toUtc().toIso8601String()}',
                      ),
                    ] else if (isTracking)
                      const Text('Waiting for GPS sample...'),
                    if (errorMessage != null)
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
              ),
              onPressed: isStarting || isTracking ? null : startTracking,
              child: const Text('Start GPS'),
            ),
            OutlinedButton(
              onPressed: isStarting || isTracking ? () => stopTracking() : null,
              child: const Text('Stop GPS'),
            ),
          ],
        ),
      ),
    );
  }
}
