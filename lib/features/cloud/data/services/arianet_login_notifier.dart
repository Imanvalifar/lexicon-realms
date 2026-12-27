import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/services/login_notifier.dart';

final class ArianetLoginNotifier implements LoginNotifier {
  const ArianetLoginNotifier({required ArianetApiClient api}) : _api = api;

  final ArianetApiClient _api;

  @override
  Future<void> notifyLogin(CloudSession session) async {
    try {
      await _api.notifyLogin(session.accessToken);
    } catch (_) {
      return;
    }
  }
}
