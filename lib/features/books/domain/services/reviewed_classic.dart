import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../entities/book_models.dart';

/// Review applies to these bytes only, never to another adaptation, audiobook
/// or a similarly named search result. Text is acquired on demand in the US.
abstract final class ReviewedClassic {
  static const id = '14838';
  static const _sha =
      '2bf0e04297038fd97697dfac2b8a2db14f2b80c2012727f7ac0f28cf0b146544';
  static const format = 'txt:$_sha';
  static const book = MatchedBook(
    uid: 'g:$id',
    gutenbergId: id,
    score: 0,
    matchReasons: [],
    subjects: ['Children’s literature'],
    legal: BookLegalMetadata(
      sourceProviders: ['Project Gutenberg'],
      originalTitle: 'The Tale of Peter Rabbit',
      author: 'Beatrix Potter',
      reader: '',
      recordingUrl: '',
      sourceTextUrl: 'https://www.gutenberg.org/ebooks/$id',
      copyrightStatus: 'Public domain in the USA',
      attribution: 'Beatrix Potter, Frederick Warne & Co., 1902. Text only. Transcription by Robert Cicconetti, Ronald Holder and the PG Online Distributed Proofreading Team.',
      licenseVerificationStatus: BookLicenseStatus.verifiedPublicDomain,
    ),
  );

  static bool permits(MatchedBook candidate) =>
      candidate.uid == book.uid &&
      candidate.gutenbergId == id &&
      candidate.title == book.title &&
      candidate.authorLine == book.authorLine &&
      (!candidate.textDownloaded || candidate.textFormat == format);

  static BookTextSection section(Uint8List data) {
    if (sha256.convert(data).toString() != _sha) {
      throw const FormatException('Edition has changed');
    }
    final text = utf8.decode(data);
    final start = text.indexOf('Once upon a time');
    final end = text.indexOf('THE END', start);
    final story = text
        .substring(start, end)
        .replaceAll('[Illustration]', '')
        .split(RegExp(r'\r?\n\s*\r?\n'))
        .map((p) => p.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((p) => p.isNotEmpty)
        .join('\n\n');
    return BookTextSection(title: book.title, text: story);
  }
}
