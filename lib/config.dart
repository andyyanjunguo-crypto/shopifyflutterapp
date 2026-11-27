/// Storefront API configuration, supplied at build time with --dart-define
/// (usually `--dart-define-from-file=env/store.json`).
///
/// Example:
///   flutter run \
///     --dart-define=SHOPIFY_STORE_DOMAIN=your-store.myshopify.com \
///     --dart-define=SHOPIFY_STOREFRONT_TOKEN=xxxxxxxx
///
/// Both the store domain and the Storefront access token are required.
class ShopifyConfig {
  const ShopifyConfig({
    required this.storeDomain,
    required this.storefrontToken,
    this.apiVersion = defaultApiVersion,
  });

  static const defaultApiVersion = '2026-10';

  /// Configuration compiled in via --dart-define.
  static const fromEnvironment = ShopifyConfig(
    storeDomain: String.fromEnvironment('SHOPIFY_STORE_DOMAIN'),
    storefrontToken: String.fromEnvironment('SHOPIFY_STOREFRONT_TOKEN'),
    apiVersion: String.fromEnvironment(
      'SHOPIFY_API_VERSION',
      defaultValue: defaultApiVersion,
    ),
  );

  final String storeDomain;
  final String storefrontToken;
  final String apiVersion;

  /// Accepts `store.myshopify.com`, `https://store.myshopify.com/` etc.
  String get host => storeDomain
      .trim()
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'/.*$'), '');

  bool get isConfigured => host.isNotEmpty && storefrontToken.trim().isNotEmpty;

  Uri get endpoint => Uri.https(host, '/api/$apiVersion/graphql.json');
}
