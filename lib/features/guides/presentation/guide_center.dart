import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/guide.dart';
import 'guide_content.dart';
import 'guide_cubit.dart';
import 'guide_host.dart';
import 'guide_lesson.dart';

class GuideCenter extends StatelessWidget {
  const GuideCenter({super.key});
  Future<void> _reset(BuildContext context, GuideCubit c) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(l.guideReset),
        content: Text(l.guideConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.guideCancel),
          ),
          FilledButton(
            key: const Key('guide-confirm-reset'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.guideReset),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted && !c.isClosed) c.reset();
  }

  @override
  Widget build(BuildContext context) {
    final scope = GuideScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    final l = context.l10n;
    final p = context.worldPalette;
    final kids = p.mode.isChildren;
    return Scaffold(
      backgroundColor: p.bgDeep,
      appBar: AppBar(
        title: Text(
          l.guideCenter,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const Key('guide-reset'),
            tooltip: l.guideReset,
            onPressed: () => _reset(context, scope.guides),
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BlocBuilder<GuideCubit, GuideState>(
              bloc: scope.guides,
              builder: (_, state) => ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: [
                  Text(
                    l.guideIntro,
                    style: TextStyle(color: p.textSecondary, fontSize: 16),
                  ),
                  if (state.writeError) Text(l.guideError),
                  for (final games in [false, true]) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Semantics(
                        header: true,
                        child: Text(
                          games ? l.guideGames : l.guidePlaces,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    for (final id in GuideId.values.where(
                      (id) => (id.mode != null) == games,
                    ))
                      _card(context, id, state.record(id), kids),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    GuideId id,
    GuideRecord record,
    bool kids,
  ) {
    final l = context.l10n;
    final p = context.worldPalette;
    final content = id.lesson(l, kids: kids);
    final status = switch (record.status) {
      GuideStatus.notStarted => l.guideNew,
      GuideStatus.inProgress => l.guideStarted,
      GuideStatus.completed => l.guideCompleted,
      GuideStatus.skipped => l.guideSkipped,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.bgSurface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('replay-${id.key}'),
          onTap: () => openGuide(
            context,
            id,
            fromCenter: record.status != GuideStatus.inProgress,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                SvgAsset(
                  GameArt.of(context).icon(content.icon),
                  width: 38,
                  height: 38,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.title,
                        style: TextStyle(
                          fontSize: kids ? 19 : 17,
                          color: p.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(status, style: TextStyle(color: p.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  record.status.finished
                      ? Icons.replay_rounded
                      : Icons.play_arrow_rounded,
                  color: p.isDark ? p.accent : p.primaryDark,
                  semanticLabel: record.status.finished
                      ? l.guideReplay
                      : l.guideOpen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
