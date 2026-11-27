import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/cart.dart';
import '../models/product.dart';
import 'queries.dart';

class StorefrontException implements Exception {
  StorefrontException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Thin GraphQL client for the Shopify Storefront API.
class StorefrontClient {
  StorefrontClient({http.Client? httpClient, ShopifyConfig? config})
      : _http = httpClient ?? http.Client(),
        config = config ?? ShopifyConfig.fromEnvironment;

  final http.Client _http;
  final ShopifyConfig config;

  Future<Map<String, dynamic>> _query(
    String query, [
    Map<String, dynamic> variables = const {},
  ]) async {
    if (!config.isConfigured) {
      throw StorefrontException(
        'Shopify store is not configured. Set SHOPIFY_STORE_DOMAIN and '
        'SHOPIFY_STOREFRONT_TOKEN (run with '
        '--dart-define-from-file=env/store.json).',
      );
    }
    final headers = {
      'Content-Type': 'application/json',
      'X-Shopify-Storefront-Access-Token': config.storefrontToken.trim(),
    };
    final res = await _http.post(
      config.endpoint,
      headers: headers,
      body: jsonEncode({'query': query, 'variables': variables}),
    );
    if (res.statusCode != 200) {
      throw StorefrontException('HTTP ${res.statusCode}: ${res.body}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final errors = body['errors'] as List?;
    if (errors != null && errors.isNotEmpty) {
      throw StorefrontException(
          errors.map((e) => (e as Map)['message']).join('\n'));
    }
    return body['data'] as Map<String, dynamic>;
  }

  // ---------- Products ----------

  Future<ProductPage> fetchProducts({
    int first = 20,
    String? after,
    String? search,
  }) async {
    final data = await _query(productsQuery, {
      'first': first,
      'after': after,
      'query': (search == null || search.isEmpty) ? null : search,
    });
    return ProductPage.fromJson(data['products'] as Map<String, dynamic>);
  }

  Future<Product> fetchProduct(String handle) async {
    final data = await _query(productQuery, {'handle': handle});
    final json = data['product'];
    if (json == null) throw StorefrontException('Product not found');
    return Product.fromJson(json as Map<String, dynamic>);
  }

  // ---------- Cart ----------

  Future<Cart?> fetchCart(String cartId) async {
    final data = await _query(cartQuery, {'id': cartId});
    final json = data['cart'];
    return json == null ? null : Cart.fromJson(json as Map<String, dynamic>);
  }

  Future<Cart> createCart({List<Map<String, dynamic>> lines = const []}) async {
    final data = await _query(cartCreateMutation, {
      'input': {'lines': lines},
    });
    return _cartFromPayload(data['cartCreate']);
  }

  Future<Cart> addLines(String cartId, String merchandiseId, int qty) async {
    final data = await _query(cartLinesAddMutation, {
      'cartId': cartId,
      'lines': [
        {'merchandiseId': merchandiseId, 'quantity': qty},
      ],
    });
    return _cartFromPayload(data['cartLinesAdd']);
  }

  Future<Cart> updateLine(String cartId, String lineId, int qty) async {
    final data = await _query(cartLinesUpdateMutation, {
      'cartId': cartId,
      'lines': [
        {'id': lineId, 'quantity': qty},
      ],
    });
    return _cartFromPayload(data['cartLinesUpdate']);
  }

  Future<Cart> removeLine(String cartId, String lineId) async {
    final data = await _query(cartLinesRemoveMutation, {
      'cartId': cartId,
      'lineIds': [lineId],
    });
    return _cartFromPayload(data['cartLinesRemove']);
  }

  Cart _cartFromPayload(dynamic payload) {
    final p = payload as Map<String, dynamic>;
    final errors = (p['userErrors'] as List?) ?? const [];
    if (errors.isNotEmpty) {
      throw StorefrontException(
          errors.map((e) => (e as Map)['message']).join('\n'));
    }
    return Cart.fromJson(p['cart'] as Map<String, dynamic>);
  }
}
