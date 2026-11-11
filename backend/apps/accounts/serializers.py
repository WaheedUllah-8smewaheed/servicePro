import re
from rest_framework import serializers
from apps.accounts.models import User, RoleChoices

def normalize_phone(phone: str) -> str:
    """Normalizes phone numbers to standard format."""
    phone = phone.strip().replace(" ", "").replace("-", "")
    return phone

class RequestOTPSerializer(serializers.Serializer):
    phone = serializers.CharField(max_length=20)

    def validate_phone(self, value):
        cleaned = normalize_phone(value)
        if not re.match(r'^((\+92)|(0092)|(92)|0)?3\d{9}$', cleaned):
            raise serializers.ValidationError("Enter a valid Pakistani mobile number (e.g., 03001234567 or +923001234567).")
        return cleaned

class VerifyOTPSerializer(serializers.Serializer):
    phone = serializers.CharField(max_length=20)
    code = serializers.CharField(max_length=10)
    name = serializers.CharField(max_length=150, required=False, allow_blank=True)
    role = serializers.ChoiceField(
        choices=[RoleChoices.CUSTOMER, RoleChoices.WORKER],
        required=False,
        default=RoleChoices.CUSTOMER
    )

    def validate_phone(self, value):
        return normalize_phone(value)

    def validate_code(self, value):
        return value.strip()

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['id', 'phone', 'name', 'role', 'is_active', 'created_at']
        read_only_fields = ['id', 'phone', 'role', 'is_active', 'created_at']

class UserUpdateSerializer(serializers.ModelSerializer):
    role = serializers.ChoiceField(
        choices=[RoleChoices.CUSTOMER, RoleChoices.WORKER],
        required=False,
    )

    class Meta:
        model = User
        fields = ['name', 'role']

    def validate_role(self, value):
        user = self.instance
        if user and value != user.role:
            has_jobs = user.posted_jobs.exists()
            has_offers = user.offers.exists()
            if has_jobs or has_offers or user.role == RoleChoices.ADMIN:
                raise serializers.ValidationError("Role cannot be changed after account activity has started.")
        return value
