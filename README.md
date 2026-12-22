# Mini Shop

A small shopping app built with Flutter: browse products, search and filter by category, view product details and manage a cart. Data comes from the public [DummyJSON](https://dummyjson.com) products API.

## How to run

You need Flutter 3.x stable, an Android device or emulator, and an internet connection.

```bash
git clone https://github.com/nowshinfabiha/mini_shop.git
cd mini_shop
flutter pub get
flutter run
```

No API key, `.env` file or other setup is needed.

Checks and release build:

```bash
flutter analyze
flutter test
flutter build apk --release
```

## Screenshots

| Product list | Product details | Cart | Checkout |
| --- | --- | --- | --- |
| ![Product list](screenshots/product_list.jpeg) | ![Product details](screenshots/product_details.jpeg) | ![Cart](screenshots/cart.jpeg) | ![Checkout](screenshots/checkout.jpeg) |

## Features

- [ ] 2-column product grid with thumbnail, title, price and rating
- [ ] Pagination: 10 products at a time, loading more on scroll
- [ ] Search with a 400 ms debounce
- [ ] Category chips loaded from the API, plus "All"
- [ ] Product details: swipeable gallery, brand, rating, stock, description and discounted price
- [ ] Cart with quantity controls, remove, line totals, grand total and app bar badge
- [ ] Cart persists across app restarts
- [ ] Checkout summary with a $5 delivery charge and an order success screen
- [ ] Loading, empty, error (with Retry) and no-internet states
- [ ] Pull-to-refresh on the product list

### Bonus

- [ ] At least 3 unit tests and 1 widget test
- [ ] Light / dark theme toggle that persists
- [ ] Hero animation from grid image to details image
- [ ] Cached network images with shimmer placeholders
- [ ] Release APK

## State management: Riverpod

I chose Riverpod because:

- **Clear separation:** state lives in providers, outside the widgets, so UI, state and data stay in separate layers.
- **Easy to test:** providers can be overridden with fake repositories, without a widget tree.
- **Shared state is simple:** the cart badge, details screen, cart and checkout all read the same cart provider.
- **Safe access:** providers do not depend on `BuildContext`, and many mistakes are caught at compile time.

Providers are written by hand, without code generation, so no build step is needed.

## Other choices

| Purpose | Package |
| --- | --- |
| Navigation | `go_router` |
| Networking | `dio` |
| Cart and theme storage | `shared_preferences` |
| Image caching and loading placeholders | `cached_network_image`, `skeletonizer` |
| Localization (English, Spanish) | `easy_localization` |

## Folder structure

```text
lib/
├── main.dart
└── src/
    ├── features/
    │   ├── products/          # list, search, categories, details
    │   │   ├── data/          # models, remote data source, repository
    │   │   ├── domain/        # entities, repository contract
    │   │   └── presentation/  # screens, widgets, providers
    │   └── cart/              # cart, checkout, order success
    │       ├── data/
    │       ├── domain/        # includes total calculations
    │       └── presentation/
    ├── shared/                # reusable widgets and helpers
    ├── routing/               # app routes
    ├── services/
    └── theme/
```

Data flows one way: widget → provider → repository → data source.

## Incomplete / known limitations

- TODO: list anything that is not finished, or write "Nothing" once every feature above is verified.
- The DummyJSON API cannot search within a category, so searching selects "All" and selecting a category clears the search.