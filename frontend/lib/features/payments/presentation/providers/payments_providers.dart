import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/features/payments/data/datasources/payments_remote_datasource.dart';
import 'package:mobile/features/payments/data/repositories/payments_repository_impl.dart';
import 'package:mobile/features/payments/domain/entities/payment_entity.dart';
import 'package:mobile/features/payments/domain/repositories/payments_repository.dart';

final paymentsRemoteDataSourceProvider =
    Provider<PaymentsRemoteDataSource>((ref) {
  return PaymentsRemoteDataSourceImpl(ref.watch(dioProvider));
});

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsRepositoryImpl(ref.watch(paymentsRemoteDataSourceProvider));
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethodEntity>>(
  (ref) async {
    final result =
        await ref.watch(paymentsRepositoryProvider).getPaymentMethods();
    return switch (result) {
      Success(:final data) => data,
      Error(:final failure) => throw failure,
    };
  },
);

final jobPaymentProvider =
    FutureProvider.family<PaymentEntity?, int>((ref, jobId) async {
  final result =
      await ref.watch(paymentsRepositoryProvider).getPaymentsForJob(jobId);
  return switch (result) {
    Success(:final data) => data.isEmpty ? null : data.first,
    Error(:final failure) => throw failure,
  };
});

final platformAccountsProvider =
    FutureProvider.family<List<PlatformAccountEntity>, String>(
  (ref, method) async {
    final result =
        await ref.watch(paymentsRepositoryProvider).getPlatformAccounts(method);
    return switch (result) {
      Success(:final data) => data,
      Error(:final failure) => throw failure,
    };
  },
);
