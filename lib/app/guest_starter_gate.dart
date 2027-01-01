import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/guest_starter.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// First game only. No map, review or account navigation on a partial dataset.
class GuestStarterGate extends StatefulWidget {
  const GuestStarterGate({required this.starter, super.key});

  final GuestStarter starter;

  @override
  State<GuestStarterGate> createState() => _GuestStarterGateState();
}

class _GuestStarterGateState extends State<GuestStarterGate> {
  bool _waiting = false;

  Future<void> _play(SessionConfig config) async {
    if (_waiting) return;
    setState(() => _waiting = true);
    final settings = context.read<SettingsCubit>();
    final cloud = context.read<CloudCubit>();
    final hero = context.read<ProgressionBloc>();
    final profile = hero.state.profile;
    final review = context.read<SrsCubit>();
    final allowed = await widget.starter.choose(
      () =>
          mounted &&
          settings.state.hasCompletedOnboarding &&
          settings.state.hasCompletedPlacement &&
          settings.state.userCefrLevel == 'A1' &&
          cloud.state == const CloudState() &&
          hero.state.status == ProgressionStatus.ready &&
          hero.state.saveFailures == 0 &&
          hero.state.profile == profile &&
          profile.stageRecords.isEmpty &&
          profile.encounteredWordIds.isEmpty &&
          review.state.isLoaded &&
          review.state.cards.isEmpty,
    );
    if (!mounted || !allowed) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => GameSessionPage(config: config)),
    );
  }

  @override
  void dispose() {
    widget.starter.decline();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FutureBuilder<SessionConfig?>(
        future: widget.starter.offer,
        builder: (context, snapshot) {
          final config = snapshot.data;
          if (_waiting || config == null) {
            return const CircularProgressIndicator();
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: () => _play(config),
                child: Text(context.l10n.continueAdventure),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _waiting = true);
                  widget.starter.decline();
                },
                child: Text(context.l10n.home),
              ),
            ],
          );
        },
      ),
    ),
  );
}
