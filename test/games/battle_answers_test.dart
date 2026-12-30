import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/games/shared/components/glow_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'battle choices with the same length show distinct Persian glyphs',
    () async {
      for (final (family, file) in [
        ('Fredoka', 'Fredoka'),
        ('NotoSansArabic', 'NotoSansArabic-Regular'),
      ]) {
        final loader = FontLoader(family)
          ..addFont(rootBundle.load('assets/fonts/$file.ttf'));
        await loader.load();
      }
      final button = GlowButton(
        position: Vector2.zero(),
        size: Vector2(320, 90),
        label: '',
        onPressed: () {},
      );
      addTearDown(button.onRemove);

      Future<Uint8List> paint(String label) async {
        button.label = label;
        final recorder = PictureRecorder();
        button.render(Canvas(recorder));
        final picture = recorder.endRecording();
        final frame = await picture.toImage(320, 90);
        picture.dispose();
        try {
          return (await frame.toByteData())!.buffer.asUint8List();
        } finally {
          frame.dispose();
        }
      }

      // A missing font renders the same row of boxes for both options. Check
      // ink coverage as well as shape when a new turn changes the script.
      for (final (a, b) in [
        ('بهار', 'زمین'),
        ('leaf', 'bone'),
        ('دانه', 'ریشه'),
      ]) {
        final pixels = await paint(a);
        final other = await paint(b);
        var white = 0;
        var different = 0;
        for (var i = 0; i < pixels.length; i += 4) {
          if (pixels[i] > 200 && pixels[i + 1] > 200) white++;
          if ((pixels[i] - other[i]).abs() > 80) different++;
        }
        expect(white, greaterThan(40), reason: a);
        expect(different, greaterThan(60), reason: '$a vs $b');
      }
    },
  );
}
