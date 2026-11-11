import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/offers/domain/repositories/offers_repository.dart';

class AcceptOfferUseCase {
  const AcceptOfferUseCase(this._repository);

  final OffersRepository _repository;

  Future<Result<void>> call(int offerId) {
    return _repository.acceptOffer(offerId);
  }
}
