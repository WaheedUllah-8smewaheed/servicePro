import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/domain/repositories/offers_repository.dart';

class SubmitOfferUseCase {
  const SubmitOfferUseCase(this._repository);

  final OffersRepository _repository;

  Future<Result<OfferEntity>> call({
    required int jobId,
    required double price,
    required String etaText,
    String message = '',
  }) async {
    if (price <= 0) {
      return const Error(
          ValidationFailure('Offer price must be greater than zero.'));
    }
    if (etaText.trim().isEmpty) {
      return const Error(
          ValidationFailure('Estimated arrival time is required.'));
    }
    return _repository.submitOffer(
      jobId: jobId,
      price: price,
      etaText: etaText.trim(),
      message: message.trim(),
    );
  }
}
