/// Completes after durable credit. False means this exact transaction was
/// already applied. Failures must throw so the caller can retry safely.
typedef PurchaseCredit = Future<bool> Function(
  String transaction,
  int coins,
  int gems,
);
