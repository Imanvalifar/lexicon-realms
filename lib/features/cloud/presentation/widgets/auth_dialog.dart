import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

enum AuthDialogMode { signIn, signUp, reset }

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
  String? _localError;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _email = TextEditingController()..addListener(_onInputChanged);
    _password = TextEditingController()..addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _email
      ..removeListener(_onInputChanged)
      ..dispose();
    _password
      ..removeListener(_onInputChanged)
      ..dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (_localError != null) setState(() => _localError = null);
  }

  void _switchMode(AuthDialogMode mode) {
    context.read<CloudCubit>().clearNotice();
    setState(() {
      _mode = mode;
      _localError = null;
    });
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final cubit = context.read<CloudCubit>();
    final email = _email.text.trim();
    final password = _password.text;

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
    }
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
    };
    final submitLabel = switch (_mode) {
      AuthDialogMode.signIn => l10n.authSubmitSignIn,
      AuthDialogMode.signUp => l10n.authSubmitSignUp,
      AuthDialogMode.reset => l10n.authSubmitReset,
    };
    final showPassword = _mode != AuthDialogMode.reset;
    final serverNotice = state.notice;
    final showServerNotice = serverNotice == CloudNotice.error ||
        serverNotice == CloudNotice.signUpNeedsConfirmation ||
        serverNotice == CloudNotice.passwordResetSent;
    final noticeIsError = cloudNoticeIsError(state);

    return AlertDialog(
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
              const SizedBox(height: 16),
              JuicyButton(
                label: submitLabel,
                height: 50,
                fontSize: 16,
                enabled: !state.isBusy,
                onPressed: _submit,
              ),
              const SizedBox(height: 8),
              if (_mode == AuthDialogMode.signIn) ...[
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
