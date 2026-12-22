# Claude Code guide: mini_shop

Project brief for Claude Code. Read it together with **[DESIGN.md](DESIGN.md)** (UI) and **[SETUP.md](SETUP.md)** (run and submission).

**Priority:** this file, `DESIGN.md` and `SETUP.md` follow the assignment brief and override any scaffold defaults still in the code (Firebase, auth, dotenv and so on). `AGENTS.md` points other coding agents here.

## Project

**Jr. Flutter Developer home task: Mini Shop App.** A user can browse products, search and filter by category, view product details and manage a cart. Package: `com.example.mini_shop`.

**Deadline:** 72 hours from receiving the task email. Finish all required features before any bonus item.

**Interview:** the developer must be able to explain and change any part of the code on site. Write simple, readable code. Avoid clever abstractions. After each milestone, explain briefly what was built and why.

### Stack

| Area             | Choice                                               |
| ---------------- | ---------------------------------------------------- |
| Platform         | Android (required), iOS optional                     |
| Flutter / Dart   | Flutter 3.x stable, Dart 3                           |
| Architecture     | feature-first with data / domain / presentation      |
| State management | Riverpod (manual providers, no generator)            |
| Navigation       | `go_router`                                          |
| Data source      | DummyJSON public REST API (no API key, no backend)   |
| Networking       | Dio                                                  |
| Persistence      | `shared_preferences` (cart, theme mode)              |
| Images           | `cached_network_image` + `skeletonizer` shimmer      |
| Theme            | Material 3, light and dark                           |
| Localization     | `easy_localization` (en, es)                         |

---

## First task: clean the scaffold

The assignment requires that `flutter pub get` and `flutter run` work **with no extra setup**. Do this before building features:

- Remove Firebase: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, their initialization, services, `firebase_options.dart` imports and any Google Services Gradle plugin.
- Remove auth: screens, providers, `SessionState`, route guards and redirects.
- Remove dotenv: `flutter_dotenv`, `dotenv.load`, and the `.env` entry under `assets:` in `pubspec.yaml`. The API base URL is a Dart constant.
- Remove unused packages: `geolocator`, `image_picker`, `flutter_secure_storage`, and `build_runner` if nothing else needs it.
- Delete or replace any default `test/widget_test.dart` that no longer compiles.
- Run `flutter pub get` and `flutter analyze` and fix all errors.

---

## Data source

Base URL: `https://dummyjson.com`

| Endpoint                                  | Purpose                    |
| ----------------------------------------- | -------------------------- |
| `GET /products?limit=10&skip=0`           | Paginated product list     |
| `GET /products/search?q={text}`           | Search products            |
| `GET /products/categories`                | All categories             |
| `GET /products/category/{slug}`           | Products in one category   |
| `GET /products/{id}`                      | Product details            |

- List responses have `products`, `total`, `skip`, `limit`. Search and category endpoints also accept `limit` and `skip`; paginate them the same way.
- Categories are objects (`slug`, `name`, `url`). Show `name`, request with `slug`.
- `brand` is missing on some products. Parse it as nullable and hide the row when absent.
- Numbers may arrive as `int` or `double`: parse with `(json['price'] as num).toDouble()`.
- Pass query text through Dio `queryParameters` so it is encoded.
- Prices are in USD. Always show them with a `$` sign and 2 decimals.

---

## Required features

All 8 are mandatory.

### 1. Product list
- 2-column grid: thumbnail, title, price, rating.
- Load 10 products at a time. Fetch the next 10 when the user scrolls near the bottom.
- Never run two page requests at once. Stop when the loaded count reaches `total`.
- Show a footer loader while loading more; if that request fails, keep the loaded items and show Retry in the footer.

### 2. Search
- Search bar with a **400 ms debounce** that calls the search endpoint.
- Cancel the pending timer on each keystroke and on dispose.
- Ignore stale responses (use a `CancelToken` or a request id).
- Clearing the text returns to the normal list.

### 3. Category filter
- Horizontal row of chips loaded from the API, plus an **All** chip.
- Selecting a chip shows only that category.
- The API cannot combine search and category, so: selecting a chip clears the search text, and typing a search selects All.

### 4. Product details
- Swipeable image gallery (`images`) with a page indicator.
- Title, brand, rating, stock, description, price.
- Discounted price = `price * (1 - discountPercentage / 100)`, with the original price struck through. With no discount, show one price only.
- "Add to cart" button.

### 5. Cart
- "Add to cart" on the details screen. Adding the same product again increases its quantity.
- Cart screen lists items with **+ / −** buttons, a **remove** option, **line totals** and a **grand total**.
- The − button stops at 1; removal uses the remove option.
- Line totals use the discounted price.
- **Cart item count badge on the app bar** (total quantity), visible on the list and details screens.

### 6. Persistence
- The cart **must survive an app restart**. Save it to `shared_preferences` as JSON after every change and load it on start.
- Each cart item stores a snapshot: id, title, thumbnail, price, discountPercentage, quantity.

### 7. Checkout summary
- Screen showing **subtotal**, a fixed **$5.00 delivery charge** and the **total**.
- "Place Order" clears the cart (memory and storage) and shows a **success screen**.
- Back from the success screen returns to the product list, not to checkout (`context.go`).
- Checkout is disabled when the cart is empty.

### 8. States
- Clear **loading**, **empty**, **error (with a Retry button)** and **no-internet** states.
- **Pull-to-refresh** on the product list. It reloads the current search or category from the first page, and also works from the empty and error states.
- No-internet is separate from generic errors: map Dio connection errors and timeouts to a `NetworkFailure`.
- Apply these states to the list, details and category chips (a chip failure must offer Retry).

---

## Bonus (optional, after all required features)

- [ ] At least **3 unit tests** (model parsing, cart total logic) and **1 widget test**
- [ ] **Light / dark theme toggle that persists**
- [ ] **Hero animation** from the grid image to the details image (tag by product id)
- [ ] **Cached network images** with **shimmer** loading placeholders
- [ ] A **release APK** attached to the submission

---

## Architecture

UI, state and data must stay in separate layers.

```text
lib/src/
├── features/
│   ├── products/
│   │   ├── data/          # models, remote datasource, repository impl
│   │   ├── domain/        # entities, repository contract
│   │   └── presentation/  # screens, widgets, providers
│   └── cart/              # cart, checkout, order success
│       ├── data/          # local datasource, repository impl
│       ├── domain/        # entities, repository contract, total logic
│       └── presentation/
├── shared/                # cross-feature widgets and utils
├── routing/
├── services/
└── theme/
```

- A feature may use another feature only through its public barrel file (for example `features/cart/cart.dart`), never its internals.
- Widgets never call Dio or `shared_preferences` directly. Flow: widget → provider → repository → datasource.
- Put price, discount and total calculations in pure Dart, outside widgets, so they can be unit tested.
- Do not add use-case classes that only forward a call to a repository.
- Do not add Freezed or code generation for models. Use plain classes with `fromJson` / `toJson`.

---

## State management (Riverpod)

- Model async UI with the scaffold's sealed `RequestState<T>` and exhaustive `switch`, not raw booleans.
- `ref.watch` inside `build()`; `ref.read` in callbacks. Never `ref.read` in `build()`.
- One `ProviderScope` at the app root.
- Use the Riverpod version and notifier style already in `pubspec.yaml`.
- Keep navigation and toasts out of rebuild paths.

---

## Navigation

- All routes live in `lib/src/routing/app_router.dart`: product list, details (`/products/:id`), cart, checkout, order success.
- Use named routes. `context.push()` to go deeper, `context.go()` to replace the stack.

---

## Networking and errors

- Use the shared `Dio` instance from `lib/src/config/app_config.dart` with the base URL and timeouts.
- Repositories return `FutureEither<T>` through `runTask()`. Raw `DioException` never reaches the UI.
- No empty `catch` blocks.

---

## Conventions

- Files `snake_case.dart`, classes `PascalCase`, private members `_camelCase`.
- Prefer `const` constructors. Avoid `dynamic` outside JSON parsing.
- Import barrel: `package:mini_shop/src/imports/imports.dart`.
- Logging with `AppLogger`; user feedback with `showGlobalToast()`.
- Do not disable lint rules without a comment explaining why.
- Do not add a second state-management or routing library.

---

## Git workflow

- **Commit as you go.** A single commit with the whole app loses points.
- Commit after each working milestone with a clear message, for example: scaffold cleanup, product models and repository, grid and pagination, search, categories, details, cart, persistence, checkout, states, tests, README.
- Never squash the history or fake commit dates.
- Never commit `build/`, `.dart_tool/`, `.idea/`, `.vscode/`, `*.iml`, `.env` or keystores. Check `.gitignore` before the first commit.
- **Do** commit `pubspec.lock`, the `android/` folder and generated Dart files the app needs to compile.
- Do not commit the assignment PDF.

---

## Editing native files

Leave native folders alone, except for what the app needs: the `INTERNET` permission and app label in `android/app/src/main/AndroidManifest.xml`, and removal of Firebase Gradle plugins.

---

## Verification

Run after every milestone:

```bash
flutter pub get
flutter analyze   # must show no errors
flutter test
```

## Definition of done

- [ ] All 8 required features work on an Android device or emulator
- [ ] Loading, empty, error and no-internet states checked (test with airplane mode)
- [ ] Cart survives a full app restart
- [ ] UI checked on a small and a large phone
- [ ] A fresh clone runs with only `flutter pub get` and `flutter run`
- [ ] `flutter analyze` shows no errors
- [ ] `README.md` and submission checklist in `SETUP.md` completed