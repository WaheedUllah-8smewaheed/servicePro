import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/worker_profile/data/datasources/worker_profile_remote_datasource.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/domain/repositories/worker_profile_repository.dart';

class WorkerProfileRepositoryImpl implements WorkerProfileRepository {
  const WorkerProfileRepositoryImpl(this._remoteDataSource);

  final WorkerProfileRemoteDataSource _remoteDataSource;

  @override
  Future<Result<WorkerProfileEntity>> getMyProfile() async {
    try {
      final dto = await _remoteDataSource.getMyProfile();
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<WorkerProfileEntity>> updateMyProfile(
    UpdateWorkerProfileParams params,
  ) async {
    try {
      final dto = await _remoteDataSource.updateMyProfile(params);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<WorkerPublicProfileEntity>> getPublicProfile(
    int workerId,
  ) async {
    try {
      final dto = await _remoteDataSource.getPublicProfile(workerId);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
