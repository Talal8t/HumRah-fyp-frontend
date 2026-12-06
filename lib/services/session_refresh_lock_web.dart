import 'dart:js_interop';

@JS('navigator.locks')
external BrowserLockManager? get browserLocks;

extension type BrowserLockManager(JSObject value) implements JSObject {
  external JSPromise<JSAny?> request(JSString name, JSFunction callback);
}

// Same-origin tabs mein sirf aik refresh/logout operation token ko use kar sakta hai.
// Koi token localStorage ya lock name mein nahin rakha jata.
Future<T> withSessionRefreshLock<T>(
  String key,
  Future<T> Function() work,
) async {
  final locks = browserLocks;
  if (locks == null) {
    throw UnsupportedError('Secure cross-tab refresh requires Web Locks.');
  }
  late T result;
  Object? error;
  StackTrace? trace;
  final callback = ((JSAny? lock) {
    return (() async {
      try {
        result = await work();
      } catch (e, s) {
        error = e;
        trace = s;
      }
      return null as JSAny?;
    })().toJS;
  }).toJS;
  await locks.request('humrah-session-$key'.toJS, callback).toDart;
  if (error != null) Error.throwWithStackTrace(error!, trace!);
  return result;
}
