import 'package:equatable/equatable.dart';

class JobImageEntity extends Equatable {
  const JobImageEntity({
    required this.id,
    required this.imageUrl,
    required this.uploadedAt,
  });

  final int id;
  final String imageUrl;
  final DateTime uploadedAt;

  @override
  List<Object?> get props => [id, imageUrl, uploadedAt];
}
