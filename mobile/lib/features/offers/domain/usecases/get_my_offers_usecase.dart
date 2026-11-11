import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/domain/repositories/offers_repository.dart';

class GetMyOffersUseCase {
  const GetMyOffersUseCase(this._repository);

  final OffersRepository _repository;

  Future<Result<PaginatedMyOffers>> call({int page = 1}) {
    return _repository.getMyOffers(page: page);
  }
}
