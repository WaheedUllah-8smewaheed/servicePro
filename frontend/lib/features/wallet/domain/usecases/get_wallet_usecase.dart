import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';
import 'package:mobile/features/wallet/domain/repositories/wallet_repository.dart';

class GetWalletUseCase {
  const GetWalletUseCase(this._repository);

  final WalletRepository _repository;

  Future<Result<WalletEntity>> call() {
    return _repository.getWallet();
  }
}
