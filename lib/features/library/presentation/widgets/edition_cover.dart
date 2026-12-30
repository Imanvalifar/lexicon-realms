import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/edition_store.dart';
import '../../domain/library_item.dart';
import 'reading_theme.dart';

/// Artwork is served from the app bundle, including the original illustrations
/// for the junior set. Unreviewed cover URLs are never sent to an image loader.
class EditionIllustration extends StatelessWidget {
  const EditionIllustration(this.item, {this.page = 1, super.key});
  final LibraryItem item;
  final int page;

  Widget _fallback(BuildContext context) {
    return Image(
      image: AvifAsset(
        editionScene(item, junior: context.junior),
        thumbnailWidth: 480,
      ),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.auto_stories_rounded,
          color: Color(0xFF7392AD),
          size: 32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final story = item.story;
    if (story == null) return _fallback(context);
    return Image.asset(
      item.edition!.illustration(page),
      scale: 1,
      bundle: kIsWeb && item.savedText && sl.isRegistered<EditionStore>()
          ? sl<EditionStore>().illustrations
          : null,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => _fallback(context),
    );
  }
}

String editionScene(LibraryItem item, {required bool junior}) {
  const scenes = [
    'archive',
    'academy',
    'grove',
    'dunes',
    'forge',
    'frost',
    'harbor',
    'village',
  ];
  const kids = ['storybook', 'snow', 'beach', 'meadow'];
  final names = junior ? kids : scenes;
  final world = junior ? 'kid' : 'adult';
  final scene = names[_index(item) % names.length];
  return 'assets/images/$world/realms/$scene.avif';
}

int _index(LibraryItem item) =>
    item.uid.codeUnits.fold(0, (n, c) => (31 * n + c) % 1009);

class EditionCover extends StatelessWidget {
  const EditionCover(this.item, {required this.width, super.key});
  final LibraryItem item;
  final double width;
  static const _cloth = [
    Color(0xFF194D57),
    Color(0xFF664062),
    Color(0xFF9A4232),
    Color(0xFF344775),
    Color(0xFF485637),
    Color(0xFF723854),
    Color(0xFF26527E),
  ];
  static Color cloth(LibraryItem item) => _cloth[_index(item) % _cloth.length];

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.horizontal(
      left: Radius.circular(width * .036),
      right: Radius.circular(width * .075),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 1.36,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: context.darkPaper ? .35 : .15,
                ),
                blurRadius: width * .11,
                offset: Offset(1, width * .05),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: cloth(item),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    children: [
                      SizedBox.square(
                        dimension: width,
                        child: EditionIllustration(item),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * .084,
                            vertical: width * .032,
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: width * .82,
                                child: Text(
                                  item.title,
                                  textDirection: TextDirection.ltr,
                                  textScaler: TextScaler.noScaling,
                                  textAlign: TextAlign.center,
                                  style: context.heading(
                                    width * .108,
                                    color: const Color(0xFFFFF7D8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        stops: [0, .025, .045, .063, .08, 1],
                        colors: [
                          Color(0x44000000),
                          Color(0x1AFFFFFF),
                          Color(0x47000000),
                          Color(0x17FFFFFF),
                          Colors.transparent,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: width * .1,
                    right: width * .1,
                    bottom: width * .02,
                    child: Container(height: 1, color: const Color(0x88FFCF88)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
