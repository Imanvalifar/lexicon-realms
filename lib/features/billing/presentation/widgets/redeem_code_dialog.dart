import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showRedeemCodeDialog(BuildContext context) async {
  final cubit = context.read<BillingCubit>();
  cubit.clearNotice();
  await showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<BillingCubit>.value(
      value: cubit,
      child: const RedeemCodeDialog(),
    ),
  );
  cubit.clearNotice();
}

class RedeemCodeDialog extends StatefulWidget {
  const RedeemCodeDialog({super.key});

  @override
  State<RedeemCodeDialog> createState() => _RedeemCodeDialogState();
}

class _RedeemCodeDialogState extends State<RedeemCodeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController()..addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final cubit = context.read<BillingCubit>();
    final notice = cubit.state.notice;
    if (notice.isRedeem || notice == BillingNotice.error) {
      cubit.clearNotice();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<BillingCubit>().state;
    final cubit = context.read<BillingCubit>();
    final showNotice =
        state.notice.isRedeem || state.notice == BillingNotice.error;

    return BlocListener<BillingCubit, BillingState>(
      listenWhen: (previous, next) =>
          next.notice == BillingNotice.redeemSuccess &&
          previous.notice != BillingNotice.redeemSuccess,
      listener: (context, _) {
        final navigator = Navigator.of(context);
        unawaited(
          Future<void>.delayed(const Duration(milliseconds: 900), () {
            if (mounted) navigator.maybePop();
          }),
        );
      },
      child: AlertDialog(
        scrollable: true,
        backgroundColor: palette.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Row(
          children: [
            Icon(Icons.card_giftcard_rounded, color: palette.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.storeRedeemCode,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.done,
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
                l10n.storeRedeemHint,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.none,
                autocorrect: false,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  labelText: l10n.storeCodeLabel,
                  filled: true,
                  fillColor: palette.bgElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _submit(cubit),
              ),
              if (showNotice) ...[
                const SizedBox(height: 10),
                Text(
                  noticeText(context, state),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: state.notice == BillingNotice.redeemSuccess
                        ? palette.success
                        : palette.danger,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              JuicyButton(
                label: l10n.storeRedeemSubmit,
                height: 50,
                fontSize: 16,
                enabled: !state.isBusy && _controller.text.trim().isNotEmpty,
                onPressed: () => _submit(cubit),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BillingCubit cubit) {
    final code = _controller.text.trim();
    if (code.isEmpty || cubit.state.isBusy) return;
    cubit.redeem(code);
  }
}

String noticeText(BuildContext context, BillingState state) {
  final l10n = context.l10n;
  return switch (state.notice) {
    BillingNotice.none => '',
    BillingNotice.purchaseSuccess => l10n.storePurchaseSuccess,
    BillingNotice.restoreComplete => l10n.storeRestoreComplete,
    BillingNotice.redeemSuccess => l10n.storeRedeemSuccess,
    BillingNotice.redeemInvalid => l10n.storeRedeemInvalid,
    BillingNotice.redeemExpired => l10n.storeRedeemExpired,
    BillingNotice.redeemUsed => l10n.storeRedeemUsed,
    BillingNotice.error => l10n.storeFailure,
    BillingNotice.canceled => l10n.storeCanceled,
    BillingNotice.checked => l10n.storeChecked,
  };
}
