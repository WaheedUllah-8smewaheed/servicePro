import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/offers/data/datasources/offers_remote_datasource.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/domain/repositories/offers_repository.dart';

class OffersRepositoryImpl implements OffersRepository {
  const OffersRepositoryImpl(this._remoteDataSource);

  final OffersRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<OfferEntity>>> getJobOffers(int jobId) async {
    try {
      final dtos = await _remoteDataSource.getJobOffers(jobId);
      return Success(dtos.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<OfferEntity>> submitOffer({
    required int jobId,
    required double price,
    required String etaText,
    String message = '',
  }) async {
    try {
      final dto = await _remoteDataSource.submitOffer(
        jobId: jobId,
        price: price,
        etaText: etaText,
        message: message,
      );
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<void>> acceptOffer(int offerId) async {
    try {
      await _remoteDataSource.acceptOffer(offerId);
      return const Success(null);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<void>> withdrawOffer(int offerId) async {
    try {
      await _remoteDataSource.withdrawOffer(offerId);
      return const Success(null);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaginatedMyOffers>> getMyOffers({int page = 1}) async {
    try {
      final dto = await _remoteDataSource.getMyOffers(page: page);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
