import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';
import 'package:mobile/features/wallet/domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  const WalletRepositoryImpl(this._remoteDataSource);

  final WalletRemoteDataSource _remoteDataSource;

  @override
  Future<Result<WalletEntity>> getWallet() async {
    try {
      final dto = await _remoteDataSource.getWallet();
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
