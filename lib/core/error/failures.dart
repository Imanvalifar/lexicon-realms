import 'package:equatable/equatable.dart';

/// Base domain failure. Failures are predictable, serializable domain-level
/// descriptions of what went wrong, decoupled from low-level exceptions.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class DataLoadFailure extends Failure {
  const DataLoadFailure(super.message);
}

final class AudioFailure extends Failure {
  const AudioFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}

sealed class BillingFailure extends Failure {
  const BillingFailure(super.message, {this.code});

  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class BillingUnavailableFailure extends BillingFailure {
  const BillingUnavailableFailure(super.message, {super.code});
}

final class BillingCanceledFailure extends BillingFailure {
  const BillingCanceledFailure(super.message, {super.code});
}

final class BillingVerificationFailure extends BillingFailure {
  const BillingVerificationFailure(super.message, {super.code});
}

final class BillingRedeemFailure extends BillingFailure {
  const BillingRedeemFailure(super.message, {super.code});
}

final class BillingPlatformFailure extends BillingFailure {
  const BillingPlatformFailure(super.message, {super.code});
}

sealed class CloudFailure extends Failure {
  const CloudFailure(super.message, {this.code});

  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class CloudAuthFailure extends CloudFailure {
  const CloudAuthFailure(super.message, {super.code});
}

final class CloudNetworkFailure extends CloudFailure {
  const CloudNetworkFailure(super.message, {super.code});
}

final class CloudRateLimitFailure extends CloudFailure {
  const CloudRateLimitFailure(super.message, {super.code});
}

final class CloudUnavailableFailure extends CloudFailure {
  const CloudUnavailableFailure(super.message, {super.code});
}

final class CloudSyncFailure extends CloudFailure {
  const CloudSyncFailure(super.message, {super.code});
}
