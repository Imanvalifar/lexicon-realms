import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';

import '../../domain/services/progression_domain_service.dart';

sealed class ProgressionEvent extends Equatable {
  const ProgressionEvent();

  @override
  List<Object?> get props => [];
}

final class ProgressionStarted extends ProgressionEvent {
  const ProgressionStarted();
}

final class ProgressionSessionCompleted extends ProgressionEvent {
  const ProgressionSessionCompleted(this.input);

  final SessionRewardInput input;

  @override
  List<Object?> get props => [input];
}

final class ProgressionOutcomeConsumed extends ProgressionEvent {
  const ProgressionOutcomeConsumed();
}

final class PlayerNameChanged extends ProgressionEvent {
  const PlayerNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// The one free selection made when first launch finishes. Opening a
/// preview, navigating back or cancelling authentication cannot recruit.
final class FirstHeroChosen extends ProgressionEvent {
  FirstHeroChosen(this.companionId, this.name);

  final String companionId;
  final String name;
  final completion = Completer<bool>();

  @override
  List<Object?> get props => [companionId, name];
}

final class CompanionSelected extends ProgressionEvent {
  const CompanionSelected(this.companionId);

  final String companionId;

  @override
  List<Object?> get props => [companionId];
}

final class CompanionUnlocked extends ProgressionEvent {
  const CompanionUnlocked(this.companionId);

  final String companionId;

  @override
  List<Object?> get props => [companionId];
}

final class CompanionUpgraded extends ProgressionEvent {
  const CompanionUpgraded(this.companionId);

  final String companionId;

  @override
  List<Object?> get props => [companionId];
}

final class SanctuaryBackdropPurchased extends ProgressionEvent {
  const SanctuaryBackdropPurchased(this.backdrop);

  final SanctuaryBackdrop backdrop;

  @override
  List<Object?> get props => [backdrop];
}

final class ShopItemPurchasedOrEquipped extends ProgressionEvent {
  const ShopItemPurchasedOrEquipped({
    required this.companionId,
    required this.itemId,
  });

  final String companionId;
  final String itemId;

  @override
  List<Object?> get props => [companionId, itemId];
}

/// Equip an already owned complete look in a single save. This cannot buy gear.
final class WardrobeSetEquipped extends ProgressionEvent {
  const WardrobeSetEquipped({required this.companionId, required this.setKey});

  final String companionId;
  final String setKey;

  @override
  List<Object?> get props => [companionId, setKey];
}

final class CompanionSlotOverridden extends ProgressionEvent {
  const CompanionSlotOverridden({
    required this.companionId,
    required this.slotKey,
    this.itemId,
  });

  final String companionId;
  final String slotKey;

  /// `null` restores the companion's signature default for the slot;
  /// `'none'` explicitly hides optional layers (headgear, offhand, cloak).
  final String? itemId;

  @override
  List<Object?> get props => [companionId, slotKey, itemId];
}

final class DailyWordStudied extends ProgressionEvent {
  const DailyWordStudied({required this.wordId, required this.dateKey});

  final String wordId;
  final String dateKey;

  @override
  List<Object?> get props => [wordId, dateKey];
}

final class PurchaseCreditRequested extends ProgressionEvent {
  PurchaseCreditRequested(this.transaction, this.coins, this.gems);

  final String transaction;
  final int coins;
  final int gems;
  final completion = Completer<bool>();

  @override
  List<Object?> get props => [transaction, coins, gems];
}
