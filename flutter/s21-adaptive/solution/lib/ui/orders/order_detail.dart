import 'package:flutter/material.dart';

import '../../model/order.dart';

/// Readable width, safe areas, directional padding, no fixed heights (session 21, "Polish").
class OrderDetail extends StatelessWidget {
  const OrderDetail({super.key, required this.order, this.actions = const []});

  final Order order;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 32),
            children: [
              Text(order.title, style: text.headlineSmall),
              const SizedBox(height: 8),
              Text(order.number, style: text.bodyMedium),
              const SizedBox(height: 16),
              _Fact('Status', order.status.name),
              _Fact('Placed', order.placedLabel),
              _Fact('Total', order.total.format()),
              if (order.note case final note?) _Fact('Note', note),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(width: 96, child: Text(label, style: Theme.of(context).textTheme.labelLarge)),
          Expanded(child: Text(value)),
        ]),
      );
}

/// Shown in the right pane before anything is selected.
class PickAnOrder extends StatelessWidget {
  const PickAnOrder({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: Text('Pick an order to see its details'));
}
