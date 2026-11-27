import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/product_list_screen.dart';
import 'shopify/storefront_client.dart';
import 'state/cart_model.dart';

void main() {
  final client = StorefrontClient();
  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: client),
        ChangeNotifierProvider(create: (_) => CartModel(client)..restore()),
      ],
      child: const ShopApp(),
    ),
  );
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF008060)),
        useMaterial3: true,
      ),
      home: const ProductListScreen(),
    );
  }
}
