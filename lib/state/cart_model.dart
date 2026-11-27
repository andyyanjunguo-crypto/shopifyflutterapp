import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart.dart';
import '../shopify/storefront_client.dart';

/// Holds the shopper's cart. The cart lives on Shopify; only its id is
/// stored on the device so it survives app restarts.
class CartModel extends ChangeNotifier {
  CartModel(this._client);

  static const _prefsKey = 'shopify_cart_id';

  final StorefrontClient _client;

  Cart? _cart;
  bool _busy = false;
  String? _error;

  Cart? get cart => _cart;
  bool get busy => _busy;
  String? get error => _error;
  int get count => _cart?.totalQuantity ?? 0;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_prefsKey);
    if (id == null) return;
    await _run(() async {
      _cart = await _client.fetchCart(id);
      // Carts expire, or are completed after checkout.
      if (_cart == null) await prefs.remove(_prefsKey);
    });
  }

  Future<bool> add(String variantId, {int quantity = 1}) => _run(() async {
        final existing = _cart;
        _cart = existing == null
            ? await _client.createCart(lines: [
                {'merchandiseId': variantId, 'quantity': quantity},
              ])
            : await _client.addLines(existing.id, variantId, quantity);
        await _saveId();
      });

  Future<bool> setQuantity(String lineId, int quantity) => _run(() async {
        final id = _cart!.id;
        _cart = quantity <= 0
            ? await _client.removeLine(id, lineId)
            : await _client.updateLine(id, lineId, quantity);
      });

  /// Call after checkout finishes so the next purchase starts a fresh cart.
  Future<void> clear() async {
    _cart = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    notifyListeners();
  }

  Future<void> _saveId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, _cart!.id);
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
