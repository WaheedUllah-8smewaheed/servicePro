# Kasib Mobile & Web Client (Flutter)

Cross-platform **Android** and **Flutter Web** client for **Kasib**, a home-services marketplace for Pakistan (inDrive-style bidding). Consumes the REST API under `/api/v1/` on the .NET API.

Email registration and sign-in use `POST /api/v1/auth/signup/` and
`POST /api/v1/auth/login/`. When serving Flutter Web from a non-development
origin, configure that exact origin in the API's `Cors:AllowedOrigins` setting;
the .NET API allows all origins only in its Development configuration.

---

## Architecture

- **Clean Architecture (Feature-First)**:
  - `domain/` — Pure Dart entities, repository interfaces, and use cases returning sealed `Result<T>` (`Success` / `Error<Failure>`). Zero Flutter, Dio, or JSON imports.
  - `data/` — Freezed + `json_serializable` DTOs, Dio remote datasources, repository implementations mapping network/server errors to typed `Failure` subclasses.
  - `presentation/` — Riverpod `Notifier` / `AsyncNotifier` controllers (`riverpod_generator`), GoRouter navigation, and Material 3 design-system pages/widgets.
- **Centralized Design System**:
  - All colors are defined exclusively in [`lib/core/theme/app_colors.dart`](lib/core/theme/app_colors.dart) and exposed via `Theme.of(context).colorScheme` and `AppColorsExtension`.
  - Automated tests enforce both the centralized color rule (`color_rule_test.dart`) and pure Dart domain layer (`domain_purity_test.dart`).
- **Bilingual (English + Urdu RTL)**:
  - ARB localization in `lib/core/l10n/` with instant runtime switching and full RTL layout mirroring for Urdu.

---

## Folder Structure

```
frontend/
├── pubspec.yaml
├── analysis_options.yaml
├── l10n.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── config/        # env.dart, app_config.dart
│   │   ├── error/         # failures.dart, result.dart
│   │   ├── l10n/          # app_en.arb, app_ur.arb, generated localizations
│   │   ├── network/       # dio_client.dart, auth_interceptor.dart, api_endpoints.dart, error_mapper.dart
│   │   ├── router/        # app_router.dart, route_names.dart, guards.dart
│   │   ├── storage/       # secure_storage.dart (JWT), prefs.dart (locale, theme)
│   │   ├── theme/         # app_colors.dart, app_text_styles.dart, app_spacing.dart, app_theme.dart
│   │   ├── utils/         # validators.dart, formatters.dart, image_compressor.dart, extensions.dart
│   │   └── widgets/       # AppButton, AppTextField, AppCard, StatusChip, RatingStars, ImagePickerGrid, etc.
│   └── features/
│       ├── auth/
│       ├── catalog/
│       ├── home/
│       ├── jobs/
│       ├── offers/
│       ├── profile/
│       ├── reviews/
│       ├── wallet/
│       └── worker_profile/
└── test/
```

---

## Setup & Code Generation

### 1. Install Dependencies
```bash
cd mobile
flutter pub get
```

### 2. Generate Localizations (`en` + `ur`)
```bash
flutter gen-l10n
```

### 3. Run Code Generation (`freezed`, `json_serializable`, `riverpod_generator`)
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Environment Configuration (`API_BASE_URL`)

Flutter Web and Android use `https://kasib.tryasp.net` by default. The app adds `/api/v1` to request paths. For Edge debugging with the hosted API, allow `http://localhost:5173` in the hosted API's `Cors:AllowedOrigins` and use the hosted Edge profile in VS Code.

To use a different API, pass the origin without a trailing slash or API path.
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8000
```

---

## Running and building

For local testing, use the local Edge profile or pass `--dart-define=API_BASE_URL=http://10.0.2.2:8000` on the Android emulator.

```powershell
flutter pub get
flutter run -d chrome --web-hostname=localhost --web-port=5173
flutter build web --release
flutter build appbundle --release
```

Web files appear in `build/web`. Android bundles appear in `build/app/outputs/bundle/release`. The current Android release configuration uses debug signing. Configure an upload key before distributing an Android release.
## Quality Checks & Tests

```bash
cd mobile

# Format code
dart format lib test

# Static analysis (strict lints)
flutter analyze

# Run all unit, widget, color-rule, and domain-purity tests
flutter test

# Verify Web release build
flutter build web --no-tree-shake-icons
```

