import 'package:equatable/equatable.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    required this.isNewUser,
  });

  final UserEntity user;
  final bool isNewUser;

  bool get requiresProfileSetup => isNewUser || user.needsOnboarding;

  @override
  List<Object?> get props => [user, isNewUser];
}
