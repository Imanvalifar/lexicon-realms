import 'package:flutter/foundation.dart';

import '../../domain/entities/billing_models.dart';

StoreProvider providerFor(
  TargetPlatform platform, {
  required bool web,
  required String distribution,
}) {
  if (web) return StoreProvider.none;
  return switch ((platform, distribution)) {
    (TargetPlatform.android, '' || 'bazaar') => StoreProvider.cafeBazaar,
    (TargetPlatform.iOS, 'sibapp') => StoreProvider.sibApp,
    _ => StoreProvider.none,
  };
}
