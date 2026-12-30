import 'dart:math' as math;

import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/library_item.dart';
import '../cubit/library_cubit.dart';
import '../library_actions.dart';
import 'continue_carousel.dart';
import 'edition_cover.dart';
import 'reading_theme.dart';
import 'transfer_panel.dart';

class Spotlight extends StatelessWidget {
  const Spotlight(this.item, {super.key});
  final LibraryItem item;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 630;
      final narrow =
          box.maxWidth < 310 || MediaQuery.textScalerOf(context).scale(16) > 23;
      final scene = context.junior
          ? 'kid/realms/storybook'
          : 'adult/realms/archive';
      final cover = EditionCover(item, width: wide ? 134 : 86);
      final story = item.story != null;
      final heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            story
                ? context.l10n.librarySpotlight
                : context.l10n.libraryFeatured,
            style: context.bodyCopy(13, context.tint, FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            style: context.heading(wide ? 27 : 20, color: Colors.white),
            textDirection: TextDirection.ltr,
          ),
          if (item.author.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              item.author,
              style: context.bodyCopy(14, const Color(0xFFE7EDF8)),
              textDirection: TextDirection.ltr,
            ),
          ],
          const SizedBox(height: 9),
          ItemMetadata(item, color: const Color(0xFFF4EEDB), compact: true),
          const SizedBox(height: 16),
          ReadingButton(
            context.l10n.libraryOpen,
            Icons.arrow_forward_rounded,
            primary: true,
            onPressed: () => viewDetails(context, item),
          ),
        ],
      );
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return ClipRRect(
        borderRadius: BorderRadius.circular(context.junior ? 30 : 23),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xFF233147),
                child: Image(
                  image: AvifAsset(
                    'assets/images/$scene.avif',
                    thumbnailWidth: 920,
                  ),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
                    end: rtl ? Alignment.centerLeft : Alignment.centerRight,
                    colors: [
                      const Color(0xFB122135),
                      Color(wide ? 0xC20D233A : 0xEE142939),
                      const Color(0x61142430),
                    ],
                    stops: const [0, .53, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: wide ? 28 : 21,
                horizontal: wide ? 34 : 19,
              ),
              child: narrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: cover),
                        const SizedBox(height: 18),
                        heading,
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: heading),
                        SizedBox(width: wide ? 36 : 14),
                        Transform.rotate(
                          angle: rtl ? -.065 : .065,
                          child: cover,
                        ),
                        if (wide) SizedBox(width: box.maxWidth * .07),
                      ],
                    ),
            ),
          ],
        ),
      );
    },
  );
}

class ItemMetadata extends StatelessWidget {
  const ItemMetadata(this.item, {this.color, this.compact = false, super.key});
  final LibraryItem item;
  final Color? color;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final label = color ?? context.muted;
    final level = context.levelOf(item);
    final parts = item.story != null
        ? l.storySectionsCount(item.partCount)
        : l.libraryChapterCount(item.partCount);
    return Wrap(
      spacing: 10,
      runSpacing: 5,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (level.isNotEmpty)
          Text(level, style: context.bodyCopy(13, label, FontWeight.w800)),
        if (!compact && item.partCount > 0)
          Text(parts, style: context.bodyCopy(13, label)),
        if (item.canRecord)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.headphones_rounded,
                size: 16,
                color: label,
                semanticLabel: l.libraryRecording,
              ),
              const SizedBox(width: 4),
              Text(
                clockLabel(item.durationMs),
                textDirection: TextDirection.ltr,
                style: context.bodyCopy(13, label),
              ),
            ],
          ),
        if (item.savedText || item.included || !compact)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.savedText || item.included
                    ? Icons.offline_pin_rounded
                    : Icons.cloud_outlined,
                size: 16,
                color: label,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  item.included
                      ? l.libraryIncluded
                      : item.savedText
                      ? l.librarySaved
                      : l.libraryOnline,
                  style: context.bodyCopy(13, label),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class ShelfSection extends StatelessWidget {
  const ShelfSection({
    required this.title,
    required this.items,
    required this.showAll,
    super.key,
  });
  final String title;
  final List<LibraryItem> items;
  final VoidCallback showAll;

  static int capacity(BuildContext context, double width) =>
      (width / (MediaQuery.textScalerOf(context).scale(14) > 20 ? 180 : 139))
          .floor()
          .clamp(1, 6);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = capacity(context, box.maxWidth);
      final count = math.min(columns, items.length);
      final width = math.min(
        200.0,
        (box.maxWidth - 16 * (columns - 1)) / columns,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.heading(20)),
                ),
              ),
              if (items.length > count)
                TextButton(
                  onPressed: showAll,
                  style: TextButton.styleFrom(
                    foregroundColor: context.accent,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(context.l10n.libraryViewAll),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in items.take(count).indexed) ...[
                if (i > 0) const SizedBox(width: 16),
                SizedBox(
                  width: width,
                  child: _CoverTile(item, width: width),
                ),
              ],
            ],
          ),
        ],
      );
    },
  );
}

class _CoverTile extends StatelessWidget {
  const _CoverTile(this.item, {required this.width});
  final LibraryItem item;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => viewDetails(context, item),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditionCover(item, width: width),
            const SizedBox(height: 12),
            Text(
              item.title,
              style: context.heading(16),
              textDirection: TextDirection.ltr,
            ),
            if (item.author.isNotEmpty)
              Text(
                item.author,
                style: context.bodyCopy(13),
                textDirection: TextDirection.ltr,
              ),
            const SizedBox(height: 6),
            ItemMetadata(item, compact: true),
          ],
        ),
      ),
    );
  }
}

class EditionRow extends StatelessWidget {
  const EditionRow(this.item, {this.resume, this.transfer = false, super.key});
  final LibraryItem item;
  final LibraryState? resume;
  final bool transfer;
  @override
  Widget build(BuildContext context) {
    final mark = resume?.latest(item.uid);
    if (mark != null && !transfer) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ContinueCard(item, resume!),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => viewDetails(context, item),
            child: Row(
              children: [
                EditionCover(item, width: context.junior ? 83 : 74),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: context.heading(17),
                        textDirection: TextDirection.ltr,
                      ),
                      if (item.author.isNotEmpty)
                        Text(
                          item.author,
                          style: context.bodyCopy(14),
                          textDirection: TextDirection.ltr,
                        ),
                      const SizedBox(height: 7),
                      ItemMetadata(item),
                      if (transfer && item.storedBytes > 0)
                        Text(
                          fileSize(item.storedBytes),
                          style: context.bodyCopy(13),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: context.muted),
              ],
            ),
          ),
          if (transfer) TransferPanel(item, statusOnly: true),
        ],
      ),
    );
  }
}
