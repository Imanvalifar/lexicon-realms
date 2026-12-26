import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_state.dart';
import 'package:lexicon_realms/features/billing/presentation/widgets/redeem_code_dialog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showStorePage(BuildContext context) {
  final cubit = context.read<BillingCubit>();
  if (cubit.state.status == BillingStatus.initial) {
    unawaited(cubit.initialize());
  }
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider<BillingCubit>.value(
        value: cubit,
        child: const StorePage(),
      ),
    ),
  );
}

class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final state = context.watch<BillingCubit>().state;
    final cubit = context.read<BillingCubit>();

    final canPurchase = state.status == BillingStatus.ready;

    return BlocListener<BillingCubit, BillingState>(
      listenWhen: (previous, next) =>
          next.notice != BillingNotice.none &&
          next.notice != previous.notice &&
          !next.notice.isRedeem,
      listener: (context, state) {
        final text = noticeText(context, state);
        if (text.isEmpty) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
      },
      child: AmbientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Text(
              l10n.storeTitle,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            actions: [
              IconButton(
                tooltip: l10n.done,
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close_rounded, color: palette.textSecondary),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                Text(
                  l10n.storeSubtitle,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                if (state.entitlementIds.contains(BillingCatalog.premiumEntitlement))
                  _PremiumBanner(
                    label: l10n.storePremiumActive,
                    badge: l10n.storePremiumBadge,
                  ),
                if (state.status == BillingStatus.unavailable ||
                    state.status == BillingStatus.failure) ...[
                  const SizedBox(height: 10),
                  _StatusBanner(
                    message: state.status == BillingStatus.unavailable
                        ? l10n.storeUnavailable
                        : (state.errorDetail ?? l10n.storeFailure),
                    color: palette.danger,
                  ),
                ],
                const SizedBox(height: 16),
                if (state.status == BillingStatus.loading &&
                    state.offers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(color: palette.accent),
                    ),
                  )
                else
                  for (final offer in state.offers) ...[
                    _OfferCard(
                      offer: offer,
                      busy: state.busyProductId == offer.product.id,
                      disabled: state.isBusy || !canPurchase,
                      onBuy: () => cubit.purchase(offer.product),
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.isBusy || !canPurchase
                            ? null
                            : cubit.restore,
                        icon: state.isRestoring
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: palette.accent,
                                ),
                              )
                            : Icon(Icons.restore_rounded, color: palette.accent),
                        label: Text(
                          l10n.storeRestore,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: palette.borderSubtle),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showRedeemCodeDialog(context),
                        icon: Icon(Icons.card_giftcard_rounded, color: palette.gold),
                        label: Text(
                          l10n.storeRedeemCode,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: palette.borderSubtle),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 15,
                      color: palette.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.storeBazaarNote,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.textMuted,
                      ),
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

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner({required this.label, required this.badge});

  final String label;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderColor: palette.gold.withValues(alpha: 0.5),
      gradient: LinearGradient(
        colors: [
          palette.gold.withValues(alpha: 0.22),
          palette.gold.withValues(alpha: 0.06),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.workspace_premium_rounded, color: palette.gold, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: palette.gold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: palette.gold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w900,
                fontSize: 10,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message, required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.busy,
    required this.disabled,
    required this.onBuy,
  });

  final StoreOffer offer;
  final bool busy;
  final bool disabled;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final product = offer.product;
    final icon = switch (product.id) {
      'premium_lifetime' => Icons.workspace_premium_rounded,
      'gem_pack_50' => Icons.diamond_outlined,
      _ => Icons.monetization_on_outlined,
    };
    final accent = product.entitlementId != null ? palette.gold : palette.accent;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: accent, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.description,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  offer.priceLabel ?? l10n.storePriceUnavailable,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 96,
            child: offer.owned
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: palette.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        l10n.storeOwned,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: palette.success,
                        ),
                      ),
                    ),
                  )
                : JuicyButton(
                    label: busy ? '…' : l10n.storeBuy,
                    height: 44,
                    fontSize: 14,
                    radius: 14,
                    color: accent,
                    shadowColor: accent.withValues(alpha: 0.6),
                    enabled: !disabled,
                    onPressed: onBuy,
                  ),
          ),
        ],
      ),
    );
  }
}
