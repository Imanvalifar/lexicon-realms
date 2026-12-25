import 'sfx_data_io.dart' if (dart.library.js_interop) 'sfx_data_web.dart' as impl;

/// Returns in-memory WAV bytes for a bundled sound effect on web (where
/// loading `.wav` asset URLs directly gets hijacked by download managers).
/// Returns null on native platforms.
Uint8ListLike? getBundledSfxBytes(String fileName) =>
    impl.getBundledSfxBytes(fileName);

typedef Uint8ListLike = List<int>;
