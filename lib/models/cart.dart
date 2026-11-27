import 'money.dart';

class CartLine {
  const CartLine({
    required this.id,
    required this.quantity,
    required this.total,
    required this.variantId,
    required this.variantTitle,
    required this.productTitle,
    required this.productHandle,
    required this.unitPrice,
    this.image,
  });

  final String id;
  final int quantity;
  final Money total;
  final String variantId;
  final String variantTitle;
  final String productTitle;
  final String productHandle;
  final Money unitPrice;
  final ShopImage? image;

  factory CartLine.fromJson(Map<String, dynamic> j) {
    final m = j['merchandise'] as Map<String, dynamic>;
    return CartLine(
      id: j['id'] as String,
      quantity: j['quantity'] as int,
      total: Money.fromJson(j['cost']['totalAmount'] as Map<String, dynamic>),
      variantId: m['id'] as String,
      variantTitle: m['title'] as String,
      productTitle: m['product']['title'] as String,
      productHandle: m['product']['handle'] as String,
      unitPrice: Money.fromJson(m['price'] as Map<String, dynamic>),
      image: ShopImage.maybe(m['image']),
    );
  }
}

class Cart {
  const Cart({
    required this.id,
    required this.checkoutUrl,
    required this.totalQuantity,
    required this.subtotal,
    required this.total,
    required this.lines,
  });

  final String id;
  final String checkoutUrl;
  final int totalQuantity;
  final Money subtotal;
  final Money total;
  final List<CartLine> lines;

  factory Cart.fromJson(Map<String, dynamic> j) => Cart(
        id: j['id'] as String,
        checkoutUrl: j['checkoutUrl'] as String,
        totalQuantity: j['totalQuantity'] as int,
        subtotal:
            Money.fromJson(j['cost']['subtotalAmount'] as Map<String, dynamic>),
        total: Money.fromJson(j['cost']['totalAmount'] as Map<String, dynamic>),
        lines: ((j['lines']['edges'] as List?) ?? const [])
            .map((e) => CartLine.fromJson((e as Map)['node']))
            .toList(),
      );
}
