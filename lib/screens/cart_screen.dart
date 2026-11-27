import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/cart.dart';
import '../state/cart_model.dart';
import 'widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context, String url) async {
    // Shopify hosts checkout; open it in an in-app browser tab.
    final ok = await launchUrl(Uri.parse(url),
        mode: LaunchMode.inAppBrowserView);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open checkout')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CartModel>();
    final cart = model.cart;
    final empty = cart == null || cart.lines.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Column(
        children: [
          if (model.busy) const LinearProgressIndicator(),
          if (model.error != null)
            MaterialBanner(
              content: Text(model.error!),
              actions: [
                TextButton(
                    onPressed: model.restore, child: const Text('Reload')),
              ],
            ),
          Expanded(
            child: empty
                ? const Center(child: Text('Your cart is empty'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.lines.length,
                    separatorBuilder: (_, _) => const Divider(height: 24),
                    itemBuilder: (_, i) => _LineTile(line: cart.lines[i]),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: empty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Text('Subtotal',
                          style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      Text('${cart.subtotal}',
                          style: Theme.of(context).textTheme.titleMedium),
                    ]),
                    const SizedBox(height: 4),
                    Text('Taxes and shipping calculated at checkout',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52)),
                      onPressed: model.busy
                          ? null
                          : () => _checkout(context, cart.checkoutUrl),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final model = context.read<CartModel>();
    final busy = context.select<CartModel, bool>((c) => c.busy);
    final text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(
              dimension: 80, child: ShopNetworkImage(line.image)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.productTitle, style: text.titleSmall),
              if (line.variantTitle != 'Default Title')
                Text(line.variantTitle, style: text.bodySmall),
              const SizedBox(height: 4),
              Text('${line.total}', style: text.bodyMedium),
              Row(children: [
                IconButton(
                  icon: Icon(line.quantity == 1
                      ? Icons.delete_outline
                      : Icons.remove),
                  onPressed: busy
                      ? null
                      : () => model.setQuantity(line.id, line.quantity - 1),
                ),
                Text('${line.quantity}'),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: busy
                      ? null
                      : () => model.setQuantity(line.id, line.quantity + 1),
                ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}
