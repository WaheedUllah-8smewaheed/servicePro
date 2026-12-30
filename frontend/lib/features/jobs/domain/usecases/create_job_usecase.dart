import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

class CreateJobUseCase {
  const CreateJobUseCase(this._repository);

  final JobsRepository _repository;

  Future<Result<JobEntity>> call(
    CreateJobParams params, {
    void Function(int sent, int total)? onSendProgress,
  }) async {
    if (params.title.trim().isEmpty) {
      return const Error(ValidationFailure('Job title is required.'));
    }
    if (params.description.trim().isEmpty) {
      return const Error(ValidationFailure('Job description is required.'));
    }
    if (params.addressText.trim().isEmpty) {
      return const Error(ValidationFailure('Address is required.'));
    }
    if (params.budgetMin != null &&
        params.budgetMax != null &&
        params.budgetMin! > params.budgetMax!) {
      return const Error(
        ValidationFailure('Minimum budget cannot exceed maximum budget.'),
      );
    }
    if (params.images.length > 5) {
      return const Error(
        ValidationFailure('A maximum of 5 images can be attached to a job.'),
      );
    }
    return _repository.createJob(params, onSendProgress: onSendProgress);
  }
}
