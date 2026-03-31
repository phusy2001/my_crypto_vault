import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures.
/// Use these in repository return types (Either of Failure or T).
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class WalletFailure extends Failure {
  const WalletFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class TransactionFailure extends Failure {
  const TransactionFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class EncryptionFailure extends Failure {
  const EncryptionFailure(super.message);
}
