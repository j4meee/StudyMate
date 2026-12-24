/// Runs async write actions one by one so rapid saves cannot overwrite each
/// other out of order.
///
/// If one queued write throws an error, that caller receives the error while
/// the queue recovers and continues running subsequent queued writes.
class WriteQueue {
  Future<void> _pending = Future<void>.value();

  Future<T> enqueue<T>(Future<T> Function() change) {
    final write = _pending.then((_) => change());
    _pending = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }
}
