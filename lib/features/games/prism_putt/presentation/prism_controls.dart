part of 'prism_putt_board.dart';

const _lanes = [
  Color(0xFF67EAD5), Color(0xFFFFCC71),
  Color(0xFFC09BFF), Color(0xFFFF91B3),
];

class _WordPocket extends StatelessWidget {
  const _WordPocket({
    super.key,
    required this.label,
    required this.number,
    required this.lit,
    required this.aimed,
    required this.rejected,
    required this.onTap,
  });

  final String label;
  final int number;
  final bool lit;
  final bool aimed;
  final bool rejected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final kids = context.worldPalette.mode.isChildren;
    final color = lit ? const Color(0xFF88FFAB)
        : rejected ? const Color(0xFFFF8290) : _lanes[number % _lanes.length];
    final panel = kids ? const Color(0xFF1E506D) : const Color(0xFF191D39);
    final highlight = lit || aimed;
    return Semantics(
      button: true, selected: highlight, enabled: onTap != null,
      hint: context.l10n.prismAssist,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: highlight ? color : panel,
            borderRadius: BorderRadius.circular(kids ? 22 : 12),
            border: Border.all(
              color: highlight ? Colors.white : color,
              width: highlight ? 2.4 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: highlight ? .30 : .12),
                blurRadius: kIsWeb ? 0 : (highlight ? 12 : 5),
                offset: kIsWeb ? const Offset(0, 3) : Offset.zero,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, style: TextStyle(
                fontFamily: 'Fredoka', fontWeight: FontWeight.w700,
                fontSize: 19, color: highlight ? const Color(0xFF10253D)
                    : rejected ? Colors.white54 : Colors.white,
                decoration: rejected ? TextDecoration.lineThrough : null,
              )),
            ),
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.round,
    required this.wide,
    required this.profile,
    required this.practice,
    required this.roll,
  });

  final PrismRound round;
  final bool wide;
  final PlayerProfile profile;
  final bool practice;
  final VoidCallback roll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final line = round.line;
    final enabled = round.ready && line != null;
    final assisted = round.hinted || line?.assisted == true;
    final label = enabled ? l10n.prismRoll
        : round.retry ? l10n.prismRetry : l10n.prismAim;
    final fill = round.course.children ? const Color(0xFF1C5469) : const Color(0xFF191D39);
    final status = round.complete ? (round.bonus > 0 ? '+${round.bonus}' : '')
        : assisted ? l10n.prismGuided : '';
    final action = Semantics(
      button: enabled, enabled: enabled, label: label,
      child: GestureDetector(
        key: const ValueKey('prism-roll'),
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? roll : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFFFFDA82) : fill,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: enabled ? Colors.white : Colors.white30),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(round.complete
                      ? (round.correct ? Icons.check_rounded : Icons.close_rounded)
                      : round.rolling ? Icons.auto_awesome_rounded
                      : enabled ? Icons.play_arrow_rounded : Icons.swipe_rounded,
                      size: 22, color: enabled ? fill : Colors.white),
                  if (!round.complete && !round.rolling) ...[
                    const SizedBox(width: 4),
                    Text(label, style: TextStyle(
                      color: enabled ? fill : Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16,
                    )),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
    final legend = FittedBox(
      fit: BoxFit.scaleDown,
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Color(0xFFFFE9AE), fontWeight: FontWeight.bold,
          fontFamily: 'Fredoka', fontSize: 14,
          fontFamilyFallback: ['Vazirmatn'],
        ),
        child: practice
            ? Text(l10n.guideExample)
            : status.isNotEmpty
            ? Text(status)
            : const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.turn_sharp_right_rounded, color: Color(0xFFA0F6FF), size: 18),
                Text('+30  '),
                Icon(Icons.star_rounded, color: Color(0xFFFFCD6B), size: 17),
                Text('+20'),
              ]),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(3),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Flex(
            direction: wide ? Axis.vertical : Axis.horizontal,
            children: [
              Flexible(
                flex: wide ? 5 : 2,
                child: Center(
                  child: RepaintBoundary(
                    child: FittedBox(child: ActiveHeroPreview(
                      profile: profile, size: 72, animate: false,
                    )),
                  ),
                ),
              ),
              Expanded(flex: wide ? 3 : 4, child: Center(child: legend)),
              Expanded(flex: 5, child: action),
            ],
          ),
        ),
      ),
    );
  }
}
