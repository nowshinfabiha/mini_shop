# Design system: mini_shop

Consult this before changing UI code. The assignment asks for **a tidy, usable UI on small and large phones**.

---

## Theme

- Material 3, defined in `lib/src/theme/theme.dart`. No one-off `ThemeData` in features.
- Seed color `#6750A4` via `ColorScheme.fromSeed`.
- Light and dark themes. The app follows the system by default.
- **Theme toggle (bonus):** an app bar action on the product list switches light / dark, and the choice is saved in `shared_preferences` and restored on start.

## Color

- `context.colors` for Material roles, `context.appColors` for success, warning and info.
- No hardcoded hex colors, `Colors.white` or `Colors.black` for surfaces.
- Check every screen in both themes.

## Typography

- `context.textTheme` for all text. Platform default fonts.
- Discounted price: emphasized `titleLarge` in `primary`. Original price: `bodyMedium`, `onSurfaceVariant`, `TextDecoration.lineThrough`.

## Tokens

Import `package:mini_shop/src/theme/theme_constants.dart`: `AppSpacing`, `AppBorders`, `AppShadows`, `AppDurations`, `AppCurves`. No magic padding or radius numbers.

---

## Components

Prefer the existing `App*` widgets in `lib/src/shared/widgets/ui/` over raw Material widgets. Check a widget's API before using it.

| Need                 | Widget                                    |
| -------------------- | ----------------------------------------- |
| Screen and app bar   | `AppScaffold`, `AppTopBar`                |
| Cart count           | `AppBadge`                                |
| Search               | `AppSearchField`                          |
| Category chips       | `AppChip`                                 |
| Product card         | `AppCard`, `CommonImage`                  |
| Gallery indicator    | `AppPageIndicator`                        |
| Buttons              | `AppButton`, `AppIconButton`              |
| Loading              | `AppSkeleton`, `AppLoading`               |
| Error and no-internet| `AppErrorWidget` with Retry               |
| Empty                | `AppEmptyState`                           |

---

## Screens

### Product list
- App bar: title, theme toggle, cart icon with count badge.
- Below it: search bar, then a horizontally scrolling chip row starting with **All**.
- 2-column grid. Card: thumbnail, title (max 2 lines, ellipsis), price, rating with star.
- Pull-to-refresh; footer loader or footer Retry for the next page.

### Product details
- App bar with cart badge.
- Swipeable gallery with page indicator.
- Title, brand, rating, stock ("Out of stock" when 0, with Add to cart disabled), discounted and original price, description.
- "Add to cart" pinned at the bottom inside `SafeArea`, with a short confirmation toast.

### Cart
- Item row: thumbnail, title, unit price, − quantity +, remove button, line total.
- Grand total and Checkout button pinned at the bottom.
- Empty state with a button back to the products.

### Checkout summary
- Subtotal, Delivery `$5.00`, Total (emphasized), "Place Order" button.

### Order success
- Success icon, short message, "Continue shopping" button.

---

## States

| State       | UI                                                    |
| ----------- | ----------------------------------------------------- |
| Loading     | Shimmer skeleton shaped like the content              |
| Empty       | Icon and message, for example "No products found"     |
| Error       | Message and **Retry** button                          |
| No internet | Offline icon, "No internet connection", **Retry**     |

---

## Images and motion

- `cached_network_image` with a shimmer placeholder and an error icon fallback.
- **Hero** from grid image to details image, tag `product-image-<id>`. The first gallery page must show the same image as the card (pass it with the navigation) so the animation does not wait for the details request.

---

## Responsive layout (no ScreenUtil)

- Use `LayoutBuilder`, `MediaQuery`, `Flexible` and `Expanded`.
- The grid stays at 2 columns. Size card height so that nothing overflows on a 360 dp wide phone or with larger system text.
- Make detail, checkout and success screens scrollable.
- Tap targets at least 48 dp; add tooltips to icon buttons.

---

## Localization

- User-visible strings go in `assets/translations/en.json` and `es.json`; no hardcoded strings in widgets.
- Regenerate keys with the command in `SETUP.md` and commit the generated file.
- API content (titles, descriptions, categories) is shown as received.
- Currency stays `$` in every language.