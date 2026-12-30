/// Expand unambiguous small cardinals solely for phonemization. Keep source
/// spans, dates, identifiers and unsupported quantities intact for fallback.
String spokenNumbers(String text) {
  final persian = RegExp(r'[\u0621-\u064a\u067e\u0686\u06af\u06cc]')
      .hasMatch(text);
  final value = text.replaceAllMapped(
    RegExp(r'[۰-۹٠-٩]'),
    (m) => (m[0]!.codeUnitAt(0) & 15).toString(),
  );
  return value
      .replaceAllMapped(
        RegExp(
          r'(?<![\p{L}\p{N}_$€£+/-])(?<!\d[.,:])(?:0|[1-9]\d?)(?:€)?(?![\p{L}\p{N}_%]|[.,:/-]\d)',
          unicode: true,
        ),
        (match) {
          final token = match[0]!;
          final euro = token.endsWith('€');
          final n = int.parse(token.replaceAll('€', ''));
          final units = persian ? _faUnits : _enUnits;
          final tens = persian ? _faTens : _enTens;
          final suffix = !euro
              ? ''
              : persian
              ? ' یورو'
              : n == 1
              ? ' euro'
              : ' euros';
          if (n < 20) return units[n] + suffix;
          final tail = n % 10 == 0
              ? ''
              : (persian ? ' و ' : ' ') + units[n % 10];
          return tens[n ~/ 10 - 2] + tail + suffix;
        },
      )
      .replaceAllMapped(RegExp(r'(?<=[a-zA-Z])-(?=[a-zA-Z])'), (_) => ' ');
}

const _enUnits = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const _enTens = [
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];
const _faUnits = [
  'صفر',
  'یک',
  'دو',
  'سه',
  'چهار',
  'پنج',
  'شش',
  'هفت',
  'هشت',
  'نه',
  'ده',
  'یازده',
  'دوازده',
  'سیزده',
  'چهارده',
  'پانزده',
  'شانزده',
  'هفده',
  'هجده',
  'نوزده',
];
const _faTens = ['بیست', 'سی', 'چهل', 'پنجاه', 'شصت', 'هفتاد', 'هشتاد', 'نود'];
