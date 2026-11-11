import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/wallet/data/models/wallet_dto.dart';

abstract interface class WalletRemoteDataSource {
  Future<WalletDto> getWallet();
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
}
