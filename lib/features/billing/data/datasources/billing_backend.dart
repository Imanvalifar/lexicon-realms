/// Normalized responses from the app's own authenticated HTTPS service.
/// The host binds a verified subject and this installation's wallet to a
/// session. Authentication tokens and phone numbers never pass through UI
/// state, callbacks or the purchase cache.
abstract interface class BillingBackend {
  Future<List<dynamic>> catalog();

  /// Passive requests are local only and must never prompt for credentials.
  /// Interactive requests may start phone verification after explicit consent.
  Future<String?> session({required String wallet, required bool interactive});

  /// Check again after each await. Sign-out/account change invalidates access.
  String? get currentSubject;
  Stream<void> get accountChanges;
  Future<Map<String, dynamic>> checkout(
    String subject,
    String sku,
    String quote,
  );
  Future<Map<String, dynamic>> reconcile(String subject);
  Future<void> acknowledge(String subject, String purchaseId);
}

abstract interface class CheckoutLauncher {
  Future<bool> available();
  Future<bool> launch(String package, String nonce);
  Stream<void> get returns;
}

abstract interface class BillingCache {
  Future<String?> read(String key);
  Future<void> write(String key, String json);
}
