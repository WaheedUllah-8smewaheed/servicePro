from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status

def custom_exception_handler(exc, context):
    """
    Returns consistent JSON error responses across the entire Service Pro API.
    Format:
    {
        "success": False,
        "error": {
            "type": "<ErrorClass>",
            "message": "Human readable summary",
            "details": {... or [...]}
        }
    }
    """
    response = exception_handler(exc, context)

    if response is not None:
        message = "An error occurred."
        details = response.data

        if isinstance(response.data, dict):
            if 'detail' in response.data:
                message = str(response.data['detail'])
            else:
                # First field error or generic message
                first_key = next(iter(response.data), None)
                if first_key:
                    first_val = response.data[first_key]
                    if isinstance(first_val, list) and len(first_val) > 0:
                        message = f"{first_key}: {first_val[0]}"
                    else:
                        message = f"{first_key}: {first_val}"
        elif isinstance(response.data, list) and len(response.data) > 0:
            message = str(response.data[0])

        response.data = {
            "success": False,
            "error": {
                "type": exc.__class__.__name__,
                "message": message,
                "details": details,
            }
        }
    return response
