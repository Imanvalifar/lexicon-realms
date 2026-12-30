import 'dart:async';

import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/tts/system_voice_setup.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_router.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/reader_preferences.dart';
import '../cubit/playback_cubit.dart';
import '../cubit/reader_preferences_cubit.dart';
import '../library_actions.dart';
import '../widgets/reading_theme.dart';
import '../widgets/voice_storage_panel.dart';

Future<void> showReaderSettings(BuildContext context) =>
    showReadingRoute(context, const ReaderSettingsPage());

class ReaderSettingsPage extends StatefulWidget {
  const ReaderSettingsPage({super.key});
  @override
  State<ReaderSettingsPage> createState() => _ReaderSettingsState();
}

class _ReaderSettingsState extends State<ReaderSettingsPage>
    with WidgetsBindingObserver {
  final prefs = sl<ReaderPreferencesCubit>();
  final provider = sl<VoiceProvider>();
  final storage = sl.isRegistered<VoiceStorage>() ? sl<VoiceStorage>() : null;
  List<Voice> voices = [];
  final available = <VoiceLanguage>{};
  VoiceLanguage? preview;
  bool loading = true;
  int generation = 0;
  bool returningFromSetup = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (returningFromSetup && state == AppLifecycleState.resumed) {
      returningFromSetup = false;
      unawaited(_refresh());
    }
  }

  Future<void> _setup({required bool install}) async {
    if (returningFromSetup || loading) return;
    returningFromSetup = true;
    ++generation;
    setState(() => preview = null);
    try {
      await sl<PlaybackCubit>().pause();
      await provider.stop();
      if (!mounted) return;
      if (await SystemVoiceSetup.open(install: install)) return;
    } catch (_) {
      // Leave playback paused and provide an actionable failure.
    }
    returningFromSetup = false;
    if (mounted) context.notice(context.l10n.librarySetupUnavailable);
  }

  Future<void> _refresh() async {
    setState(() => loading = true);
    try {
      await storage?.refresh();
      voices = await provider.voices(refresh: true);
      available.clear();
      for (final lang in VoiceLanguage.values) {
        if (await provider.supports(lang)) available.add(lang);
      }
    } catch (_) {
      if (mounted) context.notice(context.l10n.libraryVoiceFailed);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _preview(VoiceLanguage lang) async {
    final revision = ++generation;
    final stop = preview == lang;
    final l = context.l10n;
    setState(() => preview = stop ? null : lang);
    try {
      if (stop) return await provider.stop();
      await sl<PlaybackCubit>().pause();
      if (revision != generation || !mounted) return;
      await provider.speak(
        text: lang == VoiceLanguage.english
            ? l.librarySampleEn
            : l.librarySampleFa,
        language: lang,
        style: prefs.state.voice(lang),
      );
    } catch (e) {
      if (mounted && revision == generation && e != VoiceFailure.cancelled) {
        context.notice(l.libraryVoiceFailed);
      }
    } finally {
      if (mounted && revision == generation) setState(() => preview = null);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++generation;
    if (preview != null) unawaited(provider.stop());
    super.dispose();
  }

  Future<void> _save(ReaderPreferences value) async {
    try {
      await prefs.update(value);
    } catch (_) {
      if (mounted) context.notice(context.l10n.libraryStorageError);
    }
  }

  Widget _slider(
    String name,
    double value,
    double min,
    double max,
    int steps,
    ValueChanged<double> change, {
    String? label,
  }) {
    final display = label ?? '${value.toStringAsFixed(2)}×';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$name    $display', style: context.bodyCopy(15, context.ink)),
        Semantics(
          label: name,
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: steps,
            activeColor: context.accent,
            semanticFormatterCallback: (_) => display,
            onChanged: change,
          ),
        ),
      ],
    );
  }

  Widget _voice(VoiceLanguage lang, {bool controls = false}) {
    final l = context.l10n;
    final style = context.reader.voice(lang);
    final choices = voices.where((v) => lang.matches(v.locale)).toList();
    final selected = choices.where((v) => v.id == style.id).firstOrNull;
    final missing = style.id != null && selected == null;
    final supported = available.contains(lang);
    final caps = switch (provider) {
      final VoiceRouter router => router.capabilitiesFor(selected, lang),
      _ => provider.capabilities,
    };
    void save(VoiceStyle voice) {
      final p = prefs.state;
      _save(
        lang == VoiceLanguage.english
            ? p.copyWith(english: voice)
            : p.copyWith(persian: voice),
      );
    }

    final language = lang == VoiceLanguage.english
        ? l.libraryEnglish
        : l.libraryPersian;
    if (controls) {
      if (!supported || !(caps.rate || caps.pitch)) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(language, style: context.heading(16)),
          if (caps.rate)
            _slider(
              l.storyReadSpeed,
              style.rate,
              .5,
              2,
              15,
              (v) => save(style.tune(rate: v)),
            ),
          if (caps.pitch)
            _slider(
              l.libraryPitch,
              style.pitch,
              .5,
              2,
              15,
              (v) => save(style.tune(pitch: v)),
            ),
        ],
      );
    }
    final automatic = choices.isEmpty
        ? l.voiceAuto
        : '${l.voiceAuto} · ${choices.first.name}';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                language,
                style: context.bodyCopy(15, context.ink, FontWeight.w800),
              ),
              if (!supported)
                Text(
                  lang == VoiceLanguage.persian
                      ? l.libraryPersianUnavailable
                      : l.libraryEnglishUnavailable,
                  style: context.bodyCopy(14),
                ),
              if (missing)
                Text(
                  l.libraryVoiceRemoved,
                  style: context.bodyCopy(14, context.accent),
                ),
              if (caps.selection && (choices.isNotEmpty || missing))
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: ValueKey(lang),
                    isExpanded: true,
                    value: selected?.id ?? '',
                    itemHeight: null,
                    dropdownColor: context.panel,
                    iconEnabledColor: context.muted,
                    style: context.bodyCopy(15, context.muted),
                    items: [
                      DropdownMenuItem(value: '', child: Text(automatic)),
                      for (final v in choices)
                        DropdownMenuItem(
                          value: v.id,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              [
                                v.name,
                                v.locale,
                                if (v.requiresNetwork == true) l.libraryOnline,
                              ].join(' · '),
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                        ),
                    ],
                    onChanged: (key) =>
                        save(style.withVoice(key == '' ? null : key)),
                  ),
                )
              else if (supported)
                Text(l.librarySystemVoice, style: context.bodyCopy(14)),
            ],
          ),
        ),
        if (supported)
          IconButton(
            tooltip: preview == lang ? l.storyStop : l.libraryPreview,
            icon: Icon(
              preview == lang
                  ? Icons.stop_circle_outlined
                  : Icons.play_circle_outline_rounded,
              size: 30,
            ),
            color: context.accent,
            constraints: BoxConstraints(
              minHeight: context.target,
              minWidth: context.target,
            ),
            onPressed: !sl<SettingsCubit>().state.ttsEnabled
                ? null
                : () => _preview(lang),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.reader;
    final wide = MediaQuery.sizeOf(context).width >= 780;
    final en = _voice(VoiceLanguage.english);
    final fa = _voice(VoiceLanguage.persian);
    final modes = [
      (ReadingMode.english, false, l.libraryEnglish),
      (ReadingMode.persian, false, l.libraryPersian),
      (ReadingMode.bilingual, false, l.libraryDualVoice),
      (ReadingMode.bilingual, true, l.libraryPersianFirst),
    ];
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Text(text, style: context.heading(19)),
    );
    return Scaffold(
      backgroundColor: context.paper,
      appBar: ReadingBar(
        l.librarySettings,
        actions: [
          GuideButton(GuideId.voices, ready: !loading),
          IconButton(
            tooltip: l.libraryRefreshVoices,
            onPressed: loading ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 870),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                title(l.libraryReadingMode),
                DropdownButton<int>(
                  value: modes.indexWhere(
                    (m) =>
                        m.$1 == p.language &&
                        (p.language != ReadingMode.bilingual ||
                            m.$2 == p.persianFirst),
                  ),
                  isExpanded: true,
                  itemHeight: null,
                  dropdownColor: context.panel,
                  iconEnabledColor: context.accent,
                  style: context.bodyCopy(16, context.ink, FontWeight.w700),
                  items: [
                    for (final (i, m) in modes.indexed)
                      DropdownMenuItem(value: i, child: Text(m.$3)),
                  ],
                  onChanged: (i) {
                    if (i == null) return;
                    final m = modes[i];
                    _save(
                      p.copyWith(
                        language: m.$1,
                        persianFirst: m.$1 == ReadingMode.bilingual
                            ? m.$2
                            : null,
                      ),
                    );
                  },
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GuideTarget(
                    GuideId.voices,
                    0,
                    child: title(l.voiceNarrators),
                  ),
                ),
                if (!sl<SettingsCubit>().state.ttsEnabled)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.libraryDisabled, style: context.bodyCopy()),
                    value: false,
                    onChanged: (_) async {
                      await sl<SettingsCubit>().toggleTts();
                      if (mounted) setState(() {});
                    },
                  ),
                if (loading)
                  const LinearProgressIndicator()
                else
                  Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 5),
                    decoration: BoxDecoration(
                      color: context.panel,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(child: en),
                              const SizedBox(width: 24),
                              Expanded(child: fa),
                            ],
                          )
                        : Column(
                            children: [
                              en,
                              Divider(
                                height: 16,
                                color: context.muted.withValues(alpha: .18),
                              ),
                              fa,
                            ],
                          ),
                  ),
                if (!loading && SystemVoiceSetup.supported) ...[
                  GuideTarget(
                    GuideId.voices,
                    1,
                    child: Wrap(
                      children: [
                        if (available.length < VoiceLanguage.values.length)
                          TextButton.icon(
                            onPressed: () => _setup(install: true),
                            icon: const Icon(Icons.download_outlined),
                            label: Text(l.libraryInstallVoices),
                            style: TextButton.styleFrom(
                              foregroundColor: context.accent,
                            ),
                          ),
                        TextButton.icon(
                          onPressed: () => _setup(install: false),
                          icon: const Icon(Icons.settings_voice_outlined),
                          label: Text(l.librarySpeechSettings),
                          style: TextButton.styleFrom(
                            foregroundColor: context.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (storage case final packs?)
                  VoiceStoragePanel(
                    packs,
                    refresh: _refresh,
                    stop: () async {
                      ++generation;
                      if (mounted) setState(() => preview = null);
                      await sl<PlaybackCubit>().pause();
                      await provider.stop();
                    },
                  ),
                const SizedBox(height: 10),
                if (available.isNotEmpty)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    iconColor: context.accent,
                    collapsedIconColor: context.muted,
                    title: Text(
                      l.libraryVoiceOptions,
                      style: context.bodyCopy(16, context.ink, FontWeight.w700),
                    ),
                    children: [
                      for (final lang in VoiceLanguage.values)
                        _voice(lang, controls: true),
                    ],
                  ),
                ExpansionTile(
                  title: Text(
                    l.libraryPacing,
                    style: context.bodyCopy(16, context.ink, FontWeight.w700),
                  ),
                  tilePadding: EdgeInsets.zero,
                  iconColor: context.accent,
                  collapsedIconColor: context.muted,
                  children: [
                    if (p.language == ReadingMode.bilingual)
                      _slider(
                        l.libraryGap,
                        p.pauseMs.toDouble(),
                        0,
                        5000,
                        50,
                        (v) => _save(p.copyWith(pauseMs: v.round())),
                        label: '${(p.pauseMs / 1000).toStringAsFixed(1)} s',
                      ),
                    GuideTarget(
                      GuideId.voices,
                      2,
                      child: _slider(
                        l.librarySentenceGap,
                        p.sentencePauseMs.toDouble(),
                        0,
                        5000,
                        50,
                        (v) => _save(p.copyWith(sentencePauseMs: v.round())),
                        label:
                            '${(p.sentencePauseMs / 1000).toStringAsFixed(1)} s',
                      ),
                    ),
                  ],
                ),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  iconColor: context.accent,
                  collapsedIconColor: context.muted,
                  title: Text(
                    l.libraryStyle,
                    style: context.bodyCopy(16, context.ink, FontWeight.w700),
                  ),
                  children: [
                    DropdownButton<ReadingExperience>(
                      isExpanded: true,
                      dropdownColor: context.panel,
                      value: p.experience,
                      style: context.bodyCopy(15, context.ink),
                      items: [
                        for (final pair in [
                          (ReadingExperience.world, l.libraryMatchWorld),
                          (ReadingExperience.junior, l.libraryKids),
                          (ReadingExperience.teen, l.libraryTeen),
                          (ReadingExperience.classic, l.libraryClassic),
                        ])
                          DropdownMenuItem(
                            value: pair.$1,
                            child: Text(pair.$2),
                          ),
                      ],
                      onChanged: (value) =>
                          _save(p.copyWith(experience: value)),
                    ),
                    const SizedBox(height: 12),
                    if (p.language != ReadingMode.persian)
                      Text(
                        l.librarySampleEn,
                        textDirection: TextDirection.ltr,
                        style: context.prose(),
                      ),
                    if (p.language != ReadingMode.english)
                      Text(
                        l.librarySampleFa,
                        textDirection: TextDirection.rtl,
                        style: context.prose(persian: true),
                      ),
                    const SizedBox(height: 14),
                    _slider(
                      l.storyTextSize,
                      p.scale,
                      .8,
                      1.6,
                      8,
                      (v) => _save(p.copyWith(scale: v)),
                      label: '${(p.scale * 100).round()}%',
                    ),
                    _slider(
                      l.libraryLineHeight,
                      p.lineHeight,
                      1.3,
                      2.1,
                      16,
                      (v) => _save(p.copyWith(lineHeight: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l.libraryHighlight,
                        style: context.bodyCopy(16, context.ink),
                      ),
                      value: p.highlightWords,
                      onChanged: (v) => _save(p.copyWith(highlightWords: v)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
