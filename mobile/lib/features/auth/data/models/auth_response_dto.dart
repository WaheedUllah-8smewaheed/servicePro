import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/auth/data/models/user_dto.dart';
import 'package:mobile/features/auth/domain/entities/auth_session.dart';

part 'auth_response_dto.freezed.dart';
part 'auth_response_dto.g.dart';

@freezed
class AuthResponseDto with _$AuthResponseDto {
  const factory AuthResponseDto({
    required String access,
    required String refresh,
    required UserDto user,
    @JsonKey(name: 'is_new_user') @Default(false) bool isNewUser,
  }) = _AuthResponseDto;

  const AuthResponseDto._();

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseDtoFromJson(json);

  AuthSession toEntity() {
    return AuthSession(
      user: user.toEntity(),
      isNewUser: isNewUser,
    );
  }
}
