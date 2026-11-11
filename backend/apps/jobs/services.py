from django.utils import timezone
from rest_framework.exceptions import ValidationError
from apps.jobs.models import Job, JobStatus

# Valid status transitions map: current_status -> set of allowed next statuses
ALLOWED_TRANSITIONS = {
    JobStatus.POSTED: {
        JobStatus.OFFERS_RECEIVED,
        JobStatus.ACCEPTED,
        JobStatus.CANCELLED,
    },
    JobStatus.OFFERS_RECEIVED: {
        JobStatus.ACCEPTED,
        JobStatus.CANCELLED,
    },
    JobStatus.ACCEPTED: {
        JobStatus.IN_PROGRESS,
        JobStatus.CANCELLED,
        JobStatus.DISPUTED,
    },
    JobStatus.IN_PROGRESS: {
        JobStatus.COMPLETED,
        JobStatus.DISPUTED,
    },
    JobStatus.COMPLETED: set(),  # Terminal state
    JobStatus.CANCELLED: set(),  # Terminal state
    JobStatus.DISPUTED: {
        JobStatus.COMPLETED,
        JobStatus.CANCELLED,
    },
}

def transition_job_status(job: Job, target_status: str, save: bool = True) -> Job:
    """
    Centralized state machine validator for Job lifecycle transitions.
    Raises rest_framework.exceptions.ValidationError with human-readable guidance on invalid transition.
    """
    current_status = job.status

    if current_status == target_status:
        return job

    allowed_targets = ALLOWED_TRANSITIONS.get(current_status, set())

    if target_status not in allowed_targets:
        if current_status in [JobStatus.IN_PROGRESS, JobStatus.COMPLETED] and target_status == JobStatus.CANCELLED:
            raise ValidationError(
                f"Cannot cancel job #{job.id} because it is already '{current_status}'. Jobs can only be cancelled before starting work."
            )
        raise ValidationError(
            f"Invalid status transition from '{current_status}' to '{target_status}' for job #{job.id}."
        )

    job.status = target_status
    if target_status == JobStatus.COMPLETED:
        job.completed_at = timezone.now()

    if save:
        update_fields = ['status', 'updated_at']
        if target_status == JobStatus.COMPLETED:
            update_fields.append('completed_at')
        job.save(update_fields=update_fields)

    return job
