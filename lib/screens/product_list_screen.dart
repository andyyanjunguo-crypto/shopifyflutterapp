import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../shopify/storefront_client.dart';
import 'product_detail_screen.dart';
import 'widgets.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _products = <Product>[];
  final _scroll = ScrollController();
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;
  String _search = '';

  StorefrontClient get _client => context.read<StorefrontClient>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 600) _loadMore();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _products.clear();
      _cursor = null;
      _hasMore = true;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _client.fetchProducts(after: _cursor, search: _search);
      if (!mounted) return;
      setState(() {
        _products.addAll(page.products);
        _cursor = page.endCursor;
        _hasMore = page.hasNextPage;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: const [CartButton()],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              hintText: 'Search products',
              leading: const Icon(Icons.search),
              onSubmitted: (value) {
                _search = value.trim();
                _refresh();
              },
            ),
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_products.isEmpty) {
      if (_loading) return const Center(child: CircularProgressIndicator());
      if (_error != null) {
        return ErrorRetry(message: _error!, onRetry: _refresh);
      }
      return const Center(child: Text('No products found'));
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: GridView.builder(
        controller: _scroll,
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          childAspectRatio: 0.66,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _products.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= _products.length) {
            return const Center(child: CircularProgressIndicator());
          }
          return _ProductCard(product: _products[i]);
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          handle: product.handle,
          preview: product,
        ),
      )),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.expand(
                child: Hero(
                  tag: product.id,
                  child: ShopNetworkImage(product.featuredImage),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall),
          const SizedBox(height: 2),
          Text('From ${product.minPrice}', style: text.bodyMedium),
        ],
      ),
    );
  }
}
