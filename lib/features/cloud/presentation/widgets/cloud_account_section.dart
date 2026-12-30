import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/auth_page.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/change_password_dialog.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/phone_verification_dialog.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class CloudAccountSection extends StatelessWidget {
  const CloudAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<CloudCubit>().state;
    final cubit = context.read<CloudCubit>();
    final showNotice = state.notice != CloudNotice.none;

    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GuideTarget(
                  GuideId.account,
                  0,
                  child: Icon(
                    state.isAuthenticated
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_outlined,
                    color: palette.accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.cloudTitle,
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
                GuideButton(
                  GuideId.account,
                  ready: !state.isBusy,
                  automatic: false,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.isAuthenticated)
              _SignedInBody(state: state, cubit: cubit)
            else
              const _GuestBody(),
            if (showNotice) ...[
              const SizedBox(height: 10),
              Text(
                cloudNoticeText(context, state),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  color: cloudNoticeIsError(state)
                      ? palette.danger
                      : palette.success,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GuestBody extends StatelessWidget {
  const _GuestBody();

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.cloudGuestSubtitle,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            height: 1.4,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        JuicyButton(
          label: l10n.cloudSignIn,
          height: 46,
          fontSize: 15,
          radius: 14,
          onPressed: () => showAuthPage(context, mode: AuthMode.signIn),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 46,
          child: OutlinedButton(
            onPressed: () => showAuthPage(context, mode: AuthMode.signUp),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              side: BorderSide(color: palette.borderSubtle),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              l10n.cloudCreateAccount,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 14.5,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SignedInBody extends StatelessWidget {
  const _SignedInBody({required this.state, required this.cubit});

  final CloudState state;
  final CloudCubit cubit;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final user = state.user;
    final statusText = switch (state.syncStatus) {
      CloudSyncStatus.syncing => l10n.cloudSyncing,
      CloudSyncStatus.failed => l10n.cloudSyncFailed,
      CloudSyncStatus.synced => state.lastSyncedAt == null
          ? l10n.cloudSynced
          : l10n.cloudLastSynced(_formatSyncTime(state.lastSyncedAt!)),
      CloudSyncStatus.idle => state.lastSyncedAt == null
          ? l10n.cloudNeverSynced
          : l10n.cloudLastSynced(_formatSyncTime(state.lastSyncedAt!)),
    };
    final statusColor = state.syncStatus == CloudSyncStatus.failed
        ? palette.danger
        : palette.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (user != null)
          Text(
            l10n.cloudSignedInAs(user.email),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
        const SizedBox(height: 6),
        Row(
          children: [
            if (state.syncStatus == CloudSyncStatus.syncing)
              SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: palette.accent,
                ),
              )
            else
              Icon(
                state.syncStatus == CloudSyncStatus.failed
                    ? Icons.cloud_off_rounded
                    : Icons.cloud_done_rounded,
                size: 15,
                color: statusColor,
              ),
            const SizedBox(width: 6),
            Expanded(
              child: GuideTarget(
                GuideId.account,
                1,
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.isBusy ? null : cubit.syncNow,
                icon: Icon(Icons.sync_rounded, size: 17, color: palette.accent),
                label: Text(
                  l10n.cloudSyncNow,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: palette.textPrimary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  side: BorderSide(color: palette.borderSubtle),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: cubit.signOut,
                icon: Icon(
                  Icons.logout_rounded,
                  size: 17,
                  color: palette.textSecondary,
                ),
                label: Text(
                  l10n.cloudSignOut,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: palette.textPrimary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  side: BorderSide(color: palette.borderSubtle),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 4,
          children: [
            if ((user?.phone ?? '').isEmpty)
              TextButton.icon(
                onPressed: state.isBusy
                    ? null
                    : () => showPhoneVerificationDialog(context),
                icon: Icon(Icons.sms_outlined, size: 16, color: palette.accent),
                label: Text(
                  l10n.cloudAddPhone,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: palette.accent,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                child: Text(
                  l10n.cloudPhoneAlertsOn,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: palette.success,
                  ),
                ),
              ),
            TextButton(
              onPressed: () => showChangePasswordDialog(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.cloudChangePassword,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: palette.accent,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatSyncTime(DateTime time) {
    final local = time.toLocal();
    final now = DateTime.now();
    final sameDay = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    if (sameDay) return '$hh:$mm';
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hh:$mm';
  }
}
