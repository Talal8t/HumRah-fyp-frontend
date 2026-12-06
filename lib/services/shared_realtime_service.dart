import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/realtime_service.dart';

// Poori application ke liye aik shared SignalR connection.
class SharedRealtimeService with WidgetsBindingObserver {
  // Singleton: class ka sirf aik shared object hoga.
  SharedRealtimeService._()
    : _api = ApiService(),
      _session = SessionService(),
      _connectionFactory = null;

  // Tests mein bhi wohi connection aur dispatch logic use hoti hai.
  @visibleForTesting
  SharedRealtimeService.forTesting(
    this._api,
    this._session,
    this._connectionFactory,
  );

  static final instance = SharedRealtimeService._();

  final ApiService _api;

  final SessionService _session;
  final RealtimeService Function(Future<void> Function(Set<String>))?
  _connectionFactory;

  // Tamam subscribed screens ke callbacks.
  final _listeners = <void Function(Set<String>), Set<String>>{};

  RealtimeService? _connection;

  Timer? _timer;

  String? _sessionId;

  bool _busy = false;
  bool _foreground = true;

  int _generation = 0;

  // Screen ko realtime updates ke liye subscribe karna.
  VoidCallback subscribe(
    void Function(Set<String>) listener, {
    required Set<String> resources,
  }) {
    final first = _listeners.isEmpty;

    _listeners[listener] = Set<String>.of(resources);

    if (first) {
      WidgetsBinding.instance.addObserver(this);

      final state = WidgetsBinding.instance.lifecycleState;

      _foreground = state == null || state == AppLifecycleState.resumed;

      // Connection disconnected ho to retry karna.
      _timer = Timer.periodic(const Duration(seconds: 5), (_) => _connect());

      _connect();
    }

    // Screen dispose hone par yeh function call hoga.
    return () {
      _listeners.remove(listener);

      if (_listeners.isEmpty) {
        stop();
      }
    };
  }

  // Shared connection establish karna.
  Future<void> _connect() async {
    if (_busy || !_foreground || _listeners.isEmpty) {
      return;
    }

    _busy = true;

    final generation = _generation;

    try {
      final id = await _session.getSessionId();

      if (generation != _generation || !_foreground || _listeners.isEmpty) {
        return;
      }

      // Purane account ki connection reuse nahi karni.
      if (id == null || (_sessionId != null && _sessionId != id)) {
        await stop();

        return;
      }

      _sessionId = id;

      _connection ??=
          _connectionFactory?.call(_notify) ??
          RealtimeService(
            api: _api,
            session: _session,
            baseUrl: _api.realtimeBaseUrl,
            onChanged: _notify,
          );

      await _connection!.connect();
    } catch (_) {
      // SignalR fail ho to REST polling available rahegi.
    } finally {
      _busy = false;
    }
  }

  // Tamam subscribed screens ko inform karna.
  Future<void> _notify(Set<String> resources) async {
    final generation = _generation;

    final id = _sessionId;

    try {
      if (!_foreground ||
          id == null ||
          await _session.getSessionId() != id ||
          generation != _generation ||
          !_foreground) {
        return;
      }

      for (final listener in Map.of(_listeners).entries) {
        if (!_listeners.containsKey(listener.key)) continue;
        // Unknown events aur reconnect par tamam screens authoritative REST se sync hoti hain.
        if (resources.contains('Sync') ||
            resources.any((r) => !RealtimeService.knownResources.contains(r)) ||
            resources.any(listener.value.contains)) {
          listener.key(Set<String>.unmodifiable(resources));
        }
      }
    } catch (_) {
      // Agli REST request latest data retrieve karegi.
    }
  }

  // Application minimize ya resume hone par.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;

    if (_foreground) {
      _connect();
    } else {
      _connection?.pause();
    }
  }

  // Logout ya tamam subscribers remove hone par.
  Future<void> stop() async {
    _generation++;

    _listeners.clear();

    _timer?.cancel();

    _timer = null;

    WidgetsBinding.instance.removeObserver(this);

    _sessionId = null;

    final old = _connection;

    _connection = null;

    if (old != null) {
      await old.dispose();
    }
  }
}
