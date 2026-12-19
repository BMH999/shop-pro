# ShopPro Inventory — Flutter POS & Stock CRUD App (BLoC + Beeceptor REST API)

A senior-level Flutter CRUD application modeled after **SME Retail, POS, and Business Management** workflows (inventory valuation, SKU tracking, low-stock alerts, profit margin calculation, and live stock adjustments), built with **Clean Architecture**, **BLoC (`flutter_bloc`)**, **Dio**, **GetIt**, and **Beeceptor's Free Stateful CRUD API** (`https://beeceptor.com/crud-api/`).

---

## Key Features

- **Custom App Logo & Branded Animated Splash Screen**: Generated Android, iOS, and Web launcher icons (`assets/icon/app_icon.png`) + animated Deep Navy & Gold `SplashPage` that pre-fetches data before transitioning into the dashboard.
- **Full REST CRUD Lifecycle (`GET`, `GET /:id`, `POST`, `PUT /:id`, `PATCH /:id`, `DELETE /:id`)** integrated with Beeceptor's Free CRUD API (`/api/products`).
- **Interactive Demo Data Mode & Live API Switcher**:
  - Preloaded with **14 realistic SME retail & POS items** out-of-the-box so evaluators can test full CRUD, pagination, margin analytics, and filters immediately offline.
  - Tap the **`DEMO` / `LIVE API`** pill in the AppBar to connect any Beeceptor CRUD URL at runtime (or pass `--dart-define=API_BASE_URL=...`).
- **BLoC State Management (`flutter_bloc` + `equatable`)** using Dart 3 `sealed class` events, immutable states, `ThemeCubit` (Light/Dark persistence), and a debug `BlocObserver`.
- **Pull-to-Refresh, Infinite-Scroll Pagination & Skeleton Loading**:
  - Deterministic `Completer`-backed `RefreshIndicator`.
  - Infinite-scroll pagination (`ScrollController` + Load More footer showing visible vs total count).
  - Animated pulsing skeleton loader (`InventorySkeletonLoader`).
- **Optimistic UI Updates, Undo Delete & Quick Restock**:
  - Instant `+1 / -1` (and `+5 / -5` in detail view) stock adjustments via `PATCH` with automatic rollback on API failure.
  - One-tap **Quick Restock to Optimal** button for Low/Out-of-Stock items.
  - Swipe-to-delete with confirmation dialog, rollback on error, and **UNDO** SnackBar action.
- **Rich Product Details & Business Tools**:
  - Hero banner, copy-to-clipboard SKU & Resource ID, Stock Health progress bar, 2×2 Financial Insights (Price, Cost, Unit Profit + Gross Margin %, Stock Value), **Duplicate Product (`-COPY`)**, and **Export CSV to Clipboard**.
- **Automated Test Suite**: 23 unit, datasource, `bloc_test`, and widget tests.

---

## Setup & Running

### 1. Run Immediately (Interactive Demo Mode)
```bash
flutter pub get
flutter run
```

### 2. Run Connected to Your Beeceptor CRUD API
1. Create a free instant CRUD endpoint at [https://beeceptor.com/crud-api/](https://beeceptor.com/crud-api/) (e.g., `/api/products`).
2. Run with your generated URL:
```bash
flutter run --dart-define=API_BASE_URL=https://<your-id>.free.beeceptor.com/api/products
```
> Or tap the **`DEMO` / `LIVE API`** pill in the AppBar to switch at runtime.

### 3. Static Analysis & Tests
```bash
flutter analyze
flutter test
```
