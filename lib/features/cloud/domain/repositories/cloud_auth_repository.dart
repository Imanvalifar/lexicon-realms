import 'package:lexicon_realms/core/result/result.dart';

import '../entities/auth_identifier.dart';
import '../entities/cloud_models.dart';

abstract interface class CloudAuthRepository {
  CloudSession? get currentSession;

  bool get isAuthenticated;

  Future<Result<CloudSession?>> restoreSession();

  Future<Result<CloudSession>> refreshSession();

  Future<Result<AuthOutcome>> signUp({
    required AuthIdentifier identifier,
    required String password,
  });

  Future<Result<CloudSession>> signIn({
    required AuthIdentifier identifier,
    required String password,
  });

  Future<Result<void>> sendOtp({
    required AuthIdentifier identifier,
    required bool createUser,
  });

  Future<Result<CloudSession>> verifyOtp({
    required AuthIdentifier identifier,
    required String code,
  });

  Future<Result<void>> resendConfirmation(AuthIdentifier identifier);

  Future<Result<CloudUser>> updatePhone(String phone);

  Future<Result<CloudUser>> verifyPhoneChange({
    required String phone,
    required String code,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> requestPasswordReset(String email);

  Future<Result<void>> changePassword(String newPassword);

  Future<Result<void>> verifyPassword(String password);
}
