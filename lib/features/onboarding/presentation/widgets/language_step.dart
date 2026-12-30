import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/onboarding_language_catalog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'flag_badge.dart';
import 'onboarding_ui.dart';

class LanguageStep extends StatelessWidget {
  const LanguageStep({
    super.key,
    required this.nativeCode,
    required this.learningCode,
    required this.onNativeSelected,
    required this.onLearningSelected,
    required this.onContinue,
  });
  final String? nativeCode, learningCode;
  final ValueChanged<String> onNativeSelected, onLearningSelected;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ready = OnboardingLanguageCatalog.supports(nativeCode, learningCode);
    return JourneyChapter(
      location: 'scholars_spire',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepTitle(l.onboardingLanguageTitle, l.onboardingLanguageSubtitle),
          _LanguagePicker(
            native: true,
            code: nativeCode,
            onSelect: onNativeSelected,
          ),
          const SizedBox(height: 12),
          _LanguagePicker(
            native: false,
            code: learningCode,
            onSelect: onLearningSelected,
          ),
          const SizedBox(height: 24),
          JourneyAction(
            key: const ValueKey('onboarding-continue'),
            label: l.onboardingContinue,
            onPressed: ready ? onContinue : null,
          ),
          const SizedBox(height: 14),
          Text(
            l.onboardingLanguageMoreSoon,
            textAlign: TextAlign.center,
            style: context.type.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({
    required this.native,
    required this.code,
    required this.onSelect,
  });
  final bool native;
  final String? code;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.worldPalette;
    final options = native
        ? OnboardingLanguageCatalog.nativeLanguages
        : OnboardingLanguageCatalog.learningLanguages;
    final selected = OnboardingLanguageCatalog.byCode(options, code);
    final role = native ? 'native' : 'learning';
    final label = native ? l.onboardingNativeLabel : l.onboardingLearningLabel;
    return Material(
      color: p.bgSurface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: ValueKey('onboarding-$role-picker'),
        onTap: () async {
          final result = await showModalBottomSheet<String>(
            context: context,
            useSafeArea: true,
            showDragHandle: true,
            isScrollControlled: true,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .85,
              maxWidth: 560,
            ),
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  Semantics(
                    header: true,
                    child: Text(label, style: context.type.headlineSmall),
                  ),
                  const SizedBox(height: 12),
                  for (final item in options)
                    Semantics(
                      selected: item.code == code,
                      enabled: item.isAvailable,
                      child: ListTile(
                        key: ValueKey('onboarding-$role-${item.code}'),
                        contentPadding: EdgeInsets.zero,
                        enabled: item.isAvailable,
                        onTap: item.isAvailable
                            ? () => Navigator.pop(context, item.code)
                            : null,
                        leading: FlagBadge(
                          flag: item.flag,
                          size: 34,
                          dimmed: !item.isAvailable,
                        ),
                        title: Text(
                          item.isAvailable ? item.nativeName : item.englishName,
                          style: context.type.titleMedium,
                        ),
                        subtitle: item.isAvailable
                            ? null
                            : Text(
                                l.onboardingComingSoon,
                                style: context.type.bodyMedium,
                              ),
                        trailing: item.code == code && item.isAvailable
                            ? Icon(Icons.check_rounded, color: context.emphasis)
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          );
          if (context.mounted && result != null) onSelect(result);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              if (selected != null && selected.isAvailable)
                FlagBadge(flag: selected.flag, size: 42),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.type.bodyMedium),
                    Text(
                      selected?.isAvailable == true
                          ? selected!.nativeName
                          : l.onboardingSelectBothHint,
                      style: context.type.titleLarge,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.expand_more_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
