import 'package:lexicon_realms/core/result/result.dart';

import '../entities/cloud_models.dart';

abstract interface class CloudAuthRepository {
  CloudSession? get currentSession;

  bool get isAuthenticated;

  Future<Result<CloudSession?>> restoreSession();

  Future<Result<CloudSession>> refreshSession();

  Future<Result<AuthOutcome>> signUp({
    required String email,
    required String password,
  });

  Future<Result<CloudSession>> signIn({
    required String email,
    required String password,
  });

  Future<Result<CloudSession>> verifyEmail({
    required String email,
    required String code,
  });

  Future<Result<void>> resendConfirmation(String email);

  Future<Result<CloudUser>> updatePhone(String phone);

  Future<Result<CloudUser>> verifyPhoneChange({
    required String phone,
    required String code,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> requestPasswordReset(String email);

  Future<Result<void>> changePassword(String newPassword);
}
