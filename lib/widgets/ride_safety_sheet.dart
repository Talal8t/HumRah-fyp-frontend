import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/safety_service.dart';

import 'report_issue_sheet.dart';
import 'journey_sharing_sheet.dart';

import 'package:fyp/services/journey_sharing_service.dart';

// Driver aur Rider dono aik hi safety sheet use karenge.
class RideSafetySheet extends StatefulWidget {
  final int rideId;
  final int? bookingId;
  final SafetyService safetyService;
  final bool Function() journeyStillValid;

  const RideSafetySheet({
    super.key,
    required this.rideId,
    this.bookingId,
    required this.safetyService,
    required this.journeyStillValid,
  });

  @override
  State<RideSafetySheet> createState() => _RideSafetySheetState();
}

class _RideSafetySheetState extends State<RideSafetySheet> {
  static const accent = Color(0xFFE86A2A);
  static const pageColor = Color(0xFFF6F4F0);
  static const danger = Color(0xFFB42318);

  bool includeLocation = false;
  bool busy = false;
  bool openingReport = false;
  bool accessLost = false;
  bool mayHaveBeenSent = false;
  String? eventId;
  double? latitude;
  double? longitude;
  String? error;
  String? locationNotice;
  Map<String, dynamic>? result;

  // Aik dafa GPS hasil karo. Permission na ho to emergency record delay na karo.
  // Yahan background tracking ya nayi permission request nahi karni.
  Future<Position?> readPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  bool get foreground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  Future<void> verifyAccess() async {
    await widget.safetyService.verifySession();
    if (!mounted || !widget.journeyStillValid()) {
      throw SessionChangedException();
    }
  }

  // Report form ko isi authenticated journey ke saath open karo.
  Future<void> openReport() async {
    if (openingReport || busy || accessLost || mayHaveBeenSent || !foreground) {
      return;
    }
    setState(() => openingReport = true);
    try {
      await verifyAccess();
      if (!mounted || !foreground) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: Colors.white,
        builder: (_) => ReportIssueSheet(
          rideId: widget.rideId,
          bookingId: widget.bookingId,
          safetyService: widget.safetyService,
          journeyStillValid: widget.journeyStillValid,
        ),
      );
      await verifyAccess();
    } on SessionChangedException {
      if (mounted) {
        setState(() {
          accessLost = true;
          result = null;
          error = 'Journey or session changed. Reopen your journey.';
        });
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Unable to open report form.');
    } finally {
      if (mounted) setState(() => openingReport = false);
    }
  }

  // Share sheet mein existing authenticated API aur journey context use karo.
  Future<void> openSharing() async {
    if (openingReport || busy || accessLost || mayHaveBeenSent || !foreground) {
      return;
    }
    setState(() => openingReport = true);
    try {
      await verifyAccess();
      if (!mounted || !foreground) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: Colors.white,
        builder: (_) => JourneySharingSheet(
          service: JourneySharingService(
            protectedApi: widget.safetyService.protectedApi,
            expectedSessionId: widget.safetyService.expectedSessionId,
          ),
          rideId: widget.rideId,
          bookingId: widget.bookingId,
          journeyStillValid: widget.journeyStillValid,
        ),
      );
      await verifyAccess();
    } on SessionChangedException {
      if (mounted) {
        setState(() {
          accessLost = true;
          result = null;
          error = 'Journey or session changed. Reopen your journey.';
        });
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Unable to open journey sharing.');
    } finally {
      if (mounted) setState(() => openingReport = false);
    }
  }

  // Retry par UUID aur GPS payload bilkul same rehna chahiye.
  Future<void> recordSos() async {
    if (busy || openingReport || result != null || accessLost || !foreground) {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await verifyAccess();
      if (eventId == null) {
        final id = widget.safetyService.newEventId();
        Position? position;
        if (includeLocation) position = await readPosition();
        if (!mounted) return;
        // Event ID aur payload aik saath freeze karna hai.
        eventId = id;
        latitude = position?.latitude;
        longitude = position?.longitude;
        if (includeLocation && position == null) {
          locationNotice = 'GPS unavailable. Recording without coordinates.';
        } else if (position != null) {
          locationNotice = 'Current GPS coordinates included.';
        } else {
          locationNotice = 'Location not included.';
        }
      }
      await verifyAccess();
      if (!foreground) {
        if (mounted) setState(() => error = 'Return to the app to continue.');
        return;
      }
      // Network error aaye to yeh mumkin hai ke server ne record save kar diya ho.
      mayHaveBeenSent = true;
      final data = await widget.safetyService.sendSos(
        rideId: widget.rideId,
        bookingId: widget.bookingId,
        clientEventId: eventId!,
        latitude: latitude,
        longitude: longitude,
      );
      await verifyAccess();
      if (!mounted) return;
      setState(() {
        result = data;
        mayHaveBeenSent = false;
      });
    } on SessionChangedException {
      if (mounted) {
        setState(() {
          accessLost = true;
          result = null;
          error = 'Journey or session changed. Reopen your journey.';
        });
      }
    } on ApiResponseException catch (e) {
      if (mounted) {
        setState(() {
          accessLost = e.accessDenied;
          // Response ki uncertainty mein sirf wohi event retry ho sakta hai.
          error = '${e.message} Recording has not been confirmed.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error =
              'Recording could not be confirmed. No emergency call was made.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recorded = result != null;
    return PopScope(
      canPop: !busy && !openingReport && !mayHaveBeenSent,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ride Safety',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              const Text(
                'Record a safety concern or emergency incident for this journey.',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: pageColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Current ride #${widget.rideId}'
                  '${widget.bookingId == null ? '' : ' · Booking #${widget.bookingId}'}',
                ),
              ),
              if (!accessLost && !mayHaveBeenSent) ...[
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.share_outlined, color: accent),
                  title: const Text('Share Ride'),
                  subtitle: const Text('Create a temporary journey link.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: busy || openingReport ? null : openSharing,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined, color: accent),
                  title: const Text('Report a Problem'),
                  subtitle: const Text('Save a concern about this ride.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: busy || openingReport ? null : openReport,
                ),
                const Divider(),
              ],
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 34,
                backgroundColor: recorded ? const Color(0xFFE4F1E6) : danger,
                child: recorded
                    ? const Icon(
                        Icons.check,
                        size: 36,
                        color: Color(0xFF278347),
                      )
                    : const Text(
                        'SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                recorded ? 'SOS recorded' : 'Emergency SOS',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'This action records an incident only. It does not call emergency services or send an SMS. If you are in immediate danger, seek emergency assistance directly.',
                style: TextStyle(color: danger),
              ),
              if (!recorded && !accessLost)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: accent,
                  value: includeLocation,
                  onChanged: busy || openingReport || eventId != null
                      ? null
                      : (value) {
                          setState(() => includeLocation = value == true);
                        },
                  title: const Text('Include my current GPS location'),
                  subtitle: const Text('If already permitted and available.'),
                ),
              if (locationNotice != null) Text(locationNotice!),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: const TextStyle(color: danger)),
              ],
              if (recorded) ...[
                const SizedBox(height: 12),
                Text('Event ID: ${result!['eventId']}'),
                if (result!['emergencyServicesContacted'] == false)
                  const Text(
                    'Emergency services have not been contacted.',
                    style: TextStyle(
                      color: danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                // Backend ka notice display karo, apni taraf se dispatch claim nahi karna.
                Text(result!['notice'] as String),
              ],
              const SizedBox(height: 16),
              if (!recorded && !accessLost)
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: danger),
                  onPressed: busy || openingReport ? null : recordSos,
                  child: Text(
                    busy
                        ? 'Recording…'
                        : (mayHaveBeenSent ? 'Retry same SOS' : 'Record SOS'),
                  ),
                ),
              TextButton(
                onPressed: busy || openingReport
                    ? null
                    : () async {
                        // Uncertain result ke saath close karne par retry ID lose ho jayegi.
                        if (mayHaveBeenSent) {
                          final leave = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Recording unconfirmed'),
                              content: const Text(
                                'The incident may already be saved. Closing discards the retry data. Do not submit a new SOS for the same incident just to retry.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const Text('Stay'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                          if (leave != true || !mounted) return;
                        }
                        if (mounted) Navigator.of(this.context).pop();
                      },
                child: Text(recorded ? 'Done' : 'Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
