import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/payments/domain/entities/payment_entity.dart';

abstract interface class PaymentsRemoteDataSource {
  Future<List<PaymentMethodEntity>> getPaymentMethods();

  Future<List<PaymentEntity>> getPaymentsForJob(int jobId);

  Future<PaymentEntity> initiatePayment({
    required int jobId,
    required String method,
    String payerMobile = '',
  });

  Future<PaymentEntity> refreshPayment(String paymentId);

  Future<List<PlatformAccountEntity>> getPlatformAccounts(String method);

  Future<PaymentEntity> submitProof({
    required String paymentId,
    required XFile proofImage,
    required String transactionId,
  });

  Future<PaymentEntity> confirmCashReceived(int jobId);
}

class PaymentsRemoteDataSourceImpl implements PaymentsRemoteDataSource {
  const PaymentsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<PaymentMethodEntity>> getPaymentMethods() async {
    final response =
        await _dio.get<Map<String, dynamic>>(ApiEndpoints.paymentMethods);
    final methods = response.data!['methods'] as List<dynamic>;
    return methods
        .map((item) {
          final json = item as Map<String, dynamic>;
          return PaymentMethodEntity(
            code: json['code'] as String,
            name: json['name'] as String,
            type: json['type'] as String,
            enabled: json['enabled'] as bool,
            helperText: json['helper_text'] as String,
          );
        })
        .where((method) => method.enabled)
        .toList();
  }

  @override
  Future<List<PaymentEntity>> getPaymentsForJob(int jobId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.myPayments,
      queryParameters: {'job_id': jobId},
    );
    final data = response.data;
    final List<dynamic> results;
    if (data is List<dynamic>) {
      results = data;
    } else if (data is Map<String, dynamic> &&
        data['results'] is List<dynamic>) {
      results = data['results'] as List<dynamic>;
    } else {
      throw const FormatException('Unexpected payments response.');
    }

    return results
        .map((item) => _paymentFromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PaymentEntity> initiatePayment({
    required int jobId,
    required String method,
    String payerMobile = '',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.jobPay(jobId),
      data: {
        'method': method,
        if (payerMobile.isNotEmpty) 'payer_mobile': payerMobile,
      },
    );
    return _paymentFromJson(response.data!['payment'] as Map<String, dynamic>);
  }

  @override
  Future<PaymentEntity> refreshPayment(String paymentId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.paymentDetail(paymentId),
    );
    return _paymentFromJson(response.data!['payment'] as Map<String, dynamic>);
  }

  @override
  Future<List<PlatformAccountEntity>> getPlatformAccounts(String method) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.paymentPlatformAccounts,
      queryParameters: {'method': method},
    );
    final accounts = response.data!['accounts'] as List<dynamic>;
    return accounts.map((item) {
      final json = item as Map<String, dynamic>;
      return PlatformAccountEntity(
        accountTitle: json['account_title'] as String,
        accountIdentifier: json['account_identifier'] as String,
        bankName: json['bank_name'] as String,
        instructions: json['instructions'] as String,
      );
    }).toList();
  }

  @override
  Future<PaymentEntity> submitProof({
    required String paymentId,
    required XFile proofImage,
    required String transactionId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.paymentSubmitProof(paymentId),
      data: FormData.fromMap({
        'proof_image': MultipartFile.fromBytes(
          await proofImage.readAsBytes(),
          filename: proofImage.name,
        ),
        'submitted_txn_id': transactionId,
      }),
    );
    return _paymentFromJson(response.data!['payment'] as Map<String, dynamic>);
  }

  @override
  Future<PaymentEntity> confirmCashReceived(int jobId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.cashWorkerConfirm(jobId),
    );
    return _paymentFromJson(response.data!['payment'] as Map<String, dynamic>);
  }

  PaymentEntity _paymentFromJson(Map<String, dynamic> json) {
    return PaymentEntity(
      id: json['id'] as String,
      jobId: json['job_id'] as int,
      amount: double.parse(json['amount'].toString()),
      workerPayout: double.parse(json['worker_payout'].toString()),
      method: json['method'] as String,
      methodDisplay: json['method_display'] as String,
      status: json['status'] as String,
      statusDisplay: json['status_display'] as String,
      referenceCode: json['reference_code'] as String,
      failureReason: json['failure_reason'] as String? ?? '',
      cashCustomerConfirmed: json['cash_customer_confirmed'] as bool,
      cashWorkerConfirmed: json['cash_worker_confirmed'] as bool,
    );
  }
}
