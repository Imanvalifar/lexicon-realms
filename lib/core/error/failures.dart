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
