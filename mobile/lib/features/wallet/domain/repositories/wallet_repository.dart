import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';

abstract interface class WalletRepository {
  Future<Result<WalletEntity>> getWallet();
}
