from django.core.exceptions import ValidationError
from PIL import Image

MAX_IMAGE_SIZE_MB = 5
MAX_IMAGE_SIZE_BYTES = MAX_IMAGE_SIZE_MB * 1024 * 1024
ALLOWED_IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/webp']

def validate_image_file(file):
    """
    Validates uploaded image size (< 5MB) and mime type/format.
    """
    if file.size > MAX_IMAGE_SIZE_BYTES:
        raise ValidationError(f"Image file size cannot exceed {MAX_IMAGE_SIZE_MB}MB.")
    
    # Check content type if available
    content_type = getattr(file, 'content_type', None)
    if content_type and content_type not in ALLOWED_IMAGE_TYPES:
        raise ValidationError(f"Unsupported image type '{content_type}'. Allowed types: JPG, PNG, WEBP.")

    # Validate PIL readability
    try:
        # Seek back if read
        current_pos = file.tell()
        img = Image.open(file)
        img.verify()
        file.seek(current_pos)
    except Exception:
        raise ValidationError("Uploaded file is not a valid image.")
