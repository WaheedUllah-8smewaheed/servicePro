import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/jobs/domain/entities/accepted_worker_entity.dart';

part 'accepted_worker_dto.freezed.dart';
part 'accepted_worker_dto.g.dart';

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

@freezed
class AcceptedWorkerDto with _$AcceptedWorkerDto {
  const factory AcceptedWorkerDto({
    @JsonKey(name: 'worker_id') required int workerId,
    @Default('') String name,
    String? phone,
    @Default('new') String tier,
    @JsonKey(name: 'rating_avg', fromJson: _toDouble)
    @Default(0.0)
    double ratingAvg,
    @JsonKey(name: 'rating_count') @Default(0) int ratingCount,
    @JsonKey(name: 'agreed_price', fromJson: _toDouble)
    @Default(0.0)
    double agreedPrice,
    @JsonKey(name: 'eta_text') @Default('') String etaText,
  }) = _AcceptedWorkerDto;

  const AcceptedWorkerDto._();

  factory AcceptedWorkerDto.fromJson(Map<String, dynamic> json) =>
      _$AcceptedWorkerDtoFromJson(json);

  AcceptedWorkerEntity toEntity() {
    return AcceptedWorkerEntity(
      workerId: workerId,
      name: name,
      phone: phone,
      tier: tier,
      ratingAvg: ratingAvg,
      ratingCount: ratingCount,
      agreedPrice: agreedPrice,
      etaText: etaText,
    );
  }
}
