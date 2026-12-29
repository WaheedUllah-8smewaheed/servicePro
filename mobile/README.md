# Kasib Mobile & Web Client (Flutter)

Cross-platform **Android** and **Flutter Web** client for **Kasib**, a home-services marketplace for Pakistan (inDrive-style bidding). Consumes the Django REST backend under `/api/v1/`.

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
mobile/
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

The API base URL is resolved automatically per platform in [`lib/core/config/env.dart`](lib/core/config/env.dart):

| Target | Default Base URL |
| :--- | :--- |
| **Android Emulator** | `http://10.0.2.2:8090` |
| **Flutter Web (Chrome)** | `http://localhost:8090` |
| **Custom / Physical Device** | Override via `--dart-define` |

To override explicitly (for example, pointing a physical Android phone to your LAN IP):
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8090
```

---

## Running the App

1. **Start the API** (from repository root — bind to `0.0.0.0:8090` so the Android emulator and physical devices on your LAN can reach it):
   ```powershell
   $env:ASPNETCORE_ENVIRONMENT = "Development"
   dotnet run --project .\servicehub\ServiceHubApi\ServiceHubApi.csproj --no-launch-profile -- --urls http://0.0.0.0:8090
   ```

2. **Run on Flutter Web (Chrome)**:
   ```bash
   cd mobile
   flutter run -d chrome
   ```

3. **Run on Android Emulator**:
   ```bash
   cd mobile
   flutter run -d emulator-5554
   ```
   *(The app automatically uses `http://10.0.2.2:8000` on Android, and `AndroidManifest.xml` already enables `INTERNET` and `usesCleartextTraffic="true"` for local HTTP. If your Windows firewall blocks `10.0.2.2`, run `adb reverse tcp:8000 tcp:8000` and launch with `--dart-define=API_BASE_URL=http://localhost:8000`.)*

### Seeded Test Accounts (Dev OTP: `123456`)
- **Customer**: `03001111111` (*Ali Ahmed*), `03002222222` (*Fatima Khan*)
- **Verified Workers** (500 bid credits each):
  - `03003333333` (*Tariq Mehmood* — Plumber)
  - `03004444444` (*Kamran Electrician* — Electrician)
  - `03005555555` (*Zahid AC Expert* — AC Technician)

---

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
