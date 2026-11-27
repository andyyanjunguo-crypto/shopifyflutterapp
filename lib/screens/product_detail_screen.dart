import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/money.dart';
import '../models/product.dart';
import '../shopify/storefront_client.dart';
import '../state/cart_model.dart';
import 'widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.handle, this.preview});

  final String handle;

  /// Card data shown while the full product loads.
  final Product? preview;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  String? _error;
  final _selected = <String, String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final p =
          await context.read<StorefrontClient>().fetchProduct(widget.handle);
      if (!mounted) return;
      // Preselect the first available variant's options.
      final first = p.variants.firstWhere((v) => v.availableForSale,
          orElse: () => p.variants.first);
      setState(() {
        _product = p;
        _selected
          ..clear()
          ..addAll(first.selectedOptions);
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  ProductVariant? get _variant {
    final p = _product;
    if (p == null) return null;
    for (final v in p.variants) {
      if (v.selectedOptions.entries.every((e) => _selected[e.key] == e.value)) {
        return v;
      }
    }
    return null;
  }

  Future<void> _addToCart() async {
    final variant = _variant;
    if (variant == null) return;
    final cart = context.read<CartModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await cart.add(variant.id);
    messenger.showSnackBar(SnackBar(
      content: Text(ok ? 'Added to cart' : (cart.error ?? 'Could not add')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = _product ?? widget.preview;
    return Scaffold(
      appBar: AppBar(
        title: Text(p?.title ?? ''),
        actions: const [CartButton()],
      ),
      body: _error != null
          ? ErrorRetry(message: _error!, onRetry: _load)
          : p == null
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(p),
      bottomNavigationBar: _product == null ? null : _buildBuyBar(),
    );
  }

  Widget _buildContent(Product p) {
    final text = Theme.of(context).textTheme;
    final variant = _variant;
    final images = p.images.isNotEmpty
        ? p.images
        : [if (p.featuredImage != null) p.featuredImage!];
    final heroImage = variant?.image ?? p.featuredImage;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: images.length <= 1
              ? Hero(tag: p.id, child: ShopNetworkImage(heroImage))
              : PageView(
                  children: [
                    Hero(tag: p.id, child: ShopNetworkImage(heroImage)),
                    for (final img in images.where((i) => i.url != heroImage?.url))
                      ShopNetworkImage(img),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.title, style: text.headlineSmall),
              const SizedBox(height: 8),
              _Price(
                price: variant?.price ?? p.minPrice,
                compareAt: variant?.compareAtPrice,
              ),
              if (_product == null)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              for (final option in p.options)
                if (!(option.values.length == 1 &&
                    option.values.first == 'Default Title'))
                  _OptionPicker(
                    option: option,
                    selected: _selected[option.name],
                    onSelected: (v) =>
                        setState(() => _selected[option.name] = v),
                  ),
              if (p.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(p.description, style: text.bodyMedium),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBuyBar() {
    final variant = _variant;
    final busy = context.select<CartModel, bool>((c) => c.busy);
    final available = variant?.availableForSale ?? false;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: available && !busy ? _addToCart : null,
          child: busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(variant == null
                  ? 'Unavailable'
                  : available
                      ? 'Add to cart'
                      : 'Sold out'),
        ),
      ),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price({required this.price, this.compareAt});
  final Money price;
  final Money? compareAt;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onSale = compareAt != null && compareAt!.amount > price.amount;
    return Row(children: [
      Text('$price', style: text.titleLarge),
      if (onSale) ...[
        const SizedBox(width: 8),
        Text('$compareAt',
            style: text.titleMedium?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: Theme.of(context).colorScheme.outline,
            )),
      ],
    ]);
  }
}

class _OptionPicker extends StatelessWidget {
  const _OptionPicker({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final ProductOption option;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(option.name, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in option.values)
                ChoiceChip(
                  label: Text(value),
                  selected: value == selected,
                  onSelected: (_) => onSelected(value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
