import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/features/jobs/domain/entities/job_image_entity.dart';

part 'job_image_dto.freezed.dart';
part 'job_image_dto.g.dart';

@freezed
class JobImageDto with _$JobImageDto {
  const factory JobImageDto({
    required int id,
    required String image,
    @JsonKey(name: 'uploaded_at') required DateTime uploadedAt,
  }) = _JobImageDto;

  const JobImageDto._();

  factory JobImageDto.fromJson(Map<String, dynamic> json) =>
      _$JobImageDtoFromJson(json);

  JobImageEntity toEntity() {
    final fullUrl = image.startsWith('http')
        ? image
        : '${Env.apiBaseUrl}${image.startsWith('/') ? '' : '/'}$image';
    return JobImageEntity(
      id: id,
      imageUrl: fullUrl,
      uploadedAt: uploadedAt,
    );
  }
}
