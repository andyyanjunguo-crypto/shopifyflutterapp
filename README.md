# Shop — Flutter + Shopify Storefront API

Product catalog, product detail with variant picker, a persistent cart (Storefront Cart API) and Shopify-hosted checkout.

## Run

The app needs a real Shopify store: copy `env/store.example.json` to `env/store.json` (git-ignored) and fill in the `.myshopify.com` domain and Storefront API public access token (Shopify admin → Headless channel, or Settings → Apps → Develop apps). Then:

    flutter run --dart-define-from-file=env/store.json

Without a store configured, every request fails with a "not configured" error.

## Layout

- `lib/config.dart` — endpoint / token config
- `lib/shopify/` — GraphQL client and queries
- `lib/models/` — Product, Variant, Cart, Money
- `lib/state/cart_model.dart` — cart state (cart id persisted with shared_preferences)
- `lib/screens/` — product grid with search + infinite scroll, product detail, cart
- `tool/smoke.dart` — `dart run tool/smoke.dart` exercises every query/mutation against the store in `env/store.json`
