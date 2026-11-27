# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Flutter mobile app (Android + iOS; web enabled for debugging in Chrome — `flutter run -d chrome --web-port 5000`) for a Shopify store, built on the Shopify **Storefront API** (GraphQL). Package name: `shopify_store`.

## Commands

```
flutter pub get
flutter analyze
flutter test                                   # all tests
flutter test test/widget_test.dart             # one file
flutter test --plain-name "parses a cart"      # one test by name
dart run tool/smoke.dart                       # live check of every query/mutation against the store in env/store.json
flutter run                                    # needs an Android emulator / iOS simulator / device
```

Store selection is compile-time via `--dart-define` (read in `lib/config.dart`):

```
flutter run --dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com \
            --dart-define=SHOPIFY_STOREFRONT_TOKEN=... \
            --dart-define=SHOPIFY_API_VERSION=2026-10
```

VS Code launch configs (`.vscode/launch.json`) read these from `env/store.json` via `--dart-define-from-file` (git-ignored; template in `env/store.example.json`). There is no demo/mock fallback: the app only talks to the real store, and `StorefrontClient` throws a "not configured" `StorefrontException` if the domain or token is missing. `tool/smoke.dart` runs under plain `dart` (which has no `--define-from-file`), so it reads `env/store.json` itself unless `-D` defines are passed.

## Architecture

- **No codegen, no GraphQL client library.** `lib/shopify/queries.dart` holds raw GraphQL strings built from shared field fragments (`_productCardFields`, `_cartFields`, `_moneyFields`) via Dart string interpolation — GraphQL `$variables` must be escaped as `\$`. `StorefrontClient` (`lib/shopify/storefront_client.dart`) POSTs them with `package:http`, throws `StorefrontException` on HTTP errors, top-level `errors`, or mutation `userErrors`.
- **Models are hand-written `fromJson`** (`lib/models/`). They unwrap Relay `edges { node }` connections themselves. If you add a field to a query, add it to the model and vice versa — the cart fragment is shared by every cart mutation, so `Cart.fromJson` must match `_cartFields` exactly.
- **Everything under `lib/shopify/` and `lib/models/` and `lib/config.dart` is pure Dart** (no Flutter imports). Keep it that way so `tool/smoke.dart` can run with `dart run`.
- **State:** `provider`. `main.dart` provides a single `StorefrontClient` (`Provider.value`) and a `CartModel` (`ChangeNotifier`). Screens fetch catalog data directly from the client in their own `State`; only the cart is global state.
- **Cart lives on Shopify.** `CartModel` stores only the cart id in `shared_preferences` (`shopify_cart_id`), restores it at startup, lazily creates the cart on first add, and replaces its whole `Cart` with whatever each mutation returns. A null `fetchCart` result means the cart expired/was checked out and the stored id is dropped.
- **Checkout** is Shopify-hosted: the cart's `checkoutUrl` is opened with `url_launcher` (`LaunchMode.inAppBrowserView`). The app does not detect checkout completion yet.
- **Variant selection** (product detail) is a map of option name → value; the selected variant is the one whose `selectedOptions` all match. Options with the single value `Default Title` are hidden (Shopify's placeholder for products without variants).
- Android manifest declares `INTERNET` plus `<queries>` for https VIEW intents and Custom Tabs — required for release builds and for `url_launcher` on Android 11+.
