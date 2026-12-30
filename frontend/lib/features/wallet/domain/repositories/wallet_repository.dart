import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';

abstract interface class WalletRepository {
  Future<Result<WalletEntity>> getWallet();
  Future<Result<List<WalletTopUpAccountEntity>>> getTopUpAccounts();
  Future<Result<List<WalletTopUpRequestEntity>>> getTopUpRequests();
  Future<Result<WalletTopUpRequestEntity>> submitTopUp({
    required WalletTopUpAccountEntity account,
    required double amount,
    required String transactionId,
    required XFile proofImage,
  });
}
