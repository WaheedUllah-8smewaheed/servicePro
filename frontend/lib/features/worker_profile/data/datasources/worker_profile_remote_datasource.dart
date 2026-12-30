import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/worker_profile/data/models/worker_profile_dto.dart';
import 'package:mobile/features/worker_profile/data/models/worker_public_profile_dto.dart';
import 'package:mobile/features/worker_profile/domain/repositories/worker_profile_repository.dart';

abstract interface class WorkerProfileRemoteDataSource {
  Future<WorkerProfileDto> getMyProfile();
  Future<WorkerProfileDto> updateMyProfile(UpdateWorkerProfileParams params);
  Future<WorkerPublicProfileDto> getPublicProfile(int workerId);
}

class WorkerProfileRemoteDataSourceImpl
    implements WorkerProfileRemoteDataSource {
  const WorkerProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<WorkerProfileDto> getMyProfile() async {
    final response =
        await _dio.get<Map<String, dynamic>>(ApiEndpoints.workerProfileMe);
    final profileJson = response.data!['profile'] as Map<String, dynamic>;
    return WorkerProfileDto.fromJson(profileJson);
  }

  @override
  Future<WorkerProfileDto> updateMyProfile(
    UpdateWorkerProfileParams params,
  ) async {
    final hasFiles = params.profilePhoto != null ||
        params.cnicFront != null ||
        params.cnicBack != null ||
        params.businessPhoto != null;

    dynamic payload;

    if (!hasFiles) {
      payload = <String, dynamic>{
        if (params.bio != null) 'bio': params.bio,
        if (params.experienceYears != null)
          'experience_years': params.experienceYears,
        if (params.cnicNumber != null) 'cnic_number': params.cnicNumber,
        if (params.isAvailable != null) 'is_available': params.isAvailable,
        if (params.categoryIds != null) 'category_ids': params.categoryIds,
        if (params.areaIds != null) 'area_ids': params.areaIds,
      };
    } else {
      final formData = FormData.fromMap({
        if (params.bio != null) 'bio': params.bio,
        if (params.experienceYears != null)
          'experience_years': params.experienceYears.toString(),
        if (params.cnicNumber != null) 'cnic_number': params.cnicNumber,
        if (params.isAvailable != null)
          'is_available': params.isAvailable.toString(),
      });

      if (params.categoryIds != null) {
        for (final id in params.categoryIds!) {
          formData.fields.add(MapEntry('category_ids', id.toString()));
        }
      }
      if (params.areaIds != null) {
        for (final id in params.areaIds!) {
          formData.fields.add(MapEntry('area_ids', id.toString()));
        }
      }
      if (params.profilePhoto != null) {
        formData.files.add(
          MapEntry(
            'profile_photo',
            MultipartFile.fromBytes(
              params.profilePhoto!.bytes,
              filename: params.profilePhoto!.filename,
            ),
          ),
        );
      }
      if (params.cnicFront != null) {
        formData.files.add(
          MapEntry(
            'cnic_front',
            MultipartFile.fromBytes(
              params.cnicFront!.bytes,
              filename: params.cnicFront!.filename,
            ),
          ),
        );
      }
      if (params.cnicBack != null) {
        formData.files.add(
          MapEntry(
            'cnic_back',
            MultipartFile.fromBytes(
              params.cnicBack!.bytes,
              filename: params.cnicBack!.filename,
            ),
          ),
        );
      }
      if (params.businessPhoto != null) {
        formData.files.add(
          MapEntry(
            'business_photo',
            MultipartFile.fromBytes(
              params.businessPhoto!.bytes,
              filename: params.businessPhoto!.filename,
            ),
          ),
        );
      }
      payload = formData;
    }

    final response = await _dio.patch<Map<String, dynamic>>(
      ApiEndpoints.workerProfileMe,
      data: payload,
    );
    final profileJson = response.data!['profile'] as Map<String, dynamic>;
    return WorkerProfileDto.fromJson(profileJson);
  }

  @override
  Future<WorkerPublicProfileDto> getPublicProfile(int workerId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.workerPublic(workerId),
    );
    final workerJson = response.data!['worker'] as Map<String, dynamic>;
    return WorkerPublicProfileDto.fromJson(workerJson);
  }
}
