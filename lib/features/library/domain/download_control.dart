import 'dart:async';

class DownloadCancelled implements Exception {
  const DownloadCancelled();
}

class DownloadControl {
  DownloadControl({this.onBytes});
  final void Function(int, int?)? onBytes;
  final _stop = Completer<void>();
  Future<void> get aborted => _stop.future;
  bool get cancelled => _stop.isCompleted;
  void cancel() {
    if (!cancelled) _stop.complete();
  }

  void check() {
    if (cancelled) throw const DownloadCancelled();
  }
}
