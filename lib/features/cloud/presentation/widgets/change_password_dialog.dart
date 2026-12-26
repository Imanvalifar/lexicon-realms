import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_messages.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showChangePasswordDialog(BuildContext context) {
  final cubit = context.read<CloudCubit>()..clearNotice();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<CloudCubit>.value(
      value: cubit,
      child: const ChangePasswordDialog(),
    ),
  );
}

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  late final TextEditingController _password;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _password = TextEditingController()..addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _password
      ..removeListener(_onInputChanged)
      ..dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (_localError != null) setState(() => _localError = null);
  }

  Future<void> _submit() async {
    final cubit = context.read<CloudCubit>();
    final value = _password.text;
    if (value.length < 6) {
      setState(() => _localError = context.l10n.authErrorPasswordShort);
      return;
    }
    setState(() => _localError = null);
    final ok = await cubit.changePassword(value);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<CloudCubit>().state;
    final showServerError = state.notice == CloudNotice.error;

    return AlertDialog(
      backgroundColor: palette.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      title: Row(
        children: [
          Icon(Icons.lock_outline_rounded, color: palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.cloudChangePasswordTitle,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cloudNewPasswordHint,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                labelText: l10n.authNewPasswordLabel,
                filled: true,
                fillColor: palette.bgElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_localError != null) ...[
              const SizedBox(height: 10),
              Text(
                _localError!,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: palette.danger,
                ),
              ),
            ],
            if (showServerError) ...[
              const SizedBox(height: 10),
              Text(
                cloudNoticeText(context, state),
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
              label: l10n.cloudSave,
              height: 50,
              fontSize: 16,
              enabled: !state.isBusy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
