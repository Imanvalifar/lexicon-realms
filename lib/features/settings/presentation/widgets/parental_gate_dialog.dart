import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> requestWorldModeChange(
  BuildContext context,
  WorldMode mode,
) async {
  final settings = context.read<SettingsCubit>();
  if (mode == settings.state.worldMode) return;
  final needsParent = settings.state.worldMode.isChildren && mode.isAdult;
  if (!needsParent) {
    await settings.selectWorld(mode);
    return;
  }
  final cloud = context.read<CloudCubit>();
  final approved = await showParentalGateDialog(context, cloud: cloud);
  if (!approved) return;
  await settings.selectWorld(mode);
}

Future<bool> showParentalGateDialog(
  BuildContext context, {
  CloudCubit? cloud,
}) async {
  final cubit = cloud ?? context.read<CloudCubit>();
  cubit.clearNotice();
  final approved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider<CloudCubit>.value(
      value: cubit,
      child: const ParentalGateDialog(),
    ),
  );
  return approved ?? false;
}

enum _GateMode { signIn, confirmPassword }

class ParentalGateDialog extends StatefulWidget {
  const ParentalGateDialog({super.key});

  @override
  State<ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<ParentalGateDialog> {
  late final CloudCubit _cloud;
  late _GateMode _mode;
  late final TextEditingController _identifier;
  late final TextEditingController _password;
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cloud = context.read<CloudCubit>();
    _mode = _cloud.state.isAuthenticated
        ? _GateMode.confirmPassword
        : _GateMode.signIn;
    _identifier = TextEditingController()..addListener(_onInputChanged);
    _password = TextEditingController()..addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _identifier
      ..removeListener(_onInputChanged)
      ..dispose();
    _password
      ..removeListener(_onInputChanged)
      ..dispose();
    if (_cloud.state.notice == CloudNotice.error) _cloud.clearNotice();
    super.dispose();
  }

  void _onInputChanged() {
    if (_cloud.state.notice == CloudNotice.error) _cloud.clearNotice();
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final l10n = context.l10n;
    final cloud = _cloud;
    final password = _password.text;
    if (_mode == _GateMode.signIn) {
      final identifier = _identifier.text.trim();
      if (identifier.isEmpty) {
        setState(() => _error = l10n.authErrorEmailRequired);
        return;
      }
      final parsed = AuthIdentifier.tryParse(identifier);
      if (parsed == null) {
        setState(() => _error = l10n.authErrorInvalidIdentifier);
        return;
      }
      if (password.isEmpty) {
        setState(() => _error = l10n.authErrorPasswordRequired);
        return;
      }
      setState(() {
        _error = null;
        _submitting = true;
      });
      final ok = await cloud.signIn(
        identifier: parsed.value,
        password: password,
      );
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop(true);
        return;
      }
      final state = cloud.state;
      setState(() {
        _submitting = false;
        _error = state.notice == CloudNotice.error
            ? cloudErrorText(context, state)
            : l10n.authErrorGeneric;
      });
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = l10n.authErrorPasswordRequired);
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final result = await cloud.verifyPassword(password);
    if (!mounted) return;
    switch (result) {
      case PasswordVerificationResult.verified:
        Navigator.of(context).pop(true);
      case PasswordVerificationResult.incorrect:
        setState(() {
          _submitting = false;
          _error = l10n.parentalGateIncorrectPassword;
        });
      case PasswordVerificationResult.notAuthenticated:
        _password.clear();
        setState(() {
          _submitting = false;
          _mode = _GateMode.signIn;
          _error = l10n.parentalGateSessionExpired;
        });
      case PasswordVerificationResult.failed:
        setState(() {
          _submitting = false;
          _error = l10n.parentalGateVerifyFailed;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final user = _cloud.state.user;
    final account = user == null
        ? ''
        : (user.email.trim().isNotEmpty
              ? user.email.trim()
              : user.phone.trim());
    final signIn = _mode == _GateMode.signIn;

    return AlertDialog(
      backgroundColor: palette.bgSurface,
      surfaceTintColor: Colors.transparent,
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      title: Row(
        children: [
          Icon(Icons.family_restroom_rounded, color: palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              signIn
                  ? l10n.parentalGateSignInTitle
                  : l10n.parentalGateConfirmTitle,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          IconButton(
            onPressed: _submitting
                ? null
                : () => Navigator.of(context).pop(false),
            icon: Icon(Icons.close_rounded, color: palette.textSecondary),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              signIn
                  ? l10n.parentalGateSignInSubtitle
                  : l10n.parentalGateConfirmSubtitle,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                height: 1.4,
                color: palette.textSecondary,
              ),
            ),
            if (!signIn && account.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: palette.bgElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.cloudSignedInAs(account),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (signIn) ...[
              TextField(
                key: const ValueKey('parental-gate-identifier'),
                controller: _identifier,
                enabled: !_submitting,
                autofocus: true,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  labelText: l10n.authIdentifierLabel,
                  filled: true,
                  fillColor: palette.bgElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => FocusScope.of(context).nextFocus(),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const ValueKey('parental-gate-password'),
              controller: _password,
              obscureText: _obscure,
              enabled: !_submitting,
              autofocus: !signIn,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                labelText: l10n.authPasswordLabel,
                filled: true,
                fillColor: palette.bgElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscure
                      ? l10n.authShowPassword
                      : l10n.authHidePassword,
                  onPressed: _submitting
                      ? null
                      : () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                key: const ValueKey('parental-gate-error'),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: palette.danger,
                ),
              ),
            ],
            const SizedBox(height: 16),
            JuicyButton(
              key: const ValueKey('parental-gate-submit'),
              label: signIn
                  ? l10n.authSubmitSignIn
                  : l10n.parentalGateConfirmAction,
              height: 50,
              fontSize: 16,
              enabled: !_submitting,
              loading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
