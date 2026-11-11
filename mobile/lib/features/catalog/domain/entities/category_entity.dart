import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.nameUr,
    required this.slug,
    this.icon,
    required this.isActive,
  });

  final int id;
  final String name;
  final String nameUr;
  final String slug;
  final String? icon;
  final bool isActive;

  String localizedName(String languageCode) {
    if (languageCode == 'ur' && nameUr.trim().isNotEmpty) {
      return nameUr;
    }
    return name;
  }

  @override
  List<Object?> get props => [id, name, nameUr, slug, icon, isActive];
}
