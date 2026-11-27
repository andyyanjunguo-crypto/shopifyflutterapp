import 'package:flutter_test/flutter_test.dart';
import 'package:shopify_store/models/cart.dart';
import 'package:shopify_store/models/product.dart';

void main() {
  test('parses a product with variants', () {
    final p = Product.fromJson({
      'id': 'gid://shopify/Product/1',
      'handle': 'tee',
      'title': 'Tee',
      'featuredImage': {'url': 'https://x/a.jpg', 'altText': null},
      'priceRange': {
        'minVariantPrice': {'amount': '10.0', 'currencyCode': 'USD'},
      },
      'options': [
        {'name': 'Size', 'values': ['S', 'M']},
      ],
      'variants': {
        'edges': [
          {
            'node': {
              'id': 'v1',
              'title': 'S',
              'availableForSale': true,
              'price': {'amount': '10.0', 'currencyCode': 'USD'},
              'compareAtPrice': null,
              'selectedOptions': [
                {'name': 'Size', 'value': 'S'},
              ],
              'image': null,
            },
          },
        ],
      },
    });
    expect(p.minPrice.toString(), r'$10.00');
    expect(p.variants.single.selectedOptions, {'Size': 'S'});
  });

  test('parses a cart', () {
    final money = {'amount': '20.0', 'currencyCode': 'GBP'};
    final cart = Cart.fromJson({
      'id': 'c1',
      'checkoutUrl': 'https://shop/checkout',
      'totalQuantity': 2,
      'cost': {'subtotalAmount': money, 'totalAmount': money},
      'lines': {
        'edges': [
          {
            'node': {
              'id': 'l1',
              'quantity': 2,
              'cost': {'totalAmount': money},
              'merchandise': {
                'id': 'v1',
                'title': 'M',
                'image': null,
                'price': {'amount': '10.0', 'currencyCode': 'GBP'},
                'product': {'title': 'Tee', 'handle': 'tee'},
              },
            },
          },
        ],
      },
    });
    expect(cart.subtotal.toString(), '£20.00');
    expect(cart.lines.single.productTitle, 'Tee');
  });
}
