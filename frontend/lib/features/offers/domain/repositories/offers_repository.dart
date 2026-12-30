import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';

abstract interface class OffersRepository {
  Future<Result<List<OfferEntity>>> getJobOffers(int jobId);

  Future<Result<OfferEntity>> submitOffer({
    required int jobId,
    required double price,
    required String etaText,
    String message = '',
  });

  Future<Result<void>> acceptOffer(int offerId);

  Future<Result<void>> withdrawOffer(int offerId);

  Future<Result<PaginatedMyOffers>> getMyOffers({int page = 1});
}
