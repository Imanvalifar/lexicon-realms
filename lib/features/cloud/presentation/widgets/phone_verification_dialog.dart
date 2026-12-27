import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showPhoneVerificationDialog(BuildContext context) {
  final cubit = context.read<CloudCubit>()..clearNotice();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<CloudCubit>.value(
      value: cubit,
      child: const PhoneVerificationDialog(),
    ),
  );
}

class PhoneVerificationDialog extends StatefulWidget {
  const PhoneVerificationDialog({super.key});

  @override
  State<PhoneVerificationDialog> createState() =>
      _PhoneVerificationDialogState();
}

class _PhoneVerificationDialogState extends State<PhoneVerificationDialog> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  bool _codeStep = false;
  String? _localError;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  bool _isValidPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('989') && digits.length == 12) return true;
    if (digits.startsWith('09') && digits.length == 11) return true;
    return false;
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final cubit = context.read<CloudCubit>();
    setState(() => _localError = null);
    if (!_codeStep) {
      if (!_isValidPhone(_phone.text)) {
        setState(() => _localError = l10n.authErrorInvalidPhone);
        return;
      }
      await cubit.updatePhone(_phone.text);
      return;
    }
    if (_code.text.trim().length != 6) {
      setState(() => _localError = l10n.authErrorCodeInvalid);
      return;
    }
    await cubit.verifyPhoneChange(
      phone: _phone.text,
      code: _code.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<CloudCubit>().state;
    final showNotice = state.notice == CloudNotice.error ||
        state.notice == CloudNotice.phoneCodeSent;

    return BlocListener<CloudCubit, CloudState>(
      listenWhen: (previous, next) => next.notice != previous.notice,
      listener: (context, next) {
        if (next.notice == CloudNotice.phoneCodeSent) {
          setState(() {
            _codeStep = true;
            _localError = null;
          });
        } else if (next.notice == CloudNotice.phoneVerified && mounted) {
          Navigator.of(context).pop();
        }
      },
      child: AlertDialog(
        backgroundColor: palette.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Row(
          children: [
            Icon(Icons.sms_outlined, color: palette.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.authPhoneTitle,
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
                Text(
                  _codeStep
                      ? l10n.authPhoneCodeHint(_phone.text.trim())
                      : l10n.authPhoneHint,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _codeStep ? _code : _phone,
                  keyboardType: _codeStep
                      ? TextInputType.number
                      : TextInputType.phone,
                  inputFormatters: _codeStep
                      ? [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ]
                      : null,
                  autocorrect: false,
                  textAlign: _codeStep ? TextAlign.center : TextAlign.start,
                  textInputAction: TextInputAction.done,
                  style: TextStyle(
                    fontFamily: _codeStep ? 'Fredoka' : 'Nunito',
                    fontWeight: FontWeight.w700,
                    fontSize: _codeStep ? 24 : 15,
                    letterSpacing: _codeStep ? 8 : 0,
                  ),
                  decoration: _decoration(
                    context,
                    _codeStep ? l10n.authCodeLabel : l10n.authPhoneLabel,
                  ).copyWith(counterText: ''),
                  onSubmitted: (_) => _submit(),
                ),
                if (_localError != null) ...[
                  const SizedBox(height: 10),
                  _message(context, _localError!, palette.danger),
                ],
                if (showNotice) ...[
                  const SizedBox(height: 10),
                  _message(
                    context,
                    cloudNoticeText(context, state),
                    cloudNoticeIsError(state)
                        ? palette.danger
                        : palette.success,
                  ),
                ],
                const SizedBox(height: 16),
                JuicyButton(
                  label: _codeStep
                      ? l10n.authPhoneVerify
                      : l10n.authPhoneSubmit,
                  height: 50,
                  fontSize: 16,
                  enabled: !state.isBusy,
                  onPressed: _submit,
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
