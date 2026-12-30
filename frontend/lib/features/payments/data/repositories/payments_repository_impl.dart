import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/payments/data/datasources/payments_remote_datasource.dart';
import 'package:mobile/features/payments/domain/entities/payment_entity.dart';
import 'package:mobile/features/payments/domain/repositories/payments_repository.dart';

class PaymentsRepositoryImpl implements PaymentsRepository {
  const PaymentsRepositoryImpl(this._remoteDataSource);

  final PaymentsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<PaymentMethodEntity>>> getPaymentMethods() async {
    try {
      return Success(await _remoteDataSource.getPaymentMethods());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<List<PaymentEntity>>> getPaymentsForJob(int jobId) async {
    try {
      return Success(await _remoteDataSource.getPaymentsForJob(jobId));
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaymentEntity>> initiatePayment({
    required int jobId,
    required String method,
    String payerMobile = '',
  }) async {
    try {
      return Success(
        await _remoteDataSource.initiatePayment(
          jobId: jobId,
          method: method,
          payerMobile: payerMobile,
        ),
      );
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaymentEntity>> refreshPayment(String paymentId) async {
    try {
      return Success(await _remoteDataSource.refreshPayment(paymentId));
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<List<PlatformAccountEntity>>> getPlatformAccounts(
    String method,
  ) async {
    try {
      return Success(await _remoteDataSource.getPlatformAccounts(method));
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaymentEntity>> submitProof({
    required String paymentId,
    required XFile proofImage,
    required String transactionId,
  }) async {
    try {
      return Success(
        await _remoteDataSource.submitProof(
          paymentId: paymentId,
          proofImage: proofImage,
          transactionId: transactionId,
        ),
      );
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaymentEntity>> confirmCashReceived(int jobId) async {
    try {
      return Success(await _remoteDataSource.confirmCashReceived(jobId));
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
