class Money {
  const Money(this.amount, this.currencyCode);

  final double amount;
  final String currencyCode;

  factory Money.fromJson(Map<String, dynamic> json) => Money(
        double.parse(json['amount'].toString()),
        json['currencyCode'] as String,
      );

  static Money? maybe(dynamic json) =>
      json == null ? null : Money.fromJson(json as Map<String, dynamic>);

  static const _symbols = {'USD': r'$', 'CAD': r'CA$', 'GBP': '£', 'EUR': '€'};

  @override
  String toString() {
    final symbol = _symbols[currencyCode];
    final value = amount.toStringAsFixed(2);
    return symbol != null ? '$symbol$value' : '$value $currencyCode';
  }
}

class ShopImage {
  const ShopImage(this.url, this.altText);
  final String url;
  final String? altText;

  static ShopImage? maybe(dynamic json) => json == null
      ? null
      : ShopImage(json['url'] as String, json['altText'] as String?);
}
