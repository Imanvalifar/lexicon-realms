import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/data/config/cloud_config.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

enum AuthDialogMode { signIn, signUp, reset, verify }

Future<void> showAuthDialog(
  BuildContext context, {
  AuthDialogMode mode = AuthDialogMode.signIn,
}) {
  final cubit = context.read<CloudCubit>()..clearNotice();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<CloudCubit>.value(
      value: cubit,
      child: AuthDialog(initialMode: mode),
    ),
  );
}

class AuthDialog extends StatefulWidget {
  const AuthDialog({super.key, this.initialMode = AuthDialogMode.signIn});

  final AuthDialogMode initialMode;

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  late AuthDialogMode _mode;
  late final TextEditingController _email;
  late final TextEditingController _password;
  late final TextEditingController _code;
  String? _localError;
  DateTime? _cooldownUntil;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _email = TextEditingController()..addListener(_onInputChanged);
    _password = TextEditingController()..addListener(_onInputChanged);
    _code = TextEditingController()..addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _email
      ..removeListener(_onInputChanged)
      ..dispose();
    _password
      ..removeListener(_onInputChanged)
      ..dispose();
    _code
      ..removeListener(_onInputChanged)
      ..dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (!mounted) return;
    setState(() => _localError = null);
  }

  int get _remainingSeconds {
    final diff = _cooldownUntil?.difference(DateTime.now()) ?? Duration.zero;
    if (diff.inMilliseconds <= 0) return 0;
    return (diff.inMilliseconds / 1000).ceil();
  }

  void _startCooldown(Duration duration) {
    _cooldownTimer?.cancel();
    _cooldownUntil = DateTime.now().add(duration);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds == 0) {
        _cooldownTimer?.cancel();
        _cooldownTimer = null;
      }
      setState(() {});
    });
  }

  void _switchMode(AuthDialogMode mode) {
    final cubit = context.read<CloudCubit>();
    cubit.clearNotice();
    if (mode == AuthDialogMode.signIn) cubit.clearPendingVerification();
    _cooldownTimer?.cancel();
    _cooldownUntil = null;
    setState(() {
      _mode = mode;
      _localError = null;
      _code.clear();
    });
  }

  void _enterVerify({
    required String email,
    bool startCooldown = false,
    bool clearNotice = false,
  }) {
    if (clearNotice) context.read<CloudCubit>().clearNotice();
    if (email.isNotEmpty && _email.text != email) _email.text = email;
    setState(() {
      _mode = AuthDialogMode.verify;
      _localError = null;
      _code.clear();
    });
    if (startCooldown) _startCooldown(CloudConfig.resendCooldown);
  }

  int? _retrySeconds(String? detail) {
    final match = RegExp(r'(\d+)\s*second', caseSensitive: false)
        .firstMatch(detail ?? '');
    if (match == null) return null;
    return int.tryParse(match.group(1) ?? '');
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final cubit = context.read<CloudCubit>();
    final email = _email.text.trim();
    final password = _password.text;

    if (_mode == AuthDialogMode.verify) {
      await _verify();
      return;
    }

    if (email.isEmpty) {
      setState(() => _localError = l10n.authErrorEmailRequired);
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _localError = l10n.authErrorEmailInvalid);
      return;
    }
    if (_mode != AuthDialogMode.reset) {
      if (password.isEmpty) {
        setState(() => _localError = l10n.authErrorPasswordRequired);
        return;
      }
      if (_mode == AuthDialogMode.signUp && password.length < 6) {
        setState(() => _localError = l10n.authErrorPasswordShort);
        return;
      }
    }
    setState(() => _localError = null);

    switch (_mode) {
      case AuthDialogMode.reset:
        await cubit.requestPasswordReset(email);
      case AuthDialogMode.signIn:
        final ok = await cubit.signIn(email: email, password: password);
        if (ok && mounted) Navigator.of(context).pop();
      case AuthDialogMode.signUp:
        final ok = await cubit.signUp(email: email, password: password);
        if (ok && mounted) Navigator.of(context).pop();
      case AuthDialogMode.verify:
        break;
    }
  }

  Future<void> _verify() async {
    final cubit = context.read<CloudCubit>();
    final code = _code.text.trim();
    final email = cubit.state.pendingVerificationEmail ?? _email.text.trim();
    if (code.length != 6) {
      setState(() => _localError = context.l10n.authErrorCodeInvalid);
      return;
    }
    final ok = await cubit.verifyEmail(email: email, code: code);
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _resend(String email) async {
    if (_remainingSeconds > 0) return;
    if (email.trim().isEmpty) {
      setState(() => _localError = context.l10n.authErrorEmailRequired);
      return;
    }
    await context.read<CloudCubit>().resendConfirmation(email);
  }

  bool _isValidEmail(String value) {
    final at = value.indexOf('@');
    return at > 0 && at < value.length - 1 && value.contains('.', at);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<CloudCubit>().state;
    final title = switch (_mode) {
      AuthDialogMode.signIn => l10n.authSignInTitle,
      AuthDialogMode.signUp => l10n.authSignUpTitle,
      AuthDialogMode.reset => l10n.authResetTitle,
      AuthDialogMode.verify => l10n.authVerifyTitle,
    };
    final submitLabel = switch (_mode) {
      AuthDialogMode.signIn => l10n.authSubmitSignIn,
      AuthDialogMode.signUp => l10n.authSubmitSignUp,
      AuthDialogMode.reset => l10n.authSubmitReset,
      AuthDialogMode.verify => l10n.authSubmitVerify,
    };
    final showPassword =
        _mode == AuthDialogMode.signIn || _mode == AuthDialogMode.signUp;
    final serverNotice = state.notice;
    final showServerNotice = _mode == AuthDialogMode.verify
        ? serverNotice == CloudNotice.error ||
            serverNotice == CloudNotice.confirmationResent
        : serverNotice == CloudNotice.error ||
            serverNotice == CloudNotice.signUpNeedsConfirmation ||
            serverNotice == CloudNotice.passwordResetSent;
    final noticeIsError = cloudNoticeIsError(state);
    final needsConfirmationPrompt = _mode == AuthDialogMode.signIn &&
        state.errorCode == 'email_not_confirmed';
    final remaining = _remainingSeconds;
    final verifyEmail = state.pendingVerificationEmail ?? _email.text.trim();

    return BlocListener<CloudCubit, CloudState>(
      listenWhen: (previous, next) => next.notice != previous.notice,
      listener: (context, next) {
        if (next.notice == CloudNotice.signUpNeedsConfirmation ||
            next.notice == CloudNotice.confirmationResent) {
          _enterVerify(
            email: next.pendingVerificationEmail ?? _email.text.trim(),
            startCooldown: true,
          );
        } else if (next.notice == CloudNotice.error &&
            next.errorCode == 'over_email_send_rate_limit') {
          _startCooldown(
            Duration(seconds: _retrySeconds(next.errorDetail) ?? 60),
          );
        }
      },
      child: AlertDialog(
        backgroundColor: palette.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Row(
          children: [
            Icon(Icons.cloud_outlined, color: palette.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close_rounded, color: palette.textSecondary),
            ),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_mode == AuthDialogMode.verify) ...[
                  Text(
                    l10n.authVerifyHint(verifyEmail),
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    autocorrect: false,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      letterSpacing: 8,
                    ),
                    decoration: _decoration(context, l10n.authCodeLabel).copyWith(
                      counterText: '',
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                ] else ...[
                  if (_mode == AuthDialogMode.reset) ...[
                    Text(
                      l10n.authResetHint,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: _decoration(context, l10n.authEmailLabel),
                  ),
                  if (showPassword) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _decoration(context, l10n.authPasswordLabel),
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                ],
                if (_localError != null) ...[
                  const SizedBox(height: 10),
                  _message(context, _localError!, palette.danger),
                ],
                if (showServerNotice) ...[
                  const SizedBox(height: 10),
                  _message(
                    context,
                    cloudNoticeText(context, state),
                    noticeIsError ? palette.danger : palette.success,
                  ),
                ],
                if (needsConfirmationPrompt) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: state.isBusy || remaining > 0
                        ? null
                        : () => _resend(_email.text.trim()),
                    icon: Icon(Icons.mark_email_unread_outlined,
                        size: 18, color: palette.accent),
                    label: Text(
                      remaining > 0
                          ? l10n.authResendIn(remaining)
                          : l10n.authResendEmail,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: palette.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      side: BorderSide(color: palette.borderSubtle),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: state.isBusy
                        ? null
                        : () => _enterVerify(
                              email: _email.text.trim(),
                              clearNotice: true,
                            ),
                    child: Text(l10n.authEnterCode),
                  ),
                ],
                const SizedBox(height: 16),
                JuicyButton(
                  label: submitLabel,
                  height: 50,
                  fontSize: 16,
                  enabled: !state.isBusy &&
                      (_mode != AuthDialogMode.verify || _code.text.trim().length == 6),
                  onPressed: _submit,
                ),
                const SizedBox(height: 8),
                if (_mode == AuthDialogMode.verify) ...[
                  TextButton(
                    onPressed: state.isBusy || remaining > 0
                        ? null
                        : () => _resend(verifyEmail),
                    child: Text(
                      remaining > 0
                          ? l10n.authResendIn(remaining)
                          : l10n.authResendEmail,
                    ),
                  ),
                  TextButton(
                    onPressed: state.isBusy
                        ? null
                        : () => _switchMode(AuthDialogMode.signIn),
                    child: Text(l10n.authBackToSignIn),
                  ),
                ] else if (_mode == AuthDialogMode.signIn) ...[
                  TextButton(
                    onPressed: state.isBusy
                        ? null
                        : () => _switchMode(AuthDialogMode.signUp),
                    child: Text(l10n.authNoAccount),
                  ),
                  TextButton(
                    onPressed: state.isBusy
                        ? null
                        : () => _switchMode(AuthDialogMode.reset),
                    child: Text(l10n.authForgotPassword),
                  ),
                ] else
                  TextButton(
                    onPressed: state.isBusy
                        ? null
                        : () => _switchMode(AuthDialogMode.signIn),
                    child: Text(l10n.authHaveAccount),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(BuildContext context, String label) {
    final palette = context.worldPalette;
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: palette.bgElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _message(BuildContext context, String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
        fontSize: 13,
        color: color,
      ),
    );
  }
}
