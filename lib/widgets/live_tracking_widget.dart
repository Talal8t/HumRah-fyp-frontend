import 'dart:async';

import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/gps_service.dart';
import 'package:fyp/services/ride_tracking_service.dart';

import 'package:fyp/theme/app_colors.dart';

class LiveTrackingWidget extends StatefulWidget {
  final int rideId;
  final RideTrackingService? trackingService;
  final GpsService? gpsService;

  // Driver ke liye null aur rider ke liye booking ID.
  final int? bookingId;

  const LiveTrackingWidget({
    super.key,
    required this.rideId,
    this.bookingId,
    this.trackingService,
    this.gpsService,
  });

  @override
  State<LiveTrackingWidget> createState() => _LiveTrackingWidgetState();
}

class _LiveTrackingWidgetState extends State<LiveTrackingWidget>
    with
        WidgetsBindingObserver,
        AutomaticKeepAliveClientMixin<LiveTrackingWidget> {
  // Scroll karne par GPS widget dispose nahi hona chahiye.
  @override
  bool get wantKeepAlive => true;

  // ==========================================
  // COLORS
  // ==========================================

  static const accent = Color(0xFFE86A2A);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const green = Color(0xFF278347);
  static const softGreen = Color(0xFFE4F3E8);
  static const softOrange = Color(0xFFFCEDE3);

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();

  final session = SessionService();

  late final gps = widget.gpsService ?? GpsService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final tracking =
      widget.trackingService ?? RideTrackingService(protectedApi: protectedApi);

  // ==========================================
  // TRACKING STATE
  // ==========================================

  Timer? timer;

  Timer? statusTimer;

  bool isBusy = false;

  bool isUploading = false;

  bool changingConsent = false;

  bool disabling = false;

  bool? serverSharing;

  bool consentAttemptedHere = false;

  bool stopRequested = false;

  bool revocationUnconfirmed = false;

  bool closed = false;

  bool apiClosed = false;

  bool sessionInvalid = false;

  String? loadedSessionId;

  String? message;

  String? statusError;

  Map<String, dynamic>? lastSample;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  bool get foreground {
    final state = WidgetsBinding.instance.lifecycleState;

    return state == null || state == AppLifecycleState.resumed;
  }

  bool get sharingEnabled => isUploading || serverSharing == true;

  // Location upload confirm hona bhi zaroori hai.
  bool get waitingForGps =>
      isUploading &&
      (lastSample == null ||
          lastSample?['isLocationStale'] != false ||
          message != null);

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    // Sirf consent status read karna.
    // Automatically GPS sharing start nahi karni.
    loadStatus();

    // Manual refresh ki jagah automatic status check.
    statusTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (foreground && !closed && !isUploading && !isBusy && !sessionInvalid) {
        loadStatus();
      }
    });
  }

  // ==========================================
  // SAFE UI REFRESH
  // ==========================================

  void refreshUi() {
    if (mounted && !closed) {
      setState(() {});
    }
  }

  // ==========================================
  // VERIFY CURRENT SESSION
  // ==========================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      sessionInvalid = true;

      throw StateError('Session unavailable. Reopen your journey.');
    }

    loadedSessionId = id;
  }

  // ==========================================
  // FRIENDLY ERROR MESSAGE
  // ==========================================

  String errorText(Object error) {
    if (sessionInvalid) {
      return 'Please reopen your journey.';
    }

    if (error is TimeoutException) {
      return 'Location update timed out.';
    }

    return 'Unable to update location sharing.';
  }

  // ==========================================
  // FINISH CURRENT OPERATION
  // ==========================================

  void finishOperation() {
    isBusy = false;

    changingConsent = false;

    refreshUi();

    // Agar upload ke darmiyan stop request aayi hai,
    // to current API complete hone ke baad consent revoke karo.
    if (stopRequested) {
      disableSharing();
    } else if (closed && !apiClosed) {
      apiClosed = true;

      api.close();
    }
  }

  // ==========================================
  // LOAD SHARING STATUS
  // ==========================================

  Future<void> loadStatus() async {
    if (isBusy || closed || isUploading || !foreground || sessionInvalid) {
      return;
    }

    isBusy = true;

    try {
      await verifySession();

      if (closed || !foreground || stopRequested) {
        return;
      }

      // Existing tracking API se server consent read karo.
      final data = await tracking.getTracking(widget.rideId);

      await verifySession();

      if (closed || !foreground || stopRequested) {
        return;
      }

      if (data['rideShareId'] != widget.rideId) {
        throw StateError('Invalid tracking response.');
      }

      Map<String, dynamic>? own;

      // ======================================
      // DRIVER CONSENT
      // ======================================

      if (widget.bookingId == null) {
        final driver = data['driver'];

        if (driver is Map<String, dynamic>) {
          own = driver;
        }
      }
      // ======================================
      // RIDER CONSENT
      // ======================================
      else {
        final riders = data['riders'];

        if (riders is List) {
          for (final rider in riders) {
            if (rider is Map<String, dynamic> &&
                rider['bookingId'] == widget.bookingId) {
              own = rider;

              break;
            }
          }
        }
      }

      final enabled = own?['locationSharingEnabled'];

      serverSharing = enabled is bool ? enabled : null;

      statusError = serverSharing == null
          ? 'Sharing status is unavailable.'
          : null;

      // Backend ne sharing off confirm kar di.
      if (serverSharing == false) {
        if (revocationUnconfirmed) {
          message = null;
        }

        revocationUnconfirmed = false;

        consentAttemptedHere = false;
      }
    } catch (e) {
      try {
        await verifySession();
      } catch (_) {}
      if (e is ApiResponseException && e.accessDenied) sessionInvalid = true;
      if (sessionInvalid) requestStop();
      serverSharing = null;
      statusError = errorText(e);
    } finally {
      finishOperation();
    }
  }

  // ==========================================
  // ENABLE LOCATION SHARING
  // ==========================================

  Future<void> enableSharing() async {
    if (isBusy ||
        closed ||
        isUploading ||
        !foreground ||
        sessionInvalid ||
        revocationUnconfirmed) {
      return;
    }

    isBusy = true;

    changingConsent = true;

    message = null;

    statusError = null;

    refreshUi();

    try {
      await verifySession();

      // Mobile ki location permission check karna.
      await gps.checkPermission();

      if (closed || stopRequested || !foreground) {
        return;
      }

      await verifySession();

      if (closed || stopRequested || !foreground) {
        return;
      }

      // Network timeout ke bawajood backend par
      // consent save ho sakta hai.
      consentAttemptedHere = true;

      serverSharing = null;

      // User ki explicit permission backend ko send karna.
      final result = await tracking.setSharing(
        rideId: widget.rideId,

        bookingId: widget.bookingId,

        enabled: true,
      );

      await verifySession();

      // Actual backend response verify karo.
      if (result['bookingId'] != widget.bookingId ||
          result['locationSharingEnabled'] != true) {
        throw StateError('Sharing consent could not be confirmed.');
      }

      serverSharing = true;

      // Permission ke darmiyan application close
      // ho gayi ho to sharing revoke karna.
      if (closed || stopRequested || !foreground) {
        stopRequested = true;

        return;
      }

      isUploading = true;

      lastSample = null;

      timer?.cancel();

      // Existing GPS upload interval preserve kiya hai.
      timer = Timer.periodic(const Duration(seconds: 10), (_) {
        uploadPosition();
      });
    } catch (e) {
      message = errorText(e);

      // Consent uncertain ho to sharing revoke karna.
      if (consentAttemptedHere) {
        stopRequested = true;
      }
    } finally {
      finishOperation();
    }

    // Permission confirm hote hi pehli GPS sample send karo.
    if (isUploading) {
      await uploadPosition();
    }
  }

  // ==========================================
  // VALIDATE GPS POSITION
  // ==========================================

  bool validPosition(Position position) {
    final age = DateTime.now().toUtc().difference(position.timestamp.toUtc());

    // Invalid, inaccurate ya purani GPS sample
    // backend ko send nahi karni.
    return position.latitude.isFinite &&
        position.latitude.abs() <= 90 &&
        position.longitude.isFinite &&
        position.longitude.abs() <= 180 &&
        position.accuracy.isFinite &&
        position.accuracy >= 0.1 &&
        position.accuracy <= 100 &&
        age <= const Duration(seconds: 20) &&
        age >= const Duration(seconds: -5);
  }

  // ==========================================
  // AUTOMATIC GPS UPLOAD
  // ==========================================

  Future<void> uploadPosition() async {
    if (isBusy || closed || !isUploading || !foreground || sessionInvalid) {
      return;
    }

    isBusy = true;

    bool uploadingSample = false;
    // Normal upload par loading indicator nahi dikhana.

    try {
      await verifySession();

      final permission = await Geolocator.checkPermission();

      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw StateError('Location permission is unavailable.');
      }

      // Mobile ki location service on honi chahiye.
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('GPS is disabled.');
      }

      if (closed || !isUploading || !foreground || stopRequested) {
        return;
      }

      // Actual mobile GPS position retrieve karna.
      final position = await gps.getCurrentPosition();

      // GPS retrieve karte waqt user ne sharing
      // off ki ho to location send nahi karni.
      if (closed || !isUploading || !foreground || stopRequested) {
        return;
      }

      if (!validPosition(position)) {
        lastSample = null;

        message = 'Waiting for a reliable GPS signal.';

        return;
      }

      await verifySession();

      if (closed || !isUploading || !foreground || stopRequested) {
        return;
      }

      final heading = position.heading;

      // Metres per second ko km/h mein convert karna.
      final speed = position.speed * 3.6;

      // Existing backend tracking endpoint use karna.
      uploadingSample = true;
      final result = await tracking.updateLocation(
        rideId: widget.rideId,

        bookingId: widget.bookingId,

        latitude: position.latitude,

        longitude: position.longitude,

        accuracyMeters: position.accuracy,

        capturedAt: position.timestamp,

        headingDegrees: heading.isFinite && heading >= 0 && heading < 360
            ? heading.floor()
            : null,

        speedKmh: speed.isFinite && speed >= 0 && speed <= 250 ? speed : null,
      );

      await verifySession();

      uploadingSample = false;
      // Backend consent ab bhi active honi chahiye.
      if (result['bookingId'] != widget.bookingId ||
          result['locationSharingEnabled'] != true) {
        throw StateError('Location sharing is no longer confirmed.');
      }

      if (!stopRequested && isUploading && !closed && foreground) {
        lastSample = result;

        serverSharing = true;

        message = result['isLocationStale'] == false
            ? null
            : 'Waiting for an updated location.';
      }
    } catch (error) {
      // Failed upload ki sample dobara queue/replay nahin karni.
      lastSample = null;
      try {
        await verifySession();
      } catch (_) {}
      bool temporary =
          error is TimeoutException ||
          error is http.ClientException ||
          (uploadingSample &&
              (error is! ApiResponseException ||
                  error.statusCode >= 500 ||
                  error.statusCode == 429));
      if (!sessionInvalid && temporary) {
        // Consent barqarar hai; existing timer agli dafa bilkul fresh GPS lega.
        message = 'Location connection unavailable. Retrying with a fresh GPS sample.';
      } else {
        message =
            'Location updates stopped. Check permission and journey access.';
        requestStop();
      }
    } finally {
      finishOperation();
    }
  }

  // ==========================================
  // REQUEST STOP SHARING
  // ==========================================

  void requestStop() {
    if (apiClosed || stopRequested || disabling) {
      return;
    }

    // Local GPS uploads foran stop karo.
    timer?.cancel();

    timer = null;

    isUploading = false;

    lastSample = null;

    stopRequested = true;

    revocationUnconfirmed = true;

    refreshUi();

    // Agar API already running hai to uske complete
    // hone ke baad server consent revoke hogi.
    if (!isBusy) {
      disableSharing();
    }
  }

  // ==========================================
  // DISABLE SERVER SHARING
  // ==========================================

  Future<void> disableSharing() async {
    if (isBusy || apiClosed) return;

    stopRequested = false;

    isBusy = true;

    disabling = true;

    changingConsent = true;

    serverSharing = null;

    revocationUnconfirmed = true;

    refreshUi();

    try {
      await verifySession();

      final result = await tracking.setSharing(
        rideId: widget.rideId,

        bookingId: widget.bookingId,

        enabled: false,
      );

      await verifySession();

      // Sirf backend confirmation ke baad
      // sharing ko successfully off samajhna.
      if (result['bookingId'] != widget.bookingId ||
          result['locationSharingEnabled'] != false) {
        throw StateError('Sharing could not be confirmed off.');
      }

      serverSharing = false;

      consentAttemptedHere = false;

      revocationUnconfirmed = false;

      statusError = null;

      // Normal stop par unnecessary message show nahi karna.
      // GPS failure ka pehle wala message preserve rahega.
    } catch (_) {
      serverSharing = null;

      revocationUnconfirmed = true;

      message =
          'GPS stopped on this device. '
          'Server sharing is not confirmed off.';
    } finally {
      disabling = false;

      finishOperation();
    }
  }

  // ==========================================
  // SWITCH HANDLING
  // ==========================================

  void changeSharing(bool enabled) {
    if (enabled) {
      enableSharing();
    } else {
      message = null;

      requestStop();
    }
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (closed) return;

    if (state != AppLifecycleState.resumed) {
      // Application minimize ho to GPS stop karna.
      if ((isUploading || consentAttemptedHere) &&
          !stopRequested &&
          !disabling) {
        requestStop();
      }
    } else {
      // Application resume hone par latest consent read karo.
      // GPS automatically dobara start nahi karna.
      loadStatus();
    }
  }

  // ==========================================
  // CLEANUP
  // ==========================================

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    closed = true;

    timer?.cancel();

    statusTimer?.cancel();

    isUploading = false;

    // Screen close hone par local upload stop.
    // Server consent revoke karne ki bhi koshish karo.
    if (consentAttemptedHere && !disabling) {
      stopRequested = true;
    }

    if (!isBusy) {
      finishOperation();
    }

    super.dispose();
  }

  // ==========================================
  // READABLE SHARING STATUS
  // ==========================================

  String get statusText {
    if (sessionInvalid) {
      return 'Session unavailable';
    }

    if (disabling || stopRequested) {
      return 'Stopping sharing...';
    }

    if (changingConsent) {
      return 'Enabling sharing...';
    }

    if (revocationUnconfirmed) {
      return 'GPS stopped; server stop not confirmed';
    }

    if (waitingForGps) {
      return 'Sharing enabled; waiting for GPS update';
    }

    if (isUploading) {
      return 'Sharing enabled; GPS updates running';
    }

    if (serverSharing == true) {
      return 'Sharing enabled; GPS not uploading here';
    }

    if (serverSharing == false) {
      return 'Sharing off (server confirmed)';
    }

    return statusError != null
        ? 'Sharing status unavailable'
        : 'Checking sharing status';
  }

  // ==========================================
  // STATUS COLOR
  // ==========================================

  Color get statusColor {
    if (revocationUnconfirmed || sessionInvalid) {
      return Colors.red.shade700;
    }

    if (isUploading && !waitingForGps) {
      return green;
    }

    return muted;
  }

  // ==========================================
  // LOCATION ICON
  // ==========================================

  Widget buildLocationIcon() {
    return Container(
      width: 42,

      height: 42,

      decoration: BoxDecoration(
        color: isUploading ? softGreen : softOrange,

        borderRadius: BorderRadius.circular(12),
      ),

      child: Icon(
        isUploading ? Icons.location_on_outlined : Icons.location_off_outlined,

        color: isUploading ? green : accent,

        size: 23,
      ),
    );
  }

  // ==========================================
  // SHARING SWITCH
  // ==========================================

  Widget buildSwitch() {
    final canTurnOff =
        sharingEnabled && !stopRequested && !disabling && !sessionInvalid;

    final canTurnOn =
        !sharingEnabled &&
        !isBusy &&
        !revocationUnconfirmed &&
        !sessionInvalid &&
        foreground;

    // Explicit button se sharing on/off ka maqsad clear rahega.
    return secondaryAction(
      sharingEnabled ? 'Stop Sharing' : 'Share Live Location',
      canTurnOff || canTurnOn ? () => changeSharing(!sharingEnabled) : null,
    );
  }

  // ==========================================
  // CONSENT CHANGE LOADER
  // ==========================================

  Widget buildConsentLoader() {
    return const SizedBox(
      width: 22,

      height: 22,

      child: CircularProgressIndicator(color: accent, strokeWidth: 2),
    );
  }

  // ==========================================
  // SHARING HEADER
  // ==========================================

  Widget buildHeader() {
    return Row(
      children: [
        buildLocationIcon(),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                'Your live location',

                style: TextStyle(
                  color: ink,

                  fontSize: 15,

                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                statusText,

                style: TextStyle(color: statusColor, fontSize: 12),
              ),
            ],
          ),
        ),

        if (changingConsent || stopRequested) buildConsentLoader(),
      ],
    );
  }

  // ==========================================
  // REUSABLE SECONDARY ACTION
  // ==========================================

  Widget secondaryAction(String title, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,

      child: OutlinedButton(
        onPressed: onPressed,

        style: OutlinedButton.styleFrom(
          foregroundColor: accent,

          side: const BorderSide(color: AppColors.border),

          minimumSize: const Size(0, 42),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        child: Text(
          title,

          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // ==========================================
  // MAIN COMPACT LOCATION SHARING UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final canRetryStop = !stopRequested && !disabling && !sessionInvalid;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Location sharing icon, status aur switch.
          buildHeader(),

          const SizedBox(height: 8),
          if (!changingConsent &&
              !stopRequested &&
              !revocationUnconfirmed &&
              (serverSharing != null || isUploading)) ...[
            buildSwitch(),
            const SizedBox(height: 8),
          ],

          const Text(
            'Share your GPS with authorized journey participants. '
            'Stopping sharing does not end your ride.',

            style: TextStyle(color: muted, fontSize: 12, height: 1.4),
          ),

          // ======================================
          // GPS NOT UPLOADING ON THIS DEVICE
          // ======================================
          if (serverSharing == true &&
              !isUploading &&
              !changingConsent &&
              !stopRequested &&
              !revocationUnconfirmed) ...[
            const SizedBox(height: 10),

            secondaryAction(
              'Start Sharing on This Device',

              isBusy || sessionInvalid || !foreground ? null : enableSharing,
            ),
          ],

          // ======================================
          // IMPORTANT ERROR MESSAGE
          // ======================================
          if (message != null || statusError != null) ...[
            const SizedBox(height: 8),

            Text(
              message ?? statusError!,

              style: TextStyle(
                fontSize: 12,

                height: 1.4,

                color: revocationUnconfirmed || sessionInvalid
                    ? Colors.red.shade700
                    : muted,
              ),
            ),
          ],

          // ======================================
          // SERVER REVOCATION UNCERTAIN
          // ======================================
          if (revocationUnconfirmed && !changingConsent && !stopRequested) ...[
            const SizedBox(height: 10),

            secondaryAction(
              'Retry Stop Sharing',

              canRetryStop ? requestStop : null,
            ),
          ]
          // Server status unknown ho to sharing stop
          // karne ka option available rehna chahiye.
          else if (serverSharing == null &&
              !changingConsent &&
              !stopRequested &&
              !isUploading) ...[
            const SizedBox(height: 8),

            secondaryAction('Stop Sharing', canRetryStop ? requestStop : null),
            const SizedBox(height: 8),
            buildSwitch(),
          ],

          // Consent enable request ke darmiyan bhi
          // user ko stop karne ka option dena.
          if (changingConsent && !disabling && !stopRequested) ...[
            const SizedBox(height: 8),

            TextButton(
              onPressed: requestStop,

              child: const Text('Stop Sharing'),
            ),
          ],
        ],
      ),
    );
  }
}
