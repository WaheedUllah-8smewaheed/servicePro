import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/payments/domain/entities/payment_entity.dart';

abstract interface class PaymentsRepository {
  Future<Result<List<PaymentMethodEntity>>> getPaymentMethods();

  Future<Result<List<PaymentEntity>>> getPaymentsForJob(int jobId);

  Future<Result<PaymentEntity>> initiatePayment({
    required int jobId,
    required String method,
    String payerMobile = '',
  });

  Future<Result<PaymentEntity>> refreshPayment(String paymentId);

  Future<Result<List<PlatformAccountEntity>>> getPlatformAccounts(
    String method,
  );

  Future<Result<PaymentEntity>> submitProof({
    required String paymentId,
    required XFile proofImage,
    required String transactionId,
  });

  Future<Result<PaymentEntity>> confirmCashReceived(int jobId);
}
