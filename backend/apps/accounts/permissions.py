from rest_framework import permissions
from apps.accounts.models import RoleChoices

class IsCustomer(permissions.BasePermission):
    """Allows access only to authenticated customer users."""
    message = "Only customer accounts are allowed to perform this action."

    def has_permission(self, request, view):
        return bool(
            request.user and
            request.user.is_authenticated and
            request.user.role == RoleChoices.CUSTOMER
        )

class IsWorker(permissions.BasePermission):
    """Allows access only to authenticated worker users."""
    message = "Only worker accounts are allowed to perform this action."

    def has_permission(self, request, view):
        return bool(
            request.user and
            request.user.is_authenticated and
            request.user.role == RoleChoices.WORKER
        )

class IsVerifiedWorker(permissions.BasePermission):
    """Allows access only to authenticated workers with a verified profile."""
    message = "Your worker account must be verified by an administrator to access this feature."

    def has_permission(self, request, view):
        if not (request.user and request.user.is_authenticated and request.user.role == RoleChoices.WORKER):
            return False
        profile = getattr(request.user, 'worker_profile', None)
        return bool(profile and profile.verification_status == 'verified')

class IsJobOwner(permissions.BasePermission):
    """Allows access only to the customer who created the job."""
    message = "Only the creator of this job can perform this action."

    def has_object_permission(self, request, view, obj):
        # obj can be a Job instance
        job = getattr(obj, 'job', obj)
        customer = getattr(job, 'customer', None)
        return bool(customer and customer == request.user)

class IsOfferOwner(permissions.BasePermission):
    """Allows access only to the worker who submitted the offer."""
    message = "Only the worker who placed this offer can perform this action."

    def has_object_permission(self, request, view, obj):
        worker = getattr(obj, 'worker', None)
        return bool(worker and worker == request.user)
