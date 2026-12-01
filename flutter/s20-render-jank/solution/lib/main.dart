import 'dart:async';

import 'package:flutter/material.dart';

/// Session 20 warm-up, FIXED: "Our product list stutters since we added a sale countdown."
///
/// What changed from the starter:
///  1. The countdown is its own StatefulWidget, so its setState rebuilds only itself.
///  2. Prices are formatted once, not on every build.
///  3. ListView.builder with keys, and const where possible.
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
  Product(this.id, this.name, int priceMinor) : priceLabel = formatPrice(priceMinor);

  final String id;
  final String name;

  /// Formatted ONCE, when the product is created. Never inside build().
  final String priceLabel;

  static List<Product> samples(int n) =>
      List.generate(n, (i) => Product('$i', 'Product #$i', 999 + i * 137));
}

/// Deliberately slow, to make the cost of calling it in build() visible.
String formatPrice(int minor) {
  var s = '';
  for (var i = 0; i < 2000; i++) {
    s = '₹ ${(minor / 100).toStringAsFixed(2)}';
  }
  return s;
}

/// Stateless: nothing here changes every second any more.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key, required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Shop')),
        body: Column(children: [
          SaleCountdown(endsAt: DateTime.now().add(const Duration(hours: 2))),
          Expanded(child: ProductList(products: products)),
        ]),
      );
}

/// The only widget that rebuilds every second (session 20, "Push state down").
class SaleCountdown extends StatefulWidget {
  const SaleCountdown({super.key, required this.endsAt});
  final DateTime endsAt;

  @override
  State<SaleCountdown> createState() => _SaleCountdownState();
}

class _SaleCountdownState extends State<SaleCountdown> {
  late final Timer _timer; // set once, in initState: a legitimate use of late

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel(); // always clean up timers
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.endsAt.difference(DateTime.now());
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.primaryContainer,
      padding: const EdgeInsets.all(12),
      child: Text('Sale ends in ${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}'),
    );
  }
}

class ProductList extends StatelessWidget {
  const ProductList({super.key, required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context) => ListView.builder(
        itemCount: products.length,
        itemExtent: 64, // same height rows: cheaper layout and scrolling
        itemBuilder: (_, i) => ProductRow(key: ValueKey(products[i].id), product: products[i]),
      );
}

class ProductRow extends StatelessWidget {
  const ProductRow({super.key, required this.product});
  final Product product;

  /// Counts builds, so the test can prove rows don't rebuild every second.
  static int builds = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return ListTile(
      leading: const Icon(Icons.local_cafe_outlined),
      title: Text(product.name),
      trailing: Text(product.priceLabel),
    );
  }
}
