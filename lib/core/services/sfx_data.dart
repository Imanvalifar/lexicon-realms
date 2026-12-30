import 'dart:typed_data';

import 'sfx_data_io.dart'
    if (dart.library.js_interop) 'sfx_data_web.dart'
    as impl;

/// Loads the web bundle on demand, avoiding interceptable WAV downloads.
Future<Uint8List?> getBundledSfxBytes(String fileName) =>
    impl.getBundledSfxBytes(fileName);
