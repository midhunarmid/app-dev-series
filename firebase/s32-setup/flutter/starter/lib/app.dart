import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'hello/hello_providers.dart';
import 'hello/hello_repository.dart';

class OrdersApp extends StatelessWidget {
  const OrdersApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Orders',
        theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
        home: const HelloScreen(),
      );
}

class HelloScreen extends ConsumerStatefulWidget {
  const HelloScreen({super.key});

  @override
  ConsumerState<HelloScreen> createState() => _HelloScreenState();
}

class _HelloScreenState extends ConsumerState<HelloScreen> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _error = HelloRepository.validate(_text.text));
    if (_error != null) return;
    await ref.read(helloRepositoryProvider).sayHello(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final latest = ref.watch(latestHellosProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hello, Firebase')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _text,
            decoration: InputDecoration(labelText: 'Message', errorText: _error),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _send, child: const Text('Write to Firestore')),
          const SizedBox(height: 24),
          Text('Latest (in memory until you add Firestore):', style: Theme.of(context).textTheme.titleSmall),
          ...latest.when(
            data: (items) => [for (final m in items) ListTile(title: Text(m))],
            loading: () => [const LinearProgressIndicator()],
            error: (e, _) => [Text('Error: $e')],
          ),
        ],
      ),
    );
  }
}