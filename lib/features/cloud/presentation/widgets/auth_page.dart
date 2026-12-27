import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/data/config/cloud_config.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Screens of the account flow.
///
/// Sign in and sign up share one page so a switch never closes the page or
/// loses what the player typed.
enum AuthMode { signIn, signUp, reset, verify }

enum _AuthMethod { password, otp }

/// Opens the account page as a full-screen route on top of the profile sheet.
Future<void> showAuthPage(
  BuildContext context, {
  AuthMode mode = AuthMode.signIn,
}) {
  context.read<CloudCubit>().clearNotice();
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) =>
          AuthPage(initialMode: mode),
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.initialMode = AuthMode.signIn});

  final AuthMode initialMode;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AuthMode _mode;
  _AuthMethod _method = _AuthMethod.password;
  bool _obscurePassword = true;
  late final TextEditingController _identifier;
  late final TextEditingController _password;
  late final TextEditingController _code;
  final FocusNode _identifierFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _codeFocus = FocusNode();
  String? _identifierError;
  String? _passwordError;
  String? _codeError;
  DateTime? _cooldownUntil;
  Timer? _cooldownTimer;

  bool get _showPassword =>
      (_mode == AuthMode.signIn || _mode == AuthMode.signUp) &&
      _method == _AuthMethod.password;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _identifier = TextEditingController()..addListener(_onInputChanged);
    _password = TextEditingController()..addListener(_onInputChanged);
    _code = TextEditingController()..addListener(_onInputChanged);
    _focusFirstField();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _identifier
      ..removeListener(_onInputChanged)
      ..dispose();
    _password
      ..removeListener(_onInputChanged)
      ..dispose();
    _code
      ..removeListener(_onInputChanged)
      ..dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _focusFirstField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_mode == AuthMode.verify) {
        _codeFocus.requestFocus();
      } else if (!_identifierFocus.hasFocus) {
        _identifierFocus.requestFocus();
      }
    });
  }

  void _onInputChanged() {
    if (!mounted) return;
    final cubit = context.read<CloudCubit>();
    // A server error belongs to the submitted values. Hide it once the
    // player edits the form.
    if (cubit.state.notice == CloudNotice.error) cubit.clearNotice();
    _identifierError = null;
    _passwordError = null;
    _codeError = null;
    // Rebuild so actions that depend on the entered text stay in sync.
    setState(() {});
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

  void _switchMode(AuthMode mode) {
    final cubit = context.read<CloudCubit>();
    cubit.clearNotice();
    cubit.clearPendingVerificationIdentifier();
    _cooldownTimer?.cancel();
    _cooldownUntil = null;
    _code.clear();
    setState(() {
      _mode = mode;
      if (mode == AuthMode.signIn || mode == AuthMode.signUp) {
        _method = _AuthMethod.password;
      }
      _identifierError = null;
      _passwordError = null;
      _codeError = null;
    });
    _focusFirstField();
  }

  void _setMethod(_AuthMethod method) {
    context.read<CloudCubit>().clearNotice();
    setState(() {
      _method = method;
      _identifierError = null;
      _passwordError = null;
    });
    _focusFirstField();
  }

  void _enterVerify({
    required String identifier,
    bool startCooldown = false,
    bool clearNotice = false,
  }) {
    if (clearNotice) context.read<CloudCubit>().clearNotice();
    if (identifier.isNotEmpty && _identifier.text != identifier) {
      _identifier.text = identifier;
    }
    _code.clear();
    setState(() {
      _mode = AuthMode.verify;
      _identifierError = null;
      _passwordError = null;
      _codeError = null;
    });
    if (startCooldown) _startCooldown(CloudConfig.resendCooldown);
    _focusFirstField();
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
    if (cubit.state.isBusy) return;
    FocusScope.of(context).unfocus();

    if (_mode == AuthMode.verify) {
      await _verify();
      return;
    }

    final identifier = _identifier.text.trim();
    final parsed = AuthIdentifier.tryParse(identifier);

    if (_mode == AuthMode.reset) {
      if (identifier.isEmpty) {
        setState(() => _identifierError = l10n.authErrorEmailRequired);
        _identifierFocus.requestFocus();
        return;
      }
      if (parsed == null || !parsed.isEmail) {
        setState(() => _identifierError = l10n.authErrorEmailInvalid);
        _identifierFocus.requestFocus();
        return;
      }
      setState(() => _identifierError = null);
      await cubit.requestPasswordReset(parsed.value);
      return;
    }

    if (identifier.isEmpty) {
      setState(() => _identifierError = l10n.authErrorEmailRequired);
      _identifierFocus.requestFocus();
      return;
    }
    if (parsed == null) {
      setState(() => _identifierError = l10n.authErrorInvalidIdentifier);
      _identifierFocus.requestFocus();
      return;
    }

    if (_method == _AuthMethod.otp) {
      setState(() => _identifierError = null);
      await cubit.sendOtp(
        identifier: parsed.value,
        createUser: _mode == AuthMode.signUp,
      );
      return;
    }

    final password = _password.text;
    if (password.isEmpty) {
      setState(() => _passwordError = l10n.authErrorPasswordRequired);
      _passwordFocus.requestFocus();
      return;
    }
    if (_mode == AuthMode.signUp && password.length < 6) {
      setState(() => _passwordError = l10n.authErrorPasswordShort);
      _passwordFocus.requestFocus();
      return;
    }
    setState(() {
      _identifierError = null;
      _passwordError = null;
    });

    final bool ok;
    if (_mode == AuthMode.signIn) {
      ok = await cubit.signIn(
        identifier: parsed.value,
        password: password,
      );
    } else {
      ok = await cubit.signUp(
        identifier: parsed.value,
        password: password,
      );
    }
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _verify() async {
    final cubit = context.read<CloudCubit>();
    final code = _code.text.trim();
    final identifier =
        cubit.state.pendingVerificationIdentifier ?? _identifier.text.trim();
    if (code.length != 6) {
      setState(() => _codeError = context.l10n.authErrorCodeInvalid);
      return;
    }
    setState(() => _codeError = null);
    final ok = await cubit.verifyOtp(identifier: identifier, code: code);
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _createAccountAndSendCode() async {
    final parsed = AuthIdentifier.tryParse(_identifier.text.trim());
    if (parsed == null) {
      setState(() => _identifierError = context.l10n.authErrorInvalidIdentifier);
      return;
    }
    final cubit = context.read<CloudCubit>();
    cubit.clearNotice();
    setState(() {
      _mode = AuthMode.signUp;
      _method = _AuthMethod.otp;
      _identifierError = null;
      _passwordError = null;
    });
    await cubit.sendOtp(identifier: parsed.value, createUser: true);
  }

  Future<void> _resend(String identifier) async {
    if (_remainingSeconds > 0) return;
    final cubit = context.read<CloudCubit>();
    if (AuthIdentifier.tryParse(identifier) == null) {
      setState(() => _identifierError = context.l10n.authErrorInvalidIdentifier);
      return;
    }
    await cubit.resendConfirmation(identifier);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CloudCubit, CloudState>(
      listenWhen: (previous, next) => next.notice != previous.notice,
      listener: (context, next) {
        if (next.notice == CloudNotice.signUpNeedsConfirmation ||
            next.notice == CloudNotice.otpSent ||
            next.notice == CloudNotice.confirmationResent) {
          _enterVerify(
            identifier:
                next.pendingVerificationIdentifier ?? _identifier.text.trim(),
            startCooldown: true,
          );
        } else if (next.notice == CloudNotice.error &&
            next.errorCode == 'over_email_send_rate_limit') {
          _startCooldown(
            Duration(seconds: _retrySeconds(next.errorDetail) ?? 60),
          );
        }
      },
      child: PopScope(
        canPop: _mode == AuthMode.signIn || _mode == AuthMode.signUp,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _switchMode(AuthMode.signIn);
        },
        child: _buildScaffold(context),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<CloudCubit>().state;
    final busy = state.isBusy;
    final showBack = _mode == AuthMode.verify || _mode == AuthMode.reset;
    final verifyIdentifier =
        state.pendingVerificationIdentifier ?? _identifier.text.trim();

    final title = switch (_mode) {
      AuthMode.signIn => l10n.authSignInTitle,
      AuthMode.signUp => l10n.authSignUpTitle,
      AuthMode.reset => l10n.authResetTitle,
      AuthMode.verify => l10n.authVerifyTitle,
    };
    final icon = switch (_mode) {
      AuthMode.signIn => Icons.cloud_done_rounded,
      AuthMode.signUp => Icons.person_add_alt_1_rounded,
      AuthMode.reset => Icons.lock_reset_rounded,
      AuthMode.verify => Icons.mark_email_read_rounded,
    };
    final subtitle = switch (_mode) {
      AuthMode.signIn => _method == _AuthMethod.otp
          ? l10n.authOtpSignInHint
          : l10n.cloudGuestSubtitle,
      AuthMode.signUp =>
        _method == _AuthMethod.otp ? l10n.authOtpSignUpHint : null,
      AuthMode.reset => l10n.authResetHint,
      AuthMode.verify => l10n.authVerifyHint(verifyIdentifier),
    };
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.bgDeep,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: showBack
                          ? localizations.backButtonTooltip
                          : localizations.closeButtonTooltip,
                      onPressed: () {
                        if (showBack) {
                          _switchMode(AuthMode.signIn);
                        } else {
                          Navigator.of(context).maybePop();
                        }
                      },
                      icon: Icon(
                        showBack
                            ? Icons.arrow_back_rounded
                            : Icons.close_rounded,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(child: _HeaderBadge(icon: icon)),
                            const SizedBox(height: 16),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w700,
                                fontSize: 23,
                                height: 1.2,
                                color: palette.textPrimary,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                subtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  height: 1.45,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            ..._buildForm(context, state, busy),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildForm(
    BuildContext context,
    CloudState state,
    bool busy,
  ) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final remaining = _remainingSeconds;
    final widgets = <Widget>[];
    final banner = _bannerFor(context, state);

    if (_mode == AuthMode.verify) {
      final verifyIdentifier =
          state.pendingVerificationIdentifier ?? _identifier.text.trim();
      widgets.addAll([
        _codeField(context, busy: busy),
        if (banner != null) ...[const SizedBox(height: 12), banner],
        const SizedBox(height: 20),
        _primaryButton(
          context,
          l10n.authSubmitVerify,
          enabled: !busy && _code.text.trim().length == 6,
          busy: busy,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: busy || remaining > 0
                ? null
                : () => _resend(verifyIdentifier),
            style: TextButton.styleFrom(
              foregroundColor:
                  remaining > 0 ? palette.textMuted : palette.accent,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(48, 44),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(
              remaining > 0
                  ? l10n.authResendIn(remaining)
                  : l10n.authResendEmail,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
        _footerLink(
          context,
          l10n.authBackToSignIn,
          () => _switchMode(AuthMode.signIn),
          busy: busy,
        ),
      ]);
      return widgets;
    }

    final emailOnly = _mode == AuthMode.reset;
    widgets.add(
      _identifierField(context, busy: busy, emailOnly: emailOnly),
    );

    if (_showPassword) {
      widgets.addAll([
        const SizedBox(height: 14),
        _passwordField(context, busy: busy),
      ]);
      if (_mode == AuthMode.signIn) {
        widgets.add(
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed:
                  busy ? null : () => _switchMode(AuthMode.reset),
              style: TextButton.styleFrom(
                foregroundColor: palette.accent,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                minimumSize: const Size(48, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.authForgotPassword,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
        );
      }
    }

    if (banner != null) {
      widgets.addAll([const SizedBox(height: 12), banner]);
    }

    final needsConfirmation = _mode == AuthMode.signIn &&
        _method == _AuthMethod.password &&
        (state.errorCode == 'email_not_confirmed' ||
            state.errorCode == 'phone_not_confirmed');
    if (needsConfirmation) {
      widgets.addAll([
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: busy || remaining > 0
              ? null
              : () => _resend(_identifier.text.trim()),
          style: _outlinedActionStyle(context),
          icon: const Icon(Icons.mark_email_unread_outlined, size: 18),
          label: Text(
            remaining > 0
                ? l10n.authResendIn(remaining)
                : l10n.authResendEmail,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        _footerLink(
          context,
          l10n.authEnterCode,
          () => _enterVerify(
            identifier: _identifier.text.trim(),
            clearNotice: true,
          ),
          busy: busy,
        ),
      ]);
    }

    final showOtpSignUpFallback = _mode == AuthMode.signIn &&
        _method == _AuthMethod.otp &&
        state.errorCode == 'account_not_found';
    if (showOtpSignUpFallback) {
      widgets.addAll([
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: busy ? null : _createAccountAndSendCode,
          style: _outlinedActionStyle(context),
          icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
          label: Text(
            l10n.authCreateAccountSendCode,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ]);
    }

    final submitLabel = switch (_mode) {
      AuthMode.reset => l10n.authSubmitReset,
      _ => _method == _AuthMethod.otp
          ? l10n.authSubmitSendCode
          : (_mode == AuthMode.signIn
              ? l10n.authSubmitSignIn
              : l10n.authSubmitSignUp),
    };

    widgets.addAll([
      const SizedBox(height: 18),
      _primaryButton(
        context,
        submitLabel,
        enabled: !busy,
        busy: busy,
        onPressed: _submit,
      ),
    ]);

    if (_mode == AuthMode.signIn || _mode == AuthMode.signUp) {
      final useOtp = _method == _AuthMethod.password;
      widgets.addAll([
        const SizedBox(height: 6),
        _footerLink(
          context,
          useOtp ? l10n.authUseCodeInstead : l10n.authUsePasswordInstead,
          () => _setMethod(useOtp ? _AuthMethod.otp : _AuthMethod.password),
          busy: busy,
          icon: useOtp ? Icons.sms_outlined : Icons.password_rounded,
        ),
      ]);
    }

    widgets.addAll([
      const SizedBox(height: 2),
      _footerLink(
        context,
        switch (_mode) {
          AuthMode.signIn => l10n.authNoAccount,
          AuthMode.signUp => l10n.authHaveAccount,
          _ => l10n.authBackToSignIn,
        },
        () => _switchMode(
          _mode == AuthMode.signIn ? AuthMode.signUp : AuthMode.signIn,
        ),
        busy: busy,
      ),
    ]);
    return widgets;
  }

  Widget? _bannerFor(BuildContext context, CloudState state) {
    final notice = state.notice;
    final isError = notice == CloudNotice.error;
    final showSuccess = notice == CloudNotice.passwordResetSent ||
        (_mode == AuthMode.verify &&
            (notice == CloudNotice.otpSent ||
                notice == CloudNotice.confirmationResent));
    if (!isError && !showSuccess) return null;
    return _MessageBanner(
      message: cloudNoticeText(context, state),
      isError: isError,
    );
  }

  Widget _identifierField(
    BuildContext context, {
    required bool busy,
    required bool emailOnly,
  }) {
    final palette = context.worldPalette;
    final isSignUp = _mode == AuthMode.signUp;
    return TextField(
      controller: _identifier,
      focusNode: _identifierFocus,
      enabled: !busy,
      keyboardType: emailOnly ? TextInputType.emailAddress : TextInputType.text,
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: TextCapitalization.none,
      textInputAction:
          _showPassword ? TextInputAction.next : TextInputAction.done,
      autofillHints: emailOnly
          ? const [AutofillHints.email]
          : isSignUp
              ? const [
                  AutofillHints.newUsername,
                  AutofillHints.email,
                  AutofillHints.telephoneNumber,
                ]
              : const [
                  AutofillHints.username,
                  AutofillHints.email,
                  AutofillHints.telephoneNumber,
                ],
      onSubmitted: (_) {
        if (_showPassword) {
          _passwordFocus.requestFocus();
        } else {
          _submit();
        }
      },
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: palette.textPrimary,
      ),
      decoration: _decoration(
        context,
        label: emailOnly
            ? context.l10n.authEmailLabel
            : context.l10n.authIdentifierLabel,
        icon: emailOnly ? Icons.mail_outline_rounded : Icons.person_outline_rounded,
        errorText: _identifierError,
      ),
    );
  }

  Widget _passwordField(BuildContext context, {required bool busy}) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return TextField(
      controller: _password,
      focusNode: _passwordFocus,
      enabled: !busy,
      obscureText: _obscurePassword,
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.done,
      autofillHints: _mode == AuthMode.signUp
          ? const [AutofillHints.newPassword]
          : const [AutofillHints.password],
      onSubmitted: (_) => _submit(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: palette.textPrimary,
      ),
      decoration: _decoration(
        context,
        label: l10n.authPasswordLabel,
        icon: Icons.lock_outline_rounded,
        helperText: _passwordError == null && _mode == AuthMode.signUp
            ? l10n.authPasswordHint
            : null,
        errorText: _passwordError,
        suffix: IconButton(
          tooltip: _obscurePassword
              ? l10n.authShowPassword
              : l10n.authHidePassword,
          onPressed: busy
              ? null
              : () => setState(() => _obscurePassword = !_obscurePassword),
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 20,
            color: palette.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _codeField(BuildContext context, {required bool busy}) {
    final palette = context.worldPalette;
    return TextField(
      controller: _code,
      focusNode: _codeFocus,
      enabled: !busy,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      autocorrect: false,
      enableSuggestions: false,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.oneTimeCode],
      onSubmitted: (_) => _submit(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: TextStyle(
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w700,
        fontSize: 26,
        letterSpacing: 10,
        color: palette.textPrimary,
      ),
      decoration: _decoration(
        context,
        label: context.l10n.authCodeLabel,
        errorText: _codeError,
      ),
    );
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String label,
    IconData? icon,
    String? errorText,
    String? helperText,
    Widget? suffix,
  }) {
    final palette = context.worldPalette;
    final radius = BorderRadius.circular(16);
    return InputDecoration(
      labelText: label,
      errorText: errorText,
      errorMaxLines: 3,
      helperText: helperText,
      helperMaxLines: 2,
      helperStyle: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700,
        fontSize: 11.5,
        color: palette.textMuted,
      ),
      errorStyle: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
        fontSize: 12,
        color: palette.danger,
      ),
      labelStyle: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700,
        fontSize: 14.5,
        color: palette.textSecondary,
      ),
      floatingLabelStyle: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
        fontSize: 13,
        color: palette.accent,
      ),
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 20, color: palette.textMuted),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 48),
      suffixIcon: suffix,
      filled: true,
      fillColor: palette.bgElevated.withValues(alpha: 0.85),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: palette.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: palette.borderSubtle),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: palette.borderSubtle.withValues(alpha: 0.5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: palette.accent, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: palette.danger.withValues(alpha: 0.7)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: palette.danger, width: 1.6),
      ),
    );
  }

  Widget _primaryButton(
    BuildContext context,
    String label, {
    required bool enabled,
    required bool busy,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: JuicyButton(
        label: label,
        height: 52,
        fontSize: 16,
        radius: 16,
        enabled: enabled,
        loading: busy,
        onPressed: onPressed,
      ),
    );
  }

  ButtonStyle _outlinedActionStyle(BuildContext context) {
    final palette = context.worldPalette;
    return OutlinedButton.styleFrom(
      foregroundColor: palette.accent,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      side: BorderSide(color: palette.borderSubtle),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  Widget _footerLink(
    BuildContext context,
    String label,
    VoidCallback onTap, {
    required bool busy,
    IconData? icon,
  }) {
    final palette = context.worldPalette;
    final style = TextButton.styleFrom(
      foregroundColor: palette.accent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      minimumSize: const Size(48, 44),
    );
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
        fontSize: 13.5,
      ),
    );
    return Center(
      child: icon == null
          ? TextButton(
              onPressed: busy ? null : onTap,
              style: style,
              child: text,
            )
          : TextButton.icon(
              onPressed: busy ? null : onTap,
              style: style,
              icon: Icon(icon, size: 17),
              label: text,
            ),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [palette.primary, palette.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: palette.gold.withValues(alpha: 0.55),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.3),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, size: 32, color: Colors.white),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final color = isError ? palette.danger : palette.success;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  height: 1.35,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
