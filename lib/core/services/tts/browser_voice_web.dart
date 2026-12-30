import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// flutter_tts selects the first matching name and locale, but drops the
/// browser's localService flag. Resolve the same entry before speaking.
bool isLocalBrowserVoice(String name, String locale) =>
    web.window.speechSynthesis
        .getVoices()
        .toDart
        .where((voice) => voice.name == name && voice.lang == locale)
        .firstOrNull
        ?.localService ==
    true;
