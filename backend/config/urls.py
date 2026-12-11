from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static
from drf_spectacular.views import (
    SpectacularAPIView,
    SpectacularSwaggerView,
    SpectacularRedocView,
)
from apps.accounts.views import CurrentUserView

admin.site.site_header = 'Service Pro Administration'
admin.site.site_title = 'Service Pro Admin'
admin.site.index_title = 'Service Pro administration'

api_v1_patterns = [
    # Auth endpoints
    path('', include('apps.accounts.urls')),
    path('me/', CurrentUserView.as_view(), name='current-user'),

    # Catalog & Workers
    path('', include('apps.workers.urls')),

    # Jobs
    path('', include('apps.jobs.urls')),

    # Offers
    path('', include('apps.offers.urls')),

    # Reviews
    path('', include('apps.reviews.urls')),

    # Wallet
    path('', include('apps.wallet.urls')),

    # Payments
    path('', include('apps.payments.urls')),
]

urlpatterns = [
    path('admin/', admin.site.urls),

    # API v1
    path('api/v1/', include(api_v1_patterns)),

    # OpenAPI 3 Schema & Swagger UI
    path('api/schema/', SpectacularAPIView.as_view(), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
    path('api/redoc/', SpectacularRedocView.as_view(url_name='schema'), name='redoc'),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
