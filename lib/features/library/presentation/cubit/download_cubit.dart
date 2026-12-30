import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/library_repository.dart';
import '../../domain/download_control.dart';
import '../../domain/library_item.dart';

enum DownloadKind { text, recording, persian, remove }

enum TransferStatus { running, cancelling, cancelled, failed, complete }

class Transfer {
  const Transfer(
    this.item,
    this.kind, {
    this.status = TransferStatus.running,
    this.bytes = 0,
    this.total,
    this.progress,
  });
  final LibraryItem item;
  final DownloadKind kind;
  final TransferStatus status;
  final int bytes;
  final int? total;
  final double? progress;
  bool get busy =>
      status == TransferStatus.running || status == TransferStatus.cancelling;
  bool get retryable =>
      status == TransferStatus.failed || status == TransferStatus.cancelled;
}

/// Single writer per canonical edition. Finished sections survive interruption.
class DownloadCubit extends Cubit<Map<String, Transfer>> {
  DownloadCubit(this.repo) : super(const {});
  final LibraryRepository repo;
  final _active = <String, DownloadControl>{};

  void cancel(Transfer entry) {
    if (entry.kind == DownloadKind.remove || !entry.busy) return;
    _active[entry.item.canonical]?.cancel();
    _put(
      Transfer(
        entry.item,
        entry.kind,
        status: TransferStatus.cancelling,
        bytes: entry.bytes,
        total: entry.total,
      ),
    );
  }

  void _put(Transfer entry) {
    if (!isClosed) emit({...state, entry.item.uid: entry});
  }

  Future<bool> retry(Transfer t) => start(t.item, t.kind);

  Future<bool> start(LibraryItem item, DownloadKind kind) async {
    final key = item.canonical;
    if (isClosed || _active.containsKey(key)) return false;
    final uid = item.uid;
    int bytes = 0;
    final textBytes = item.savedText ? 0 : item.edition?.english.bytes ?? 0;
    final extraBytes = switch (kind) {
      DownloadKind.recording => item.audioBytes,
      DownloadKind.persian => item.edition?.persian?.bytes ?? 0,
      _ => 0,
    };
    final expectedBytes = textBytes + extraBytes;
    int? total = expectedBytes > 0 && kind != DownloadKind.remove
        ? expectedBytes
        : null;
    var offset = 0;
    double? progress;
    final watch = Stopwatch()..start();
    void publish(TransferStatus status) => _put(
      Transfer(
        item,
        kind,
        status: status,
        bytes: bytes,
        total: total,
        progress: progress,
      ),
    );
    void notify() {
      if (watch.elapsedMilliseconds < 100 || _active[key]?.cancelled != false) {
        return;
      }
      watch.reset();
      publish(TransferStatus.running);
    }

    final control = DownloadControl(
      onBytes: (n, expected) {
        bytes = offset + n;
        if (expectedBytes == 0) total = expected;
        final size = total;
        if (size != null && size > 0) {
          progress = (bytes / size).clamp(0, .99);
        }
        notify();
      },
    );
    _active[key] = control;
    publish(TransferStatus.running);
    try {
      if (kind == DownloadKind.remove) {
        if (item.story != null) {
          await repo.extras.remove(uid);
          await repo.stories.deleteDownloadedStory(uid);
        } else {
          await repo.books.deleteBook(uid);
        }
      } else if (item.story != null) {
        if (!item.savedText) {
          await repo.stories.downloadStory(uid, control: control);
          offset = textBytes;
        }
        if (kIsWeb) {
          // The text remains readable if the host has lost an illustration.
          try {
            await repo.extras.illustrations.save(item.edition!, control);
          } catch (_) {
            control.check();
          }
        }
        if (kind != DownloadKind.text) control.check();
        if (kind == DownloadKind.persian) {
          await repo.extras.downloadPersian(item.edition!, control);
        } else if (kind == DownloadKind.recording) {
          if (!item.canRecord) throw StateError('Recording unavailable');
          final saved = await repo.stories.getLocalStory(uid);
          if (saved == null) throw StateError('Text could not be indexed');
          await repo.extras.downloadAudio(
            item.edition!,
            saved.content,
            control,
          );
        }
      } else {
        if (kind != DownloadKind.text || !item.licensedBook) {
          throw StateError('Unsupported edition');
        }
        await repo.books.downloadBookText(
          uid,
          control: control,
          onProgress: (value) {
            progress = value;
            notify();
          },
        );
      }
      progress = 1;
      publish(TransferStatus.complete);
      return true;
    } catch (_) {
      publish(
        control.cancelled ? TransferStatus.cancelled : TransferStatus.failed,
      );
      return false;
    } finally {
      _active.remove(key);
    }
  }

  @override
  Future<void> close() {
    for (final c in _active.values) {
      c.cancel();
    }
    return super.close();
  }
}
