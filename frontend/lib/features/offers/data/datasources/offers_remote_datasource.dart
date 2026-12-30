import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/offers/data/models/offer_dto.dart';

abstract interface class OffersRemoteDataSource {
  Future<List<OfferDto>> getJobOffers(int jobId);

  Future<OfferDto> submitOffer({
    required int jobId,
    required double price,
    required String etaText,
    String message = '',
  });

  Future<void> acceptOffer(int offerId);

  Future<void> withdrawOffer(int offerId);

  Future<PaginatedMyOffersDto> getMyOffers({int page = 1});
}

class OffersRemoteDataSourceImpl implements OffersRemoteDataSource {
  const OffersRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<OfferDto>> getJobOffers(int jobId) async {
    final response =
        await _dio.get<Map<String, dynamic>>(ApiEndpoints.jobOffers(jobId));
    final list = response.data?['offers'] as List<dynamic>? ?? <dynamic>[];
    return list
        .map((e) => OfferDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<OfferDto> submitOffer({
    required int jobId,
    required double price,
    required String etaText,
    String message = '',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.jobOffers(jobId),
      data: {
        'price': price.toStringAsFixed(2),
        'eta_text': etaText,
        'message': message,
      },
    );
    final offerJson = response.data!['offer'] as Map<String, dynamic>;
    return OfferDto.fromJson(offerJson);
  }

  @override
  Future<void> acceptOffer(int offerId) async {
    await _dio.post<Map<String, dynamic>>(ApiEndpoints.offerAccept(offerId));
  }

  @override
  Future<void> withdrawOffer(int offerId) async {
    await _dio.post<Map<String, dynamic>>(ApiEndpoints.offerWithdraw(offerId));
  }

  @override
  Future<PaginatedMyOffersDto> getMyOffers({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.myOffers,
      queryParameters: {'page': page},
    );
    return PaginatedMyOffersDto.fromJson(response.data!);
  }
}
