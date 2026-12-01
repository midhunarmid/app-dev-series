import 'dart:async';

import 'package:flutter/material.dart';

/// Session 20 warm-up: "Our product list stutters on scroll since we added a sale countdown."
///
/// Exercise:
///  1. Run in profile mode (flutter run --profile) and open DevTools. Watch rebuild counts.
///  2. Push state down: extract the countdown into its own StatefulWidget.
///  3. Stop formatting prices inside build().
///  4. Use ListView.builder, keys, and const where the linter suggests.
///  5. Put a ListView directly inside a Column (no Expanded), read the error, fix it.
/// The test in test/widget_test.dart fails until rows stop rebuilding every second.
void main() => runApp(const JankApp());

class JankApp extends StatelessWidget {
  const JankApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: ThemeData(colorSchemeSeed: const Color(0xFFFF5A1F)),
        home: ShopScreen(products: Product.samples(300)),
      );
}

class Product {
  Product(this.id, this.name, this.priceMinor);
  final String id;
  final String name;
  final int priceMinor;

  static List<Product> samples(int n) =>
      List.generate(n, (i) => Product('$i', 'Product #$i', 999 + i * 137));
}

/// Deliberately slow.
String formatPrice(int minor) {
  var s = '';
  for (var i = 0; i < 2000; i++) {
    s = '₹ ${(minor / 100).toStringAsFixed(2)}';
  }
  return s;
}

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.products});
  final List<Product> products;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final endsAt = DateTime.now().add(const Duration(hours: 2));
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // Rebuilds the WHOLE screen, including every visible row, once a second.
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = endsAt.difference(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text('Shop')),
      body: Column(children: [
        Container(
          width: double.infinity,
          color: Theme.of(context).colorScheme.primaryContainer,
          padding: EdgeInsets.all(12),
          child: Text('Sale ends in ${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}'),
        ),
        Expanded(
          child: ListView(children: [
            for (final p in widget.products) ProductRow(product: p),
          ]),
        ),
      ]),
    );
  }
}

class ProductRow extends StatelessWidget {
  const ProductRow({super.key, required this.product});
  final Product product;

  static int builds = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return ListTile(
      leading: Icon(Icons.local_cafe_outlined),
      title: Text(product.name),
      trailing: Text(formatPrice(product.priceMinor)), // expensive, every build
    );
  }
}
