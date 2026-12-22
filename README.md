<div align="center">

# Mammo Care

**An AI-powered Flutter & Supabase application for breast imaging analysis, bilingual patient reporting, and secure medical file management.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.5.0-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?logo=supabase&logoColor=white)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web-informational)
![Languages](https://img.shields.io/badge/Languages-English%20%7C%20%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A%D8%A9%20(RTL)-purple)

</div>

> [!WARNING]
> **Medical Disclaimer:** Mammo Care is an academic project. Its AI-generated screening results are intended for informational and research purposes only and are **not** a substitute for professional medical evaluation, diagnosis, or treatment.

---

## Table of Contents

- [About the Project](#about-the-project)
- [Implemented Features](#implemented-features)
- [Architecture & Tech Stack](#architecture--tech-stack)
- [Backend & Security Model](#backend--security-model)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Environment Configuration](#environment-configuration)
  - [Running on Mobile & Web](#running-on-mobile--web)
- [Testing & Verification](#testing--verification)
- [Roadmap](#roadmap)

---

## About the Project

**Mammo Care** supports accessible breast health screening across **Mobile (Android / iOS)** and **Web**. Patients can sign in securely, upload dual mammogram views (**CC** and **MLO**) alongside optional medical attachments in any format (images, PDF reports, DICOM), run AI screening (`POST /predict` or built-in demo mode), and review structured BI-RADS assessments stored privately in their account.

## Implemented Features

| Area | Capabilities |
| :--- | :--- |
| **Splash & Onboarding** | Animated splash screen (`SharedPreferences`-backed routing) and a 3-slide onboarding flow with skip, persistent completion state, live EN/AR toggle, and Light/Dark theme switch. |
| **Authentication & Route Protection** | Supabase Auth (`Sign Up`, `Sign In` with last-email recall, `Forgot Password`, `Reset Password`, `Sign Out`) plus `GoRouter` auth guards redirecting unauthenticated requests away from `/home`, `/scan`, `/reports`, `/reports/:id`, and `/profile`. |
| **Responsive Navigation Shell** | Adaptive layout switching cleanly between a unified **Web/Tablet Top Navigation Bar** (`>= 600px`) with language/theme/avatar controls and a **Mobile Bottom Navigation Bar** (`< 600px`). |
| **Multi-View AI Scan Upload** | Dedicated required **CC View** and **MLO View** pickers plus optional **Additional Medical Files** (up to **50 MB** each, any format) with live upload stage indicators and bilingual error handling. |
| **Live AI & Demo AI Modes** | Connects via `multipart/form-data` (`cc_image`, `mlo_image`) to FastAPI `POST /predict` with adaptive BI-RADS (`0–6`), confidence, status (`completed`, `rejected`, `failed`), and reason parsing — automatically falling back to `MockAiAnalysisService` when `USE_MOCK_AI=true` or `AI_API_URL` is unset. |
| **Structured Assessment Results** | Displays BI-RADS badge, risk tone indicator, confidence progress bar, bilingual clinical summary, findings, recommended next steps, private signed-URL file previews (`Image.network` dialog / external launcher), and localized disclaimer. |
| **Reports History & KPIs** | Interactive summary strip (`Total`, `This year`, `Need action`), status filter chips, responsive desktop 2-column grid / mobile list, pull-to-refresh, and confirmed cascade deletion across database and private storage. |
| **Patient Profile** | Reads and updates `public.profiles` (first name, last name, phone number, date of birth) synced with auth metadata, plus persistent **Arabic (RTL) / English (LTR)** and **Light / Dark** preferences. |

## Architecture & Tech Stack

- **Pattern:** Feature-first **MVVM + BLoC (`Cubit`)** with dedicated `repository` and `service` layers.
- **State Management:** `flutter_bloc` (`^9.1.1`), `equatable` (`^2.0.5`)
- **Navigation & Guards:** `go_router` (`^14.6.2`) via `StatefulShellRoute.indexedStack` and central auth redirect (`AppRouter.handleRedirect`)
- **Backend Client:** `supabase_flutter` (`^2.8.4`), `http` (`^1.6.0`), `http_parser` (`^4.1.2`)
- **Localization & Theme:** `flutter_localizations` + generated `AppLocalizations` (`lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`), full RTL layout support, Light & Dark `ThemeExtension` tokens (`AppColors`, `AppTextStyles`)
- **Responsive UI & Utilities:** `flutter_screenutil` (`^5.9.3`), `file_picker` (`^13.6.3`), `shared_preferences` (`^2.3.3`), `mime` (`^2.0.0`), `uuid` (`^4.5.1`), `url_launcher` (`^6.3.3`)

## Backend & Security Model

### Database Schema (Supabase PostgreSQL)
- **`public.profiles`** — `1:1` with `auth.users(id)` (`ON DELETE CASCADE`), synced on sign-up via trigger and editable in Profile.
- **`public.analyses`** — `1:Many` from `public.profiles(id)`, storing `status` (`pending`, `completed`, `rejected`, `failed`), flexible `JSONB` `result`, `ai_model_version`, `error_message`, and timestamps.
- **`public.analysis_files`** — `1:Many` from `public.analyses(id)` (`ON DELETE CASCADE`), storing metadata (`storage_path`, `file_name`, `mime_type`, `file_extension`, `file_size`) for any attached file format.

### Security & Privacy Controls
- **No Secrets in Version Control:** `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and `AI_API_URL` are read purely via compile-time `String.fromEnvironment(...)` with empty defaults — never hardcoded in tracked source files or Git commits. `.env`, `.env.*`, and `supabase/` are excluded in `.gitignore`, while `.env.json.example` documents safe placeholders.
- **Publishable Key Only:** Only the Supabase *publishable* key belongs in client builds; `service_role` / secret keys are never used in Flutter.
- **Strict Row Level Security (RLS):** Enabled on `public.profiles`, `public.analyses`, and `public.analysis_files` (`TO authenticated`, scoped strictly by `(SELECT auth.uid())`). `anon` and `PUBLIC` have no direct table access.
- **Private Medical File Storage:** Files upload binaries into private bucket `medical-files` (`public = false`, 50 MiB limit, any MIME type) under `{user_id}/{analysis_id}/...`, isolated by per-user `storage.objects` policies and accessed temporarily via short-lived signed URLs.
- **Router Auth Guard:** Protected routes (`/home`, `/scan`, `/reports`, `/reports/:id`, `/profile`) redirect unauthenticated visitors directly to `/login`.

> [!NOTE]
> **Flutter Web + FastAPI CORS:** Browsers enforce CORS preflight (`OPTIONS`) on cross-origin requests. When running the live AI endpoint on Flutter Web (`chrome`), make sure the FastAPI server configures `CORSMiddleware` (`allow_origins`, `allow_methods`, `allow_headers`). Native Android/Windows targets or `USE_MOCK_AI=true` on Web work without browser CORS headers.

## Project Structure

```text
lib/
├── core/
│   ├── config/          # Compile-time Supabase environment config
│   ├── constants/       # App, bucket, limit, AI endpoint, and prefs keys
│   ├── localization/    # LocaleCubit (persistent EN / AR)
│   ├── router/          # GoRouter tree & auth redirect guard
│   ├── theme/           # Light/Dark color tokens, Cairo/Manrope/DMSans styles, ThemeCubit
│   ├── utils/           # Context extensions & bilingual AppErrorFormatter
│   └── widgets/         # Responsive MainShellScaffold (Web top navbar / Mobile bottom bar), AppScaffold
├── features/
│   ├── analyses/        # Models, HttpAiAnalysisService, MockAiAnalysisService, AnalysisRepository, Cubits, Reports & Result screens
│   ├── auth/            # AuthRepository, AuthCubit, Login, SignUp, Forgot & Reset Password screens
│   ├── home/            # HomeScreen, UploadDocumentScreen (CC/MLO/extra files), quick actions, drop zone
│   ├── onboarding/      # OnboardingCubit & 3-slide RTL/LTR onboarding flow
│   ├── profile/         # ProfileModel, ProfileRepository, ProfileCubit & ProfileScreen
│   └── splash/          # SplashCubit & animated SplashScreen
├── l10n/                # app_en.arb, app_ar.arb, and generated AppLocalizations
└── main.dart            # App bootstrap & Bloc providers
test/
├── analyses_and_profile_test.dart
├── auth_cubit_test.dart
├── auth_responsive_test.dart
├── security_localization_web_test.dart
└── splash_flow_test.dart
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.5.0`)
- A [Supabase](https://supabase.com) project configured with `profiles`, `analyses`, `analysis_files`, and the private `medical-files` Storage bucket
- Optional: FastAPI AI inference server exposing `POST /predict` (`cc_image` & `mlo_image` multipart fields), or run with demo mode (`USE_MOCK_AI=true`)

### Installation

```bash
git clone https://github.com/KhaledOsama0/Mammo-Care.git
cd Mammo-Care
flutter pub get
flutter gen-l10n
```

### Environment Configuration

Copy the safe template [.env.json.example](.env.json.example) to `.env.json` (which is ignored by Git) and fill in your values:

```json
{
  "SUPABASE_URL": "https://<your-project>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "<your-publishable-key>",
  "AI_API_URL": "https://<your-ai-api-host>",
  "AI_PREDICT_ENDPOINT": "/predict",
  "USE_MOCK_AI": false
}
```

| Variable | Required | Description |
| :--- | :---: | :--- |
| `SUPABASE_URL` | Yes | Your Supabase project URL |
| `SUPABASE_PUBLISHABLE_KEY` | Yes | Your Supabase publishable key |
| `AI_API_URL` | No | Base URL of the FastAPI AI server (omit or set `USE_MOCK_AI=true` for demo mode) |
| `AI_PREDICT_ENDPOINT` | No | Prediction route path (defaults to `/predict`) |
| `USE_MOCK_AI` | No | Forces local `MockAiAnalysisService` when `true` |

### Running on Mobile & Web

```bash
# Run on connected Android / iOS / Windows device
flutter run --dart-define-from-file=.env.json

# Run on Chrome (live AI requires CORS enabled on FastAPI)
flutter run -d chrome --dart-define-from-file=.env.json

# Run on Chrome using built-in Demo AI mode
flutter run -d chrome --dart-define-from-file=.env.json --dart-define=USE_MOCK_AI=true

# Build release bundle for Web
flutter build web --dart-define-from-file=.env.json
```

## Testing & Verification

```bash
# Static analysis
flutter analyze

# Full automated unit & responsive EN/AR/Web/Mobile/security test suite
flutter test
```

## Roadmap

- [x] Initialize Flutter project for Android, iOS, and Web
- [x] Integrate Supabase Auth, PostgreSQL RLS tables, and private `medical-files` Storage
- [x] Externalize all Supabase and AI API configuration via `--dart-define-from-file=.env.json`
- [x] Build Splash & Onboarding with `SharedPreferences` session routing
- [x] Implement Sign Up, Sign In, Forgot Password, Reset Password, and `GoRouter` route protection
- [x] Implement multi-file Scan Upload (`CC + MLO` + extra attachments) with live `POST /predict` & Demo AI fallback
- [x] Build structured BI-RADS Result view with private signed URL previews
- [x] Implement Reports History with KPI metrics, filters, and cascade deletion
- [x] Implement Patient Profile editing & persistent English/Arabic (RTL) and Light/Dark settings
- [x] Replace Web sidebar/bottom navigation with responsive Top Navigation Bar
- [ ] Enable `CORSMiddleware` and permanent hosting on the external FastAPI AI service
- [ ] Enable Leaked Password Protection (HaveIBeenPwned) in Supabase Auth settings
- [ ] Replace the default `com.example.mammo_care` Android application ID before production release

---

<div align="center">

**Mammo Care** — Accessible, bilingual breast imaging screening powered by Flutter, Supabase, and AI.

</div>
