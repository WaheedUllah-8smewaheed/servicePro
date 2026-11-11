import 'package:equatable/equatable.dart';

class AreaEntity extends Equatable {
  const AreaEntity({
    required this.id,
    required this.city,
    required this.name,
    required this.isActive,
  });

  final int id;
  final String city;
  final String name;
  final bool isActive;

  String get displayLabel => '$name, $city';

  @override
  List<Object?> get props => [id, city, name, isActive];
}
