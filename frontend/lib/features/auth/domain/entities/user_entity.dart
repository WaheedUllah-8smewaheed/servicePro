import 'package:equatable/equatable.dart';

enum UserRole {
  customer,
  worker,
  admin;

  static UserRole fromString(String value) {
    return switch (value.toLowerCase()) {
      'worker' => UserRole.worker,
      'admin' => UserRole.admin,
      _ => UserRole.customer,
    };
  }

  String get apiValue => name;
}

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  final int id;
  final String phone;
  final String name;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;

  bool get needsOnboarding => name.trim().isEmpty;

  @override
  List<Object?> get props => [id, phone, name, role, isActive, createdAt];
}
