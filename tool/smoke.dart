import 'dart:convert';
import 'dart:io';

import 'package:shopify_store/config.dart';
import 'package:shopify_store/shopify/storefront_client.dart';

/// Live check against the configured store. Uses -D defines if given,
/// otherwise reads env/store.json.
Future<void> main() async {
  var config = ShopifyConfig.fromEnvironment;
  if (!config.isConfigured) {
    final file = File('env/store.json');
    if (!file.existsSync()) {
      stderr.writeln('No store config: create env/store.json '
          '(see env/store.example.json).');
      exit(1);
    }
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    config = ShopifyConfig(
      storeDomain: json['SHOPIFY_STORE_DOMAIN'] as String? ?? '',
      storefrontToken: json['SHOPIFY_STOREFRONT_TOKEN'] as String? ?? '',
      apiVersion: json['SHOPIFY_API_VERSION'] as String? ??
          ShopifyConfig.defaultApiVersion,
    );
  }
  print('store: ${config.endpoint}');
  final c = StorefrontClient(config: config);
  final page = await c.fetchProducts(first: 3);
  print('products: ${page.products.map((p) => '${p.title} ${p.minPrice}').toList()}');
  final p = await c.fetchProduct(page.products.first.handle);
  print('options: ${p.options.map((o) => '${o.name}=${o.values}').toList()} variants: ${p.variants.length}');
  var cart = await c.createCart(lines: [{'merchandiseId': p.variants.first.id, 'quantity': 1}]);
  cart = await c.addLines(cart.id, p.variants.last.id, 2);
  print('cart qty ${cart.totalQuantity} subtotal ${cart.subtotal}');
  cart = await c.updateLine(cart.id, cart.lines.first.id, 3);
  cart = await c.removeLine(cart.id, cart.lines.last.id);
  print('after update/remove: qty ${cart.totalQuantity}, lines ${cart.lines.length}');
  final fetched = await c.fetchCart(cart.id);
  print('refetched: ${fetched?.totalQuantity} checkout ${fetched?.checkoutUrl}');
}
