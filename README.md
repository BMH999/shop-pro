# Task Tracker — Flutter CRUD App (BLoC + Beeceptor REST API)

A senior-level Flutter CRUD application built with **Clean Architecture**, **BLoC (`flutter_bloc`)**, **Dio**, **GetIt**, and **Beeceptor's Free Stateful CRUD API** (`https://beeceptor.com/crud-api/`).

---

## Key Highlights

- **Full REST CRUD Integration (`GET`, `GET /:id`, `POST`, `PUT /:id`, `PATCH /:id`, `DELETE /:id`)** against Beeceptor's stateful CRUD API.
- **BLoC State Management (`flutter_bloc` + `equatable`)** with Dart 3 `sealed class` events, immutable states, and a debug `BlocObserver`.
- **Optimistic UI Updates with Automatic Rollback**: Quick status transitions (`PATCH`) and deletions (`DELETE`) update immediately in the UI and roll back automatically with an error SnackBar if the API rejects the request.
- **Runtime & Build-Time Endpoint Configuration**:
  - Pass any Beeceptor CRUD API URL via `--dart-define=API_BASE_URL=...`
  - Or update the endpoint live inside the app using the **API Settings** button in the AppBar (persisted via `shared_preferences`).
- **Defensive Network & Error Handling**: Typed `ApiException` mapping timeouts, offline errors, 404s, 429 Beeceptor free-tier rate limits, and unconfigured Beeceptor subdomains (with a guided setup CTA).
- **Rich UX**: KPI summary cards (tap to filter by status), real-time search, priority filter chips, pull-to-refresh, swipe-to-delete with confirmation, detail screen, and Material 3 light/dark themes.
- **Automated Test Suite**: Unit tests (Model & RemoteDataSource), `bloc_test` state transition & rollback tests, and Widget tests.

---

## Architecture

```text
lib/
├── core/
│   ├── bloc/app_bloc_observer.dart       # Debug BLoC event/error observer
│   ├── config/api_config.dart            # Beeceptor endpoint config (--dart-define + SharedPreferences)
│   ├── di/service_locator.dart           # GetIt dependency injection container
│   ├── error/api_exception.dart          # Typed domain/network exceptions
│   ├── network/dio_client.dart           # Dio setup, interceptors, and error mapper
│   └── theme/app_theme.dart              # Material 3 light & dark themes
├── features/tasks/
│   ├── domain/
│   │   ├── entities/task_entity.dart     # Pure immutable TaskEntity + TaskStatus/TaskPriority enums
│   │   └── repositories/task_repository.dart
│   ├── data/
│   │   ├── datasources/task_remote_datasource.dart
│   │   ├── models/task_model.dart        # Defensive JSON serialization for schema-flexible Beeceptor APIs
│   │   └── repositories/task_repository_impl.dart
│   └── presentation/
│       ├── bloc/                         # TaskBloc, sealed TaskEvent, immutable TaskState
│       ├── pages/                        # TaskListPage, TaskDetailPage
│       └── widgets/                      # TaskCard, TaskFormSheet, TaskSummaryHeader, ApiSettingsDialog
└── main.dart
```

---

## Setup & Running

### 1. Create a Free Beeceptor CRUD API Endpoint
1. Visit [https://beeceptor.com/crud-api/](https://beeceptor.com/crud-api/).
2. Create an instant CRUD API for resource `/api/tasks` (you will receive a URL like `https://<your-id>.free.beeceptor.com/api/tasks`).

### 2. Install Dependencies & Run
```bash
flutter pub get

# Run with your Beeceptor CRUD API URL:
flutter run --dart-define=API_BASE_URL=https://<your-id>.free.beeceptor.com/api/tasks
```
> You can also run `flutter run` directly and paste your Beeceptor URL into the in-app **API Settings** (`API` icon in the top-right AppBar).

### 3. Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```
