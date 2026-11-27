import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/money.dart';
import '../state/cart_model.dart';
import 'cart_screen.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartModel, int>((c) => c.count);
    return IconButton(
      tooltip: 'Cart',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const CartScreen())),
    );
  }
}

class ShopNetworkImage extends StatelessWidget {
  const ShopNetworkImage(this.image, {super.key, this.fit = BoxFit.cover});

  final ShopImage? image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.image_outlined)),
    );
    if (image == null) return placeholder;
    return Image.network(
      image!.url,
      fit: fit,
      semanticLabel: image!.altText,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ]),
        ),
      );
}
