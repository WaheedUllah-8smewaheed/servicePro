import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/wallet/data/models/wallet_dto.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';

abstract interface class WalletRemoteDataSource {
  Future<WalletDto> getWallet();
  Future<List<WalletTopUpAccountEntity>> getTopUpAccounts();
  Future<List<WalletTopUpRequestEntity>> getTopUpRequests();
  Future<WalletTopUpRequestEntity> submitTopUp({
    required WalletTopUpAccountEntity account,
    required double amount,
    required String transactionId,
    required XFile proofImage,
  });
}

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  const WalletRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<WalletDto> getWallet() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.wallet);
    final walletJson = response.data!['wallet'] as Map<String, dynamic>;
    return WalletDto.fromJson(walletJson);
  }

  @override
  Future<List<WalletTopUpAccountEntity>> getTopUpAccounts() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.paymentPlatformAccounts,
    );
    final accounts = response.data!['accounts'] as List<dynamic>;
    return accounts
        .map((item) {
          final json = item as Map<String, dynamic>;
          return WalletTopUpAccountEntity(
            id: json['id'] as int,
            method: json['method'] as String,
            methodDisplay: json['method_display'] as String,
            accountTitle: json['account_title'] as String,
            accountIdentifier: json['account_identifier'] as String,
            bankName: json['bank_name'] as String,
            instructions: json['instructions'] as String,
          );
        })
        .where(
          (account) =>
              account.method == 'bank_transfer' || account.method == 'raast',
        )
        .toList();
  }

  @override
  Future<List<WalletTopUpRequestEntity>> getTopUpRequests() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.walletTopUps,
    );
    final requests = response.data!['requests'] as List<dynamic>;
    return requests
        .map(
          (item) => _topUpRequestFromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<WalletTopUpRequestEntity> submitTopUp({
    required WalletTopUpAccountEntity account,
    required double amount,
    required String transactionId,
    required XFile proofImage,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.walletTopUps,
      data: FormData.fromMap({
        'amount': amount.toStringAsFixed(2),
        'platform_account_id': account.id,
        'submitted_txn_id': transactionId,
        'proof_image': MultipartFile.fromBytes(
          await proofImage.readAsBytes(),
          filename: proofImage.name,
        ),
      }),
    );
    return _topUpRequestFromJson(
      response.data!['request'] as Map<String, dynamic>,
    );
  }

  WalletTopUpRequestEntity _topUpRequestFromJson(Map<String, dynamic> json) {
    final reviewedAt = json['reviewed_at'] as String?;
    return WalletTopUpRequestEntity(
      id: json['id'] as int,
      amount: double.parse(json['amount'].toString()),
      method: json['method'] as String,
      methodDisplay: json['method_display'] as String,
      accountTitle: json['account_title'] as String,
      accountIdentifier: json['account_identifier'] as String,
      submittedTxnId: json['submitted_txn_id'] as String,
      status: json['status'] as String,
      reviewNote: json['review_note'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      reviewedAt: reviewedAt == null ? null : DateTime.parse(reviewedAt),
    );
  }
}
