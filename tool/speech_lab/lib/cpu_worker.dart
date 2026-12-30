import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/library/data/speech/local_speech.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as so;

import 'tiny_ava.dart';

/// One native model at a time. Keep sessions warm across contiguous phrases.
class CpuSpeechWorker implements SpeechWorker {
  ReceivePort? _events;
  Isolate? _isolate;
  SendPort? _inbox;
  Completer<Uint8List>? _pending;
  Timer? _idle;
  int _revision = 0;
  @override
  Future<Uint8List> generate(RenderJob job) async {
    if (_pending != null) throw StateError('Busy worker');
    _idle?.cancel();
    final ticket = _revision;
    final result = _pending = Completer<Uint8List>();
    try {
      if (_inbox == null) {
        final port = _events = ReceivePort();
        port.listen((event) {
          if (ticket != _revision) return;
          final request = _pending;
          if (event is SendPort) {
            _inbox = event;
            event.send(job);
          } else if (request != null && !request.isCompleted) {
            if (event is TransferableTypedData) {
              request.complete(event.materialize().asUint8List());
            } else {
              request.completeError(
                event == VoiceFailure.miss
                    ? VoiceFailure.miss
                    : VoiceFailure.failed,
              );
            }
          }
        });
        final isolate = await Isolate.spawn(
          _run,
          port.sendPort,
          onError: port.sendPort,
          onExit: port.sendPort,
        );
        if (ticket != _revision) {
          isolate.kill();
          throw VoiceFailure.cancelled;
        }
        _isolate = isolate;
      } else {
        _inbox!.send(job);
      }
      final audio = await result.future.timeout(const Duration(seconds: 12));
      _idle = Timer(const Duration(seconds: 45), release);
      return audio;
    } catch (e) {
      if (e != VoiceFailure.miss) {
        await release();
      } else {
        _idle = Timer(const Duration(seconds: 45), release);
      }
      rethrow;
    } finally {
      if (identical(result, _pending)) _pending = null;
    }
  }

  @override
  Future<void> release() async {
    _revision++;
    _idle?.cancel();
    _inbox?.send(null);
    if (_inbox == null) _isolate?.kill();
    _events?.close();
    _isolate = null;
    _events = null;
    _inbox = null;
    final current = _pending;
    if (current != null && !current.isCompleted) {
      current.completeError(VoiceFailure.cancelled);
    }
    _pending = null;
  }

  static void _run(SendPort parent) {
    final inbox = ReceivePort();
    TinyAva? tiny;
    so.OfflineTts? sherpa;
    String? loaded;
    void unload() {
      tiny?.dispose();
      tiny = null;
      sherpa?.free();
      sherpa = null;
      loaded = null;
    }

    parent.send(inbox.sendPort);
    inbox.listen((event) {
      if (event == null) {
        unload();
        inbox.close();
        return;
      }
      final job = event as RenderJob;
      try {
        if (job.directory != loaded) {
          unload();
          if (job.engine == 'tiny') {
            tiny = TinyAva(job.directory);
          } else {
            so.initBindings();
            final model = job.voice == 'sherpa|amir'
                ? 'fa_IR-amir-medium'
                : 'en_US-ljspeech-medium';
            final base = job.directory;
            sherpa = so.OfflineTts(
              so.OfflineTtsConfig(
                model: so.OfflineTtsModelConfig(
                  numThreads: 2,
                  debug: false,
                  vits: so.OfflineTtsVitsModelConfig(
                    model: '$base/$model.onnx',
                    tokens: '$base/tokens.txt',
                    dataDir: '$base/espeak-ng-data',
                  ),
                ),
              ),
            );
          }
          loaded = job.directory;
        }
        if (job.text.length > 400) throw const FormatException('Long sentence');
        final Uint8List wav;
        if (tiny != null) {
          wav = _pcm(
            tiny!.synthesize(job.text, job.voice.split('|').last, job.rate),
            24000,
          );
        } else {
          final audio = sherpa!.generate(text: job.text, speed: job.rate);
          wav = _pcm(audio.samples, audio.sampleRate);
        }
        parent.send(TransferableTypedData.fromList([wav]));
      } on FormatException {
        parent.send(VoiceFailure.miss);
      } catch (_) {
        unload();
        parent.send(VoiceFailure.failed);
      }
    });
  }
}

Uint8List _pcm(Float32List samples, int rate) {
  if (samples.isEmpty || samples.length > rate * 90) {
    throw StateError('Invalid audio');
  }
  final data = ByteData(44 + 2 * samples.length);
  void put(int offset, int n) => data.setUint32(offset, n, Endian.little);
  void word(int offset, int n) => data.setUint16(offset, n, Endian.little);
  final bytes = data.buffer.asUint8List();
  bytes.setRange(0, 4, 'RIFF'.codeUnits);
  put(4, bytes.length - 8);
  bytes.setRange(8, 16, 'WAVEfmt '.codeUnits);
  put(16, 16);
  word(20, 1);
  word(22, 1);
  put(24, rate);
  put(28, 2 * rate);
  word(32, 2);
  word(34, 16);
  bytes.setRange(36, 40, 'data'.codeUnits);
  put(40, samples.length * 2);
  var peak = 0.0;
  for (final sample in samples) {
    if (!sample.isFinite) throw StateError('Bad sample');
    if (sample.abs() > peak) peak = sample.abs();
  }
  if (peak < .001) throw StateError('Silent output');
  final scale = 32767 * (peak > 0.99 ? 0.99 / peak : 1.0);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + 2 * i, (samples[i] * scale).round(), Endian.little);
  }
  return bytes;
}
