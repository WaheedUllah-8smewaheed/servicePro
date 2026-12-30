import 'package:equatable/equatable.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';

class PaginatedJobs extends Equatable {
  const PaginatedJobs({
    required this.count,
    required this.hasNext,
    required this.results,
  });

  final int count;
  final bool hasNext;
  final List<JobEntity> results;

  @override
  List<Object?> get props => [count, hasNext, results];
}
