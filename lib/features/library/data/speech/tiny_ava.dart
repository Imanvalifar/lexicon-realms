import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'ort_cpu.dart';
import 'spoken_numbers.dart';

/// Adapted from the Tiny-Ava v2 reference frontend (Mehdi Allahyari /
/// OncillaAI, Apache-2.0). Only accept inputs we can tokenize completely.
final class TinyAva {
  TinyAva(this.path) {
    final config =
        jsonDecode(File('$path/tiny-config.json').readAsStringSync()) as Map;
    if (config['frontend_fingerprint'] !=
            '33d3291d78b2f29ff5fdde148df7a0732ca8642c1b9da7bc3954e3b62021863d' ||
        config['sample_rate'] != 24000) {
      throw const FormatException('Wrong frontend');
    }
    symbols = List<String>.from(config['symbols'] as List);
    for (final line in File('$path/lexicon_en.tsv').readAsLinesSync()) {
      final i = line.indexOf('\t');
      if (i > 0) english[line.substring(0, i)] = line.substring(i + 1);
    }
    ort = OrtCpu();
    try {
      for (final name in ['tiny-ava-v2', 'g2p_encoder', 'g2p_decoder']) {
        ort.load('$path/$name.onnx');
      }
    } catch (_) {
      dispose();
      rethrow;
    }
  }
  final String path;
  late final OrtCpu ort;
  late final List<String> symbols;
  final english = <String, String>{};
  void dispose() => ort.dispose();

  static Tensor _sequence(List<int> ids) =>
      (Int64List.fromList(ids), [1, ids.length]);
  static Tensor _scalar(double n) => (Float32List.fromList([n]), [1]);

  String _pronounce(String text) {
    final ids = [for (final b in utf8.encode(text)) b + 3, 1];
    if (ids.length > 256) throw const FormatException('Long Persian clause');
    final mask = _sequence(List.filled(ids.length, 1));
    final hidden = ort.run('$path/g2p_encoder.onnx', {
      'input_ids': _sequence(ids),
      'attention_mask': mask,
    }, 'encoder_hidden_states');
    final decoded = [0];
    for (var step = 0; step < 256; step++) {
      final (scores, shape) = ort.run('$path/g2p_decoder.onnx', {
        'decoder_input_ids': _sequence(decoded),
        'encoder_hidden_states': hidden,
        'encoder_attention_mask': mask,
      }, 'logits');
      final base = scores.length - shape.last;
      var best = 0;
      for (var j = 1; j < shape.last; j++) {
        if (scores[base + j] > scores[base + best]) best = j;
      }
      if (best == 1) {
        return utf8.decode(decoded.skip(1).map((n) => n - 3).toList()).trim();
      }
      if (best < 3 || best > 258) {
        throw const FormatException('Unknown Persian token');
      }
      decoded.add(best);
    }
    throw const FormatException('Incomplete Persian phrase');
  }

  static const _phones = {
    'a': 'a',
    'A': 'ɑ',
    'e': 'e',
    'o': 'o',
    'i': 'i',
    'u': 'u',
    'p': 'p',
    'b': 'b',
    't': 't',
    'd': 'd',
    'k': 'k',
    'g': 'ɡ',
    'q': 'q',
    '?': 'ʔ',
    'f': 'f',
    'v': 'v',
    's': 's',
    'z': 'z',
    'S': 'ʃ',
    'Z': 'ʒ',
    ';': 'ʒ',
    'x': 'x',
    'h': 'h',
    'C': 'tʃ',
    'j': 'dʒ',
    'm': 'm',
    'n': 'n',
    'l': 'l',
    'r': 'r',
    'y': 'j',
  };
  static const _vowels = 'aAeoiu';

  List<(String, int)> _persianWord(String word) {
    final ezafe = RegExp(r'-(ye|e)$').firstMatch(word)?.group(1) ?? '';
    var stem = word
        .substring(
          0,
          ezafe.isEmpty ? word.length : word.length - ezafe.length - 1,
        )
        .replaceAll('-', '')
        .replaceAll('zh', 'Z');
    if (stem.length >= 2 && stem[0] == '?' && _vowels.contains(stem[1])) {
      stem = stem.substring(1);
    }
    final accented = stem.lastIndexOf(RegExp('[aAeoiu]'));
    return [
      for (var i = 0; i < stem.length; i++)
        (
          _phones[stem[i]] ?? (throw const FormatException('Persian phoneme')),
          i == accented ? 1 : 0,
        ),
      for (final char in ezafe.split(''))
        (_phones[char]!, _vowels.contains(char) ? 2 : 0),
    ];
  }

  List<(String, int)> _englishWord(String word) {
    final lower = word.toLowerCase();
    // The distributed English lexicon omits some transparent compounds.
    if (lower == 'deliveryman' && !english.containsKey(lower)) {
      return [..._englishWord('delivery'), ..._englishWord('man')];
    }
    final ipa = english[lower];
    if (ipa == null) throw const FormatException('Word outside lexicon');
    return [
      for (final u in ipa.split(' '))
        if (u.isNotEmpty)
          if (u.startsWith('ˈ') || u.startsWith('ˌ'))
            (u.substring(1), u.startsWith('ˈ') ? 1 : 2)
          else
            (u, 0),
    ];
  }

  static const _aliases = {
    'ي': 'ی',
    'ى': 'ی',
    'ك': 'ک',
    'ة': 'ه',
    'ۀ': 'ه',
    'أ': 'ا',
    'إ': 'ا',
    'ٱ': 'ا',
    'ـ': '',
    '،': ',',
    '؟': '?',
    '؛': ';',
    '«': '"',
    '»': '"',
    '‘': "'",
    '’': "'",
    '“': '"',
    '”': '"',
    '–': '—',
    '―': '—',
  };
  static final _marks = RegExp(
    r'[\u064b-\u064d\u0652-\u065f\u0670\u200b\u200d\ufeff]',
  );
  static final _spans = RegExp(
    r"""[a-zA-Z]+(?:'[a-zA-Z]+)?|[\u0600-\u06ff\u200c]+(?: [\u0600-\u06ff\u200c]+)*|[^ ]""",
  );
  (List<int>, List<int>) tokenize(String raw) {
    var s = spokenNumbers(raw)
        .split('')
        .map((c) => _aliases[c] ?? c)
        .join()
        .replaceAll(_marks, '')
        .replaceAll(RegExp(r'\.{3,}'), '…')
        .replaceAll(RegExp(r'-{2,}|\s-\s'), '—')
        .replaceAll(RegExp(r'\u200c+'), '\u200c')
        .replaceAll(RegExp(r'\s+\u200c|\u200c\s+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (s.isEmpty || s.length > 400 || s.contains(RegExp(r'[0-9۰-۹٠-٩]'))) {
      throw const FormatException('Unsupported phrase');
    }
    if (!'.!?…,;:'.contains(s[s.length - 1])) s += '.';
    final ids = [1], stress = [0];
    void add(int id, [int emphasis = 0]) {
      if (id < 0 || ids.length >= 512) {
        throw const FormatException('Unsupported token sequence');
      }
      ids.add(id);
      stress.add(emphasis);
    }

    void append(List<(String, int)> phones) {
      if (phones.isEmpty) throw const FormatException('Empty word');
      if (ids.last >= 17) add(3);
      for (final (phone, level) in phones) {
        add(symbols.indexOf(phone), level);
      }
    }

    for (final match in _spans.allMatches(s)) {
      final span = match[0]!;
      if (RegExp('[a-zA-Z]').hasMatch(span)) {
        append(_englishWord(span));
      } else if (RegExp(r'[\u0600-\u06ff]').hasMatch(span)) {
        for (final word in _pronounce(span).split(RegExp(r'\s+'))) {
          append(_persianWord(word));
        }
      } else {
        final id = symbols.indexOf(span);
        if (id < 5 || id >= 17) {
          throw const FormatException('Unsupported punctuation');
        }
        if (ids.last != id) add(id);
      }
    }
    if (!ids.any((id) => id >= 17)) throw const FormatException('No phones');
    add(2);
    return (ids, stress);
  }

  Float32List synthesize(String text, String voice, double speed) {
    final (tokens, stress) = tokenize(text);
    final speaker = switch (voice) {
      'parisa' => 0,
      'mana' => 2,
      'maya' => 3,
      _ => throw ArgumentError('Voice'),
    };
    final (wave, _) = ort.run('$path/tiny-ava-v2.onnx', {
      'tokens': _sequence(tokens),
      'stress': _sequence(stress),
      'voice': (Int64List.fromList([speaker]), [1]),
      'speed': _scalar(speed),
      'pitch_shift': _scalar(0),
      'pitch_range': _scalar(1.05),
    }, 'audio');
    return wave;
  }
}
