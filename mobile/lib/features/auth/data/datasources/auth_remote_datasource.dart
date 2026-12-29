import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/auth/data/models/auth_response_dto.dart';
import 'package:mobile/features/auth/data/models/user_dto.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponseDto> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String role,
  });

  Future<AuthResponseDto> loginWithEmail({
    required String email,
    required String password,
  });

  Future<String?> requestOtp(String phone);

  Future<AuthResponseDto> verifyOtp({
    required String phone,
    required String code,
  });

  Future<UserDto> getCurrentUser();

  Future<UserDto> updateProfile({
    required String name,
    required String role,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponseDto> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.emailSignUp,
      data: {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      },
    );
    return AuthResponseDto.fromJson(response.data!);
  }

  @override
  Future<AuthResponseDto> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.emailLogin,
      data: {
        'email': email,
        'password': password,
      },
    );
    return AuthResponseDto.fromJson(response.data!);
  }

  @override
  Future<String?> requestOtp(String phone) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.requestOtp,
      data: {'phone': phone},
    );
    return response.data?['dev_otp'] as String?;
  }

  @override
  Future<AuthResponseDto> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.verifyOtp,
      data: {
        'phone': phone,
        'code': code,
      },
    );
    return AuthResponseDto.fromJson(response.data!);
  }

  @override
  Future<UserDto> getCurrentUser() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
    final userJson = response.data!['user'] as Map<String, dynamic>;
    return UserDto.fromJson(userJson);
  }

  @override
  Future<UserDto> updateProfile({
    required String name,
    required String role,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiEndpoints.me,
      data: {
        'name': name,
        'role': role,
      },
    );
    final userJson = response.data!['user'] as Map<String, dynamic>;
    return UserDto.fromJson(userJson);
  }
}
