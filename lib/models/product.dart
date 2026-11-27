import 'money.dart';

List<Map<String, dynamic>> _nodes(dynamic connection) =>
    ((connection?['edges'] as List?) ?? const [])
        .map((e) => (e as Map)['node'] as Map<String, dynamic>)
        .toList();

class ProductOption {
  const ProductOption(this.name, this.values);
  final String name;
  final List<String> values;
}

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.title,
    required this.availableForSale,
    required this.price,
    this.compareAtPrice,
    required this.selectedOptions,
    this.image,
  });

  final String id;
  final String title;
  final bool availableForSale;
  final Money price;
  final Money? compareAtPrice;
  final Map<String, String> selectedOptions;
  final ShopImage? image;

  factory ProductVariant.fromJson(Map<String, dynamic> j) => ProductVariant(
        id: j['id'] as String,
        title: j['title'] as String,
        availableForSale: j['availableForSale'] as bool? ?? false,
        price: Money.fromJson(j['price'] as Map<String, dynamic>),
        compareAtPrice: Money.maybe(j['compareAtPrice']),
        selectedOptions: {
          for (final o in (j['selectedOptions'] as List? ?? const []))
            (o as Map)['name'] as String: o['value'] as String,
        },
        image: ShopImage.maybe(j['image']),
      );
}

class Product {
  const Product({
    required this.id,
    required this.handle,
    required this.title,
    required this.minPrice,
    this.featuredImage,
    this.description = '',
    this.images = const [],
    this.options = const [],
    this.variants = const [],
  });

  final String id;
  final String handle;
  final String title;
  final Money minPrice;
  final ShopImage? featuredImage;
  final String description;
  final List<ShopImage> images;
  final List<ProductOption> options;
  final List<ProductVariant> variants;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        handle: j['handle'] as String,
        title: j['title'] as String,
        minPrice: Money.fromJson(
            j['priceRange']['minVariantPrice'] as Map<String, dynamic>),
        featuredImage: ShopImage.maybe(j['featuredImage']),
        description: j['description'] as String? ?? '',
        images: _nodes(j['images']).map((n) => ShopImage.maybe(n)!).toList(),
        options: ((j['options'] as List?) ?? const [])
            .map((o) => ProductOption(
                  (o as Map)['name'] as String,
                  (o['values'] as List).cast<String>(),
                ))
            .toList(),
        variants: _nodes(j['variants']).map(ProductVariant.fromJson).toList(),
      );
}

class ProductPage {
  const ProductPage(this.products, this.hasNextPage, this.endCursor);
  final List<Product> products;
  final bool hasNextPage;
  final String? endCursor;

  factory ProductPage.fromJson(Map<String, dynamic> j) => ProductPage(
        _nodes(j).map(Product.fromJson).toList(),
        j['pageInfo']['hasNextPage'] as bool,
        j['pageInfo']['endCursor'] as String?,
      );
}
