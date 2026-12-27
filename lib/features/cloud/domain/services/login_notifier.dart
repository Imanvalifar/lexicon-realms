import '../entities/cloud_models.dart';

abstract interface class LoginNotifier {
  Future<void> notifyLogin(CloudSession session);
}
