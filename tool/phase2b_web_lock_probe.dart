import 'dart:async';
import 'dart:js_interop';

import 'package:fyp/services/session_refresh_lock_web.dart';

@JS('fixtureEnter')
external JSBoolean fixtureEnter();
@JS('fixtureLeave')
external void fixtureLeave(JSBoolean rotated);
@JS('fixtureDone')
external void fixtureDone(JSBoolean success);

Future<void> main() async {
  try {
    await withSessionRefreshLock('phase2b-dummy-fixture', () async {
      final rotate = fixtureEnter();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      fixtureLeave(rotate);
    });
    fixtureDone(true.toJS);
  } catch (_) {
    fixtureDone(false.toJS);
  }
}
