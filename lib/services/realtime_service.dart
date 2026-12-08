import 'dart:async';

import 'package:signalr_core_new/signalr_core_new.dart';
import 'package:flutter/foundation.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';

// Backend ke saath SignalR connection manage karna.
class RealtimeService {
  final ApiService api;
  final SessionService session;
  final String baseUrl;
  final Future<void> Function(Set<String>) onChanged;
  final Set<String> _pendingResources = {};

  RealtimeService({
    required this.api,
    required this.session,
    required this.baseUrl,
    required this.onChanged,
  });

  // SignalR hub connection
  HubConnection? _hub;

  // Connection ki current states
  bool _active = false;
  bool _disposed = false;

  // Purani connection operations identify karna
  int _generation = 0;

  // Current authenticated session
  String? _sessionId;

  // Failed connection ke baad retry ka time
  DateTime? _retryAfter;

  // Automatic reconnect timer
  Timer? _reconnectTimer;

  // Multiple events ko combine karne ka timer
  Timer? _refreshTimer;

  // Connection operations ko sequence mein chalana
  Future<void> _operations = Future<void>.value();

  // Same generation ki duplicate connection request rokna
  int? _queuedGeneration;

  // Check karo connection active hai ya nahi
  bool get connected => _active && _hub?.state == HubConnectionState.connected;

  // Check karo operation abhi bhi valid hai
  bool _isCurrent(int generation) {
    return !_disposed && _active && generation == _generation;
  }

  // ==========================================
  // 1. CONNECT SIGNALR
  // ==========================================

  Future<void> connect() async {
    // Disposed service dobara connect nahi hogi
    if (_disposed) return;

    _active = true;

    // Automatic reconnect timer start karo
    _startReconnectTimer();

    final generation = _generation;

    // Duplicate connection operation ko roko
    if (_queuedGeneration == generation) {
      return _operations;
    }

    // Failed connection ke foran baad retry nahi karna
    if (_retryAfter?.isAfter(DateTime.now()) == true) {
      return;
    }

    _queuedGeneration = generation;

    // Purani operation complete hone ke baad connect karo
    _operations = _operations.then((_) async {
      try {
        if (!_isCurrent(generation)) return;

        await _connectHub(generation);
      } finally {
        if (_queuedGeneration == generation) {
          _queuedGeneration = null;
        }
      }
    });

    await _operations;
  }

  // ==========================================
  // 2. CREATE HUB CONNECTION
  // ==========================================

  Future<void> _connectHub(int generation) async {
    try {
      // Current logged-in session ID hasil karo
      final sid = await session.getSessionId();

      if (!_isCurrent(generation)) return;

      // Session available nahi hai
      if (sid == null || sid.isEmpty) {
        _deactivate();

        await _closeHub();

        return;
      }

      // Account change ho gaya hai to purani service band karo
      if (_sessionId != null && _sessionId != sid) {
        _deactivate();

        await _closeHub();

        return;
      }

      // Connection already available hai
      if (connected) return;

      // Purani disconnected connection close karo
      await _closeHub();

      if (!_isCurrent(generation)) return;

      // Existing session validate aur refresh karo
      final status = await session.checkSession(api);

      if (!_isCurrent(generation)) return;

      // User logout ho gaya hai
      if (status == SessionStatus.signedOut) {
        _deactivate();

        return;
      }

      // Backend temporarily unavailable hai
      if (status != SessionStatus.authenticated) {
        _setRetryDelay();

        return;
      }

      // Session validation ke darmiyan account change check karo
      final currentSid = await session.getSessionId();

      if (!_isCurrent(generation)) return;

      if (currentSid != sid) {
        _deactivate();

        return;
      }

      // Backend ka URL validate karo
      final origin = Uri.parse(baseUrl);

      if (!['http', 'https'].contains(origin.scheme) ||
          origin.host.isEmpty ||
          origin.userInfo.isNotEmpty ||
          origin.hasQuery ||
          origin.hasFragment ||
          (origin.path.isNotEmpty && origin.path != '/')) {
        throw StateError('Invalid API origin.');
      }

      _sessionId = sid;

      // SignalR hub create karo
      final hub = HubConnectionBuilder()
          .withUrl(
            origin.resolve('/hubs/humrah').toString(),
            HttpConnectionOptions(
              accessTokenFactory: () async {
                // Purani connection ko token provide nahi karna
                if (!_isCurrent(generation) ||
                    await session.getSessionId() != sid) {
                  throw StateError('Session changed.');
                }

                // Latest JWT token hasil karo
                final token = await session.getToken();

                if (!_isCurrent(generation) ||
                    token == null ||
                    token.isEmpty ||
                    await session.getSessionId() != sid) {
                  throw StateError('Session unavailable.');
                }

                if (!_isCurrent(generation)) {
                  throw StateError('Connection inactive.');
                }

                return token;
              },

              // Sensitive SignalR messages log nahi karne
              logMessageContent: false,
            ),
          )
          .build();

      _hub = hub;

      // Connection alive rakhne ka interval
      hub.keepAliveIntervalInMilliseconds = 15000;

      // Server response timeout
      hub.serverTimeoutInMilliseconds = 30000;

      // ==========================================
      // RECEIVE SIGNALR EVENT
      // ==========================================

      hub.on('RealtimeChanged', (arguments) {
        // Purani connection ke events ignore karo
        if (!_isCurrent(generation) || !identical(_hub, hub)) {
          return;
        }

        if (kDebugMode) {
          debugPrint('HumRah SignalR: change received');
        }

        // Foran refresh karne ke bajaye schedule karo
        _scheduleRefresh(generation, hub, resourcesFrom(arguments));
      });

      // Backend ke saath connection start karo
      await hub.start();

      // Connection start hone ke darmiyan screen band ho gayi
      if (!_isCurrent(generation)) {
        await _closeHub();

        return;
      }

      // Connection successful hone par retry delay remove karo
      _retryAfter = null;

      if (kDebugMode) {
        debugPrint('HumRah SignalR: connected');
      }

      // Connection ke baad latest data retrieve karo
      _scheduleRefresh(generation, hub);
    } catch (e) {
      // Error ki type log karo, sensitive data nahi
      if (kDebugMode) {
        debugPrint(
          'HumRah SignalR connection failed: '
          '${e.runtimeType}',
        );
      }

      // Failed connection close karo
      await _closeHub();

      if (_isCurrent(generation)) {
        _setRetryDelay();
      }
    }
  }

  // ==========================================
  // 3. CONTROLLED DATA REFRESH
  // ==========================================

  // Backend IDs nahin bhejta; unknown payload par safe full synchronization karo.
  static const knownResources = {
    'RideRequests',
    'Lifecycle',
    'Tracking',
    'PickupEta',
    'Navigation',
    'Messages',
    'Notifications',
    'Groups',
    'GroupInvitations',
    'GroupMessages',
  };

  static Set<String> resourcesFrom(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty || arguments.first is! Map) {
      return {'Sync'};
    }
    final resource = (arguments.first as Map)['resource'];
    return resource is String && knownResources.contains(resource)
        ? {resource}
        : {'Sync'};
  }

  void _scheduleRefresh(
    int generation,
    HubConnection hub, [
    Set<String> resources = const {'Sync'},
  ]) {
    if (!_isCurrent(generation)) return;

    _pendingResources.addAll(resources);
    // Refresh pehle se scheduled hai to duplicate mat banao
    if (_refreshTimer?.isActive == true) {
      return;
    }

    // Multiple events ko aik refresh mein combine karo
    _refreshTimer = Timer(const Duration(milliseconds: 350), () async {
      _refreshTimer = null;

      // Purani connection ka refresh ignore karo
      if (!_isCurrent(generation) || !identical(_hub, hub) || !connected) {
        return;
      }

      try {
        if (kDebugMode) {
          debugPrint('HumRah SignalR: refreshing screen data');
        }

        // Screen ko latest data retrieve karne ka signal do
        final resources = Set<String>.of(_pendingResources);
        _pendingResources.clear();
        await onChanged(resources);
      } catch (e) {
        if (kDebugMode) {
          debugPrint(
            'HumRah refresh callback failed: '
            '${e.runtimeType}',
          );
        }
      }
    });
  }

  // ==========================================
  // 4. AUTOMATIC RECONNECT
  // ==========================================

  void _startReconnectTimer() {
    // Duplicate reconnect timer create nahi karna
    if (_reconnectTimer?.isActive == true) {
      return;
    }

    // Har 10 seconds baad connection check karo
    _reconnectTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_disposed || !_active) {
        timer.cancel();

        return;
      }

      // Connection aur session dobara check karo
      unawaited(connect());
    });
  }

  // Failed connection ke baad retry delay
  void _setRetryDelay() {
    _retryAfter = DateTime.now().add(const Duration(seconds: 10));
  }

  // ==========================================
  // 5. CLOSE HUB CONNECTION
  // ==========================================

  Future<void> _closeHub() async {
    // Pending refresh cancel karo
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _pendingResources.clear();

    final oldHub = _hub;

    // Purani connection ka reference remove karo
    _hub = null;

    if (oldHub == null) return;

    try {
      // SignalR event listener remove karo
      oldHub.off('RealtimeChanged');

      // Backend connection stop karo
      await oldHub.stop();

      if (kDebugMode) {
        debugPrint('HumRah SignalR: connection closed');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'HumRah SignalR close failed: '
          '${e.runtimeType}',
        );
      }
    }
  }

  // ==========================================
  // 6. DEACTIVATE SERVICE
  // ==========================================

  void _deactivate() {
    _active = false;

    // Purani operations invalid karo
    _generation++;

    _retryAfter = null;

    // Tamam timers cancel karo
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  // ==========================================
  // 7. PAUSE CONNECTION
  // ==========================================

  Future<void> pause() async {
    // Connection aur timers deactivate karo
    _deactivate();

    // Running connection operation complete hone ka wait karo
    _operations = _operations.then((_) async {
      await _closeHub();
    });

    await _operations;
  }

  // ==========================================
  // 8. DISPOSE SERVICE
  // ==========================================

  Future<void> dispose() async {
    if (_disposed) return;

    // Service permanently band karna
    _disposed = true;

    await pause();
  }
}
