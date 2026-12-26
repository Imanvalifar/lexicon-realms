import '../entities/billing_models.dart';

abstract interface class RedeemCodeCodec {
  String encode(RedeemCodePayload payload);

  RedeemCodePayload? decode(String code);
}
