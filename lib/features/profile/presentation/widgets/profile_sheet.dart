import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_account_section.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the player profile: account sign-in, hero name and hero look.
Future<void> showProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const ProfileSheet(),
  );
}

/// Top-right profile button for the home header.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final name = context.select((ProgressionBloc b) => b.state.profile.name);
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();

    return Tooltip(
      message: context.l10n.profile,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: palette.heroCardGradient,
            border: Border.all(
              color: palette.gold.withValues(alpha: 0.65),
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: () => showProfileSheet(context),
            child: Center(
              child: Text(
                initial,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: size * 0.45,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileSheet extends StatefulWidget {
  const ProfileSheet({super.key});

  @override
  State<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<ProfileSheet> {
  late final ProgressionBloc _progression;
  late final TextEditingController _nameController;
  late String _savedName;

  @override
  void initState() {
    super.initState();
    _progression = context.read<ProgressionBloc>();
    _savedName = _progression.state.profile.name;
    _nameController = TextEditingController(text: _savedName);
  }

  void _commitName() {
    final next = _nameController.text.trim();
    if (next.isEmpty || next == _savedName) return;
    _savedName = next;
    _progression.add(PlayerNameChanged(next));
  }

  @override
  void dispose() {
    _commitName();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final media = MediaQuery.of(context);
    final companionId = profile.activeCompanionIdFor(palette.mode);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.88),
        child: Container(
          decoration: BoxDecoration(
            color: palette.bgSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: palette.borderSubtle,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.borderBright,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 8, 6),
                child: Row(
                  children: [
                    Icon(Icons.person_rounded, color: palette.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.profile,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const GuideButton(GuideId.profile),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _IdentityCard(
                        companionId: companionId,
                        equippedItems: profile.visibleEquipmentFor(companionId),
                        name: profile.name,
                        rank: context.l10n.rankTitle(profile.level),
                        level: profile.level,
                      ),
                      const SizedBox(height: 12),
                      const CloudAccountSection(),
                      const SizedBox(height: 12),
                      _NameField(
                        controller: _nameController,
                        onCommit: () {
                          _commitName();
                          FocusScope.of(context).unfocus();
                        },
                      ),
                      const SizedBox(height: 12),
                      const _HeroPicker(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.companionId,
    required this.equippedItems,
    required this.name,
    required this.rank,
    required this.level,
  });

  final String companionId;
  final Map<String, String> equippedItems;
  final String name;
  final String rank;
  final int level;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(gradient: palette.heroCardGradient),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            HeroBustAvatar(
              companionId: companionId,
              size: 58,
              equippedItems: equippedItems,
              borderColor: palette.gold,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$rank • Lv.$level',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.onCommit});

  final TextEditingController controller;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
        child: TextField(
          controller: controller,
          maxLength: 20,
          textInputAction: TextInputAction.done,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: context.l10n.heroName,
            labelStyle: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
            counterText: '',
            filled: true,
            fillColor: palette.bgSurface.withValues(alpha: 0.5),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            suffixIcon: GuideTarget(
              GuideId.profile,
              0,
              child: IconButton(
                icon: Icon(Icons.check_rounded, color: palette.success),
                onPressed: onCommit,
              ),
            ),
          ),
          onSubmitted: (_) => onCommit(),
        ),
      ),
    );
  }
}

/// Character gender selector placed directly below the player name.
/// Switching gender switches the active hero's look across Home, Armory and
/// every game while keeping the player's own name and progress.
class _HeroPicker extends StatelessWidget {
  const _HeroPicker();

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final activeId = context.select(
      (ProgressionBloc b) => b.state.profile.activeCompanionIdFor(palette.mode),
    );
    final selected = CompanionCatalog.resolveId(activeId);
    final owned = context.select(
      (ProgressionBloc b) => b.state.profile.unlockedCompanionIds,
    );
    final progression = context.read<ProgressionBloc>();

    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.person_rounded, color: palette.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    palette.mode.isChildren ? 'My Buddy' : 'Active Hero',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) => Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final hero in CompanionCatalog.companionsFor(palette.mode))
                    if (owned.contains(hero.id))
                      GuideTarget.when(
                        selected == hero.id,
                        GuideId.profile,
                        1,
                        child: SizedBox(
                          width: (constraints.maxWidth - 10) / 2,
                          child: _HeroOption(
                            label: hero.name,
                            subtitle: hero.title,
                            companionId: hero.id,
                            selected: selected == hero.id,
                            accent: hero.primaryColor,
                            onTap: () =>
                                progression.add(CompanionSelected(hero.id)),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroOption extends StatelessWidget {
  const _HeroOption({
    required this.label,
    required this.subtitle,
    required this.companionId,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final String companionId;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : palette.borderSubtle,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  HeroBustAvatar(
                    companionId: companionId,
                    size: 46,
                    borderColor: selected
                        ? accent
                        : accent.withValues(alpha: 0.45),
                  ),
                  if (selected)
                    Positioned(
                      right: -3,
                      bottom: -3,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.bgSurface,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? accent : palette.textPrimary,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
