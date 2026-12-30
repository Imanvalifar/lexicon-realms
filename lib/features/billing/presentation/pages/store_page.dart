import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_state.dart';
import 'package:lexicon_realms/features/billing/presentation/widgets/redeem_code_dialog.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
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

    final sibApp = cubit.provider == StoreProvider.sibApp;
    final ready = state.status == BillingStatus.ready;
    final canPurchase = ready && state.canLaunch && !state.pending;
    final unavailable = switch (cubit.provider) {
      StoreProvider.none => l10n.storeDisabled,
      StoreProvider.cafeBazaar => l10n.storeUnavailable,
      StoreProvider.sibApp => l10n.storeSibDisabled,
    };
    final failed = state.status == BillingStatus.failure;
    final premium = state.entitlementIds.contains(
      BillingCatalog.premiumEntitlement,
    );
    Future<void> start(Future<void> Function() action) async {
      if (sibApp) {
        final approved = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            backgroundColor: palette.bgSurface,
            title: Text(l10n.storeConsent),
            content: Text(l10n.storeConsentBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l10n.storeCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(l10n.storeConsentContinue),
              ),
            ],
          ),
        );
        if (approved != true || !context.mounted) return;
      }
      await action();
    }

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
              GuideButton(GuideId.store, ready: !state.isBusy),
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
                GuideTarget(
                  GuideId.store,
                  0,
                  child: Text(
                    l10n.storeFree,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (premium || state.plans.isNotEmpty)
                  _PremiumBanner(
                    label: l10n.storePremiumActive,
                    badge: l10n.storePremiumBadge,
                  ),
                for (final plan in state.plans) ...[
                  const SizedBox(height: 10),
                  _StatusBanner(
                    message: [
                      _title(plan.product!, l10n),
                      l10n.storeUntil(
                        DateFormat.yMMMd(l10n.localeName)
                            .add_Hm()
                            .format(plan.expiresAt!.toLocal()),
                      ),
                      if (plan.nonRenewing) l10n.storeNonRenewing,
                    ].join(' · '),
                    color: palette.textPrimary,
                  ),
                ],
                if (failed || state.status == BillingStatus.unavailable) ...[
                  const SizedBox(height: 10),
                  _StatusBanner(
                    message: failed ? l10n.storeVerifyFailed : unavailable,
                    color: failed ? palette.danger : palette.textSecondary,
                  ),
                  if (failed && sibApp && (premium || state.plans.isNotEmpty))
                    Text(
                      l10n.storeCache,
                      style: TextStyle(color: palette.textSecondary),
                    ),
                ],
                if (ready && sibApp && !state.canLaunch)
                  _StatusBanner(
                    message: l10n.storeSibMissing,
                    color: palette.textSecondary,
                  ),
                if (state.pending) ...[
                  const SizedBox(height: 10),
                  GuideTarget(
                    GuideId.store,
                    1,
                    child: Semantics(
                      liveRegion: true,
                      child: _StatusBanner(
                        message: l10n.storePending,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  if (state.canDismiss)
                    Text(
                      l10n.storeDismissNote,
                      style: TextStyle(color: palette.textSecondary),
                    ),
                ],
                if (failed ||
                    state.pending ||
                    (ready && !state.canLaunch) ||
                    (!sibApp &&
                        cubit.provider != StoreProvider.none &&
                        state.status == BillingStatus.unavailable))
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: state.isBusy
                            ? null
                            : () => cubit.initialize(force: true),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(
                          state.pending ? l10n.storeCheck : l10n.retry,
                        ),
                      ),
                      if (state.canDismiss)
                        TextButton(
                          onPressed: state.isBusy ? null : cubit.stopWaiting,
                          child: Text(l10n.storeDismiss),
                        ),
                    ],
                  ),
                if (ready && state.offers.isEmpty && !state.pending)
                  _StatusBanner(
                    message: l10n.storeEmpty,
                    color: palette.textSecondary,
                  ),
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
                      disabled:
                          state.isBusy ||
                          !canPurchase ||
                          offer.priceLabel == null,
                      onBuy: () => start(() => cubit.purchase(offer.product)),
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if (cubit.provider != StoreProvider.none &&
                        state.status != BillingStatus.unavailable)
                      OutlinedButton.icon(
                        onPressed: state.isBusy || !ready
                            ? null
                            : () => start(cubit.restore),
                        icon: state.isRestoring
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.restore_rounded),
                        label: Text(l10n.storeRestore),
                      ),
                    OutlinedButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () => showRedeemCodeDialog(context),
                      icon: Icon(
                        Icons.card_giftcard_rounded,
                        color: palette.gold,
                      ),
                      label: Text(l10n.storeRedeemCode),
                    ),
                  ],
                ),
                if (ready) ...[
                  const SizedBox(height: 18),
                  Text(
                    sibApp ? l10n.storeSibNote : l10n.storeBazaarNote,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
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
    final icon = product.entitlementId != null
        ? Icons.workspace_premium_rounded
        : product.rewardGems > 0
        ? Icons.diamond_outlined
        : Icons.monetization_on_outlined;
    final accent = product.entitlementId != null
        ? palette.gold
        : palette.accent;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (MediaQuery.sizeOf(context).width > 380)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: accent, size: 25),
            ),
          if (MediaQuery.sizeOf(context).width > 380) const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(product, l10n),
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _benefit(product, l10n),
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
            width: 88,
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

String _title(BillingProduct product, AppLocalizations l10n) {
  if (!l10n.isPersian) return product.title;
  return product.titleFa ?? _benefit(product, l10n);
}

String _benefit(BillingProduct product, AppLocalizations l10n) =>
    switch (product.type) {
      BillingProductType.nonConsumable => l10n.storeLifetime,
      BillingProductType.subscription =>
        product.months == 1 ? l10n.storeMonth : l10n.storeTerm(product.months),
      BillingProductType.consumable => [
        if (product.rewardCoins > 0) l10n.storeCoins(product.rewardCoins),
        if (product.rewardGems > 0) l10n.storeGems(product.rewardGems),
      ].join(' + '),
    };
