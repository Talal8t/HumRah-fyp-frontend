// Android par existing in-instance single-flight hi kaafi hai.
Future<T> withSessionRefreshLock<T>(String key, Future<T> Function() work) =>
    work();
