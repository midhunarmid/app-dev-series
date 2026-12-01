import 'package:flutter/material.dart';

import '../../model/order.dart';

/// Fixed ends, flexible middle (session 21, "Rows in practice").
class OrderRow extends StatelessWidget {
  const OrderRow({super.key, required this.order, this.selected = false, this.onTap, this.trailing});

  final Order order;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? theme.colorScheme.secondaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              CircleAvatar(child: Text(order.status.name[0].toUpperCase())),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${order.number} · ${order.placedLabel}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Text(order.total.format(), style: theme.textTheme.titleSmall),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
