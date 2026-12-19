# ShopPro Inventory — Flutter POS & Stock CRUD App (BLoC + Beeceptor REST API)

A senior-level Flutter CRUD application modeled after **SME Retail, POS, and Business Management** workflows (inventory valuation, SKU tracking, low-stock alerts, profit margin calculation, and live stock adjustments), built with **Clean Architecture**, **BLoC (`flutter_bloc`)**, **Dio**, **GetIt**, and **Beeceptor's Free Stateful CRUD API** (`https://beeceptor.com/crud-api/`).

---

## Key Features

- **Full REST CRUD Lifecycle (`GET`, `GET /:id`, `POST`, `PUT /:id`, `PATCH /:id`, `DELETE /:id`)** integrated with Beeceptor's Free CRUD API (`/api/products`).
- **BLoC State Management (`flutter_bloc` + `equatable`)** using Dart 3 `sealed class` events, immutable states, and a debug `BlocObserver`.
- **Optimistic UI Updates with Automatic Rollback**:
  - Instant `+1 / -1` (and `+5 / -5` in detail view) stock adjustments via `PATCH` with automatic rollback on API failure.
  - Optimistic swipe-to-delete via `DELETE` with confirmation dialog and rollback on error.
- **SME Retail / POS Business Logic**:
  - Real-time **Total Inventory Valuation** & **Units on Hand** KPI banner.
  - Derived **Stock Health** (`In Stock`, `Low Stock`, `Out of Stock`) based on per-product low-stock thresholds.
  - Live **Gross Profit Margin %** calculation from Selling Price & Unit Cost (both in the catalog and live inside the Create/Edit form).
  - Multi-criteria **Search** (Name, SKU, Supplier), **Category** & **Stock Status** filters, and **Sorting** (Newest, Name, Price, Low Stock first).
  - One-click **Load 3 Sample Products** seeder for testing against a fresh Beeceptor endpoint.
- **Flexible Endpoint Configuration**:
  - Pass a Beeceptor URL at build/run time via `--dart-define=API_BASE_URL=...`
  - Or switch endpoints at runtime via the in-app **API Settings** dialog (persisted with `shared_preferences`).
- **Typed Error Handling**: Gracefully handles timeouts, offline errors, 404s, 429 Beeceptor free-tier rate limits, and unconfigured Beeceptor subdomains.
- **Automated Test Suite**: Unit tests (Model & RemoteDataSource), `bloc_test` state transition & rollback tests, and Widget tests.

---

## Architecture

```text
lib/
├── core/
│   ├── bloc/app_bloc_observer.dart           # Debug BLoC event/error observer
│   ├── config/api_config.dart                # Beeceptor endpoint config (--dart-define + SharedPreferences)
│   ├── di/service_locator.dart               # GetIt dependency injection container
│   ├── error/api_exception.dart              # Typed domain/network exceptions
│   ├── network/dio_client.dart               # Dio setup, interceptors, and error mapper
│   └── theme/app_theme.dart                  # Material 3 light & dark themes (Navy + Gold)
├── features/products/
│   ├── domain/
│   │   ├── entities/product_entity.dart      # Immutable ProductEntity, margin & stock health logic
│   │   └── repositories/product_repository.dart
│   ├── data/
│   │   ├── datasources/product_remote_datasource.dart
│   │   ├── models/product_model.dart         # Defensive JSON serialization for schema-flexible Beeceptor APIs
│   │   └── repositories/product_repository_impl.dart
│   └── presentation/
│       ├── bloc/                             # ProductBloc, sealed ProductEvent, immutable ProductState
│       ├── pages/                            # ProductListPage, ProductDetailPage
│       └── widgets/                          # ProductCard, ProductFormSheet, InventorySummaryHeader, ApiSettingsDialog
└── main.dart
```

---

## Setup & Running

### 1. Create a Free Beeceptor CRUD API Endpoint
1. Visit [https://beeceptor.com/crud-api/](https://beeceptor.com/crud-api/).
2. Create an instant CRUD API for resource `/api/products` (e.g., `https://<your-id>.free.beeceptor.com/api/products`).

### 2. Install Dependencies & Run
```bash
flutter pub get

# Run with your Beeceptor CRUD API URL:
flutter run --dart-define=API_BASE_URL=https://<your-id>.free.beeceptor.com/api/products
```
> You can also launch the app directly with `flutter run` and paste your Beeceptor URL into the in-app **API Settings** (`API` icon in the top-right AppBar).

### 3. Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```
