import 'package:equatable/equatable.dart';

class AcceptedWorkerEntity extends Equatable {
  const AcceptedWorkerEntity({
    required this.workerId,
    required this.name,
    this.phone,
    required this.tier,
    required this.ratingAvg,
    required this.ratingCount,
    required this.agreedPrice,
    required this.etaText,
  });

  final int workerId;
  final String name;
  final String? phone;
  final String tier;
  final double ratingAvg;
  final int ratingCount;
  final double agreedPrice;
  final String etaText;

  @override
  List<Object?> get props => [
        workerId,
        name,
        phone,
        tier,
        ratingAvg,
        ratingCount,
        agreedPrice,
        etaText,
      ];
}
