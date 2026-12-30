import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/offers/data/datasources/offers_remote_datasource.dart';
import 'package:mobile/features/offers/data/models/offer_dto.dart';
import 'package:mobile/features/offers/data/repositories/offers_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockOffersRemoteDataSource extends Mock
    implements OffersRemoteDataSource {}

void main() {
  late MockOffersRemoteDataSource mockRemote;
  late OffersRepositoryImpl repository;

  setUp(() {
    mockRemote = MockOffersRemoteDataSource();
    repository = OffersRepositoryImpl(mockRemote);
  });

  test(
      'submitOffer maps 400 insufficient credits to InsufficientCreditsFailure',
      () async {
    when(
      () => mockRemote.submitOffer(
        jobId: 1,
        price: 1500,
        etaText: '30 mins',
        message: 'Ready',
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/api/v1/jobs/1/offers/'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/api/v1/jobs/1/offers/'),
          statusCode: 400,
          data: {
            'success': false,
            'error': {
              'type': 'InsufficientBalanceError',
              'message':
                  'Insufficient wallet credits. Action requires 10.00 credits, but current balance is 0.00 credits.',
            },
          },
        ),
      ),
    );

    final result = await repository.submitOffer(
      jobId: 1,
      price: 1500,
      etaText: '30 mins',
      message: 'Ready',
    );

    expect(result, isA<Error<dynamic>>());
    expect(result.failureOrNull, isA<InsufficientCreditsFailure>());
    expect(
      result.failureOrNull?.message,
      contains('Insufficient wallet credits'),
    );
  });

  test('submitOffer returns OfferEntity on success', () async {
    final dto = OfferDto(
      id: 10,
      jobId: 1,
      workerId: 3,
      workerName: 'Tariq Mehmood',
      workerTier: 'verified',
      workerRatingAvg: 4.8,
      workerRatingCount: 12,
      workerJobsCompleted: 15,
      price: 1400,
      etaText: '30 mins',
      message: 'I have replacement valves.',
      status: 'pending',
      createdAt: DateTime(2026, 11, 11),
    );

    when(
      () => mockRemote.submitOffer(
        jobId: 1,
        price: 1400,
        etaText: '30 mins',
        message: 'I have replacement valves.',
      ),
    ).thenAnswer((_) async => dto);

    final result = await repository.submitOffer(
      jobId: 1,
      price: 1400,
      etaText: '30 mins',
      message: 'I have replacement valves.',
    );

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull?.price, 1400);
    expect(result.dataOrNull?.workerName, 'Tariq Mehmood');
  });
}
