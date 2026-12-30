import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

typedef _P = Pointer<Void>;
typedef _Out = Pointer<_P>;
typedef _Unary = _P Function(_Out);
typedef _Query = _P Function(_P, _Out);
typedef _IntOption = _P Function(_P, Int32);
typedef _Release = Void Function(_P);
typedef _Run = _P Function(
  _P,
  _P,
  Pointer<Pointer<Utf8>>,
  _Out,
  Size,
  Pointer<Pointer<Utf8>>,
  Size,
  _Out,
);
typedef _Tensor = _P Function(_P, _P, Size, Pointer<Int64>, Size, Int32, _Out);
typedef Tensor = (TypedData, List<int>);

/// Minimal CPU inference binding. Indices are the stable OrtApi v17 ABI
/// (Microsoft ONNX Runtime, include/onnxruntime/core/session/onnxruntime_c_api.h).
/// One instance belongs to one worker isolate. No tensor outlives a run.
final class OrtCpu {
  OrtCpu() {
    final lib = DynamicLibrary.open('libonnxruntime.so');
    final base = lib.lookupFunction<_Out Function(), _Out Function()>(
      'OrtGetApiBase',
    )();
    _api = base[0]
        .cast<NativeFunction<_Out Function(Uint32)>>()
        .asFunction<_Out Function(int)>()(17);
    if (_api == nullptr) throw UnsupportedError('ONNX Runtime API 17');
    try {
      using((a) {
        final slot = a<_P>();
        final createEnv = _api[3]
            .cast<NativeFunction<_P Function(Int32, Pointer<Utf8>, _Out)>>()
            .asFunction<_P Function(int, Pointer<Utf8>, _Out)>();
        _check(createEnv(3, 'reading'.toNativeUtf8(allocator: a), slot));
        _env = slot.value;
        _check(
          _api[10]
              .cast<NativeFunction<_Unary>>()
              .asFunction<_P Function(_Out)>()(slot),
        );
        _options = slot.value;
        _check(
          _api[24]
              .cast<NativeFunction<_IntOption>>()
              .asFunction<_P Function(_P, int)>()(_options, 2),
        );
        _check(
          _api[25]
              .cast<NativeFunction<_IntOption>>()
              .asFunction<_P Function(_P, int)>()(_options, 1),
        );
        _check(
          _api[69]
              .cast<NativeFunction<_P Function(Int32, Int32, _Out)>>()
              .asFunction<_P Function(int, int, _Out)>()(1, 0, slot),
        );
        _memory = slot.value;
      });
    } catch (_) {
      dispose();
      rethrow;
    }
  }
  late final _Out _api;
  _P _env = nullptr, _options = nullptr, _memory = nullptr;
  final _sessions = <String, _P>{};
  void _release(int i, _P p) {
    if (p != nullptr) {
      _api[i].cast<NativeFunction<_Release>>().asFunction<void Function(_P)>()(
        p,
      );
    }
  }

  void _check(_P status) {
    if (status == nullptr) return;
    try {
      final message = _api[2]
          .cast<NativeFunction<Pointer<Utf8> Function(_P)>>()
          .asFunction<Pointer<Utf8> Function(_P)>()(status);
      throw StateError(message.toDartString());
    } finally {
      _release(93, status);
    }
  }

  void load(String path) {
    if (_env == nullptr) throw StateError('Disposed');
    _sessions.putIfAbsent(
      path,
      () => using((a) {
        final slot = a<_P>();
        final createSession = _api[7]
            .cast<NativeFunction<_P Function(_P, Pointer<Utf8>, _P, _Out)>>()
            .asFunction<_P Function(_P, Pointer<Utf8>, _P, _Out)>();
        _check(
          createSession(_env, path.toNativeUtf8(allocator: a), _options, slot),
        );
        return slot.value;
      }),
    );
  }

  _P _tensor(Arena a, Tensor tensor) {
    final (values, dims) = tensor;
    if (dims.isEmpty ||
        dims.any((d) => d <= 0) ||
        dims.reduce((l, r) => l * r) !=
            values.lengthInBytes ~/ values.elementSizeInBytes) {
      throw ArgumentError('Bad shape');
    }
    final buffer = a<Uint8>(values.lengthInBytes);
    buffer
        .asTypedList(values.lengthInBytes)
        .setAll(
          0,
          values.buffer.asUint8List(values.offsetInBytes, values.lengthInBytes),
        );
    final shape = a<Int64>(dims.length);
    shape.asTypedList(dims.length).setAll(0, dims);
    final slot = a<_P>();
    final type = switch (values) {
      Int64List() => 7,
      Float32List() => 1,
      _ => throw ArgumentError('Bad input type'),
    };
    final createTensor = _api[49]
        .cast<NativeFunction<_Tensor>>()
        .asFunction<_P Function(_P, _P, int, Pointer<Int64>, int, int, _Out)>();
    _check(
      createTensor(
        _memory,
        buffer.cast(),
        values.lengthInBytes,
        shape,
        dims.length,
        type,
        slot,
      ),
    );
    return a.using(slot.value, (value) => _release(96, value));
  }

  (Float32List, List<int>) run(
    String path,
    Map<String, Tensor> inputs,
    String output,
  ) {
    load(path);
    return using((a) {
      final n = inputs.length;
      final names = a<Pointer<Utf8>>(n), values = a<_P>(n), dest = a<_P>();
      var i = 0;
      for (final e in inputs.entries) {
        names[i] = e.key.toNativeUtf8(allocator: a);
        values[i++] = _tensor(a, e.value);
      }
      final out = a<Pointer<Utf8>>()..value = output.toNativeUtf8(allocator: a);
      final run = _api[9]
          .cast<NativeFunction<_Run>>()
          .asFunction<
            _P Function(
              _P,
              _P,
              Pointer<Pointer<Utf8>>,
              _Out,
              int,
              Pointer<Pointer<Utf8>>,
              int,
              _Out,
            )
          >();
      _check(run(_sessions[path]!, nullptr, names, values, n, out, 1, dest));
      final value = a.using(dest.value, (v) => _release(96, v));
      final shape = a<_P>();
      _check(
        _api[65]
            .cast<NativeFunction<_Query>>()
            .asFunction<_P Function(_P, _Out)>()(value, shape),
      );
      final info = a.using(shape.value, (v) => _release(99, v));
      final type = a<Int32>(), rank = a<Size>();
      _check(
        _api[60]
            .cast<NativeFunction<_P Function(_P, Pointer<Int32>)>>()
            .asFunction<_P Function(_P, Pointer<Int32>)>()(info, type),
      );
      _check(
        _api[61]
            .cast<NativeFunction<_P Function(_P, Pointer<Size>)>>()
            .asFunction<_P Function(_P, Pointer<Size>)>()(info, rank),
      );
      if (type.value != 1 || rank.value < 1 || rank.value > 4) {
        throw const FormatException('Unexpected tensor');
      }
      final dims = a<Int64>(rank.value);
      _check(
        _api[62]
            .cast<NativeFunction<_P Function(_P, Pointer<Int64>, Size)>>()
            .asFunction<_P Function(_P, Pointer<Int64>, int)>()(
          info,
          dims,
          rank.value,
        ),
      );
      final sizes = List<int>.of(dims.asTypedList(rank.value));
      final count = sizes.reduce((l, r) => l * r);
      if (count <= 0 || count > 4000000) {
        throw const FormatException('Unexpected output length');
      }
      final data = a<_P>();
      _check(
        _api[51]
            .cast<NativeFunction<_Query>>()
            .asFunction<_P Function(_P, _Out)>()(value, data),
      );
      return (
        Float32List.fromList(data.value.cast<Float>().asTypedList(count)),
        sizes,
      );
    });
  }

  void dispose() {
    for (final v in _sessions.values) {
      _release(95, v);
    }
    _sessions.clear();
    _release(94, _memory);
    _release(100, _options);
    _release(92, _env);
    _env = _memory = _options = nullptr;
  }
}
