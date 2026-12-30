import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/domain/repositories/offers_repository.dart';

class GetJobOffersUseCase {
  const GetJobOffersUseCase(this._repository);

  final OffersRepository _repository;

  Future<Result<List<OfferEntity>>> call(int jobId) {
    return _repository.getJobOffers(jobId);
  }
}
