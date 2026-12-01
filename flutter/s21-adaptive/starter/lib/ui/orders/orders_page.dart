import 'package:flutter/material.dart';

import '../../model/order.dart';
import 'order_detail.dart';
import 'order_row.dart';

/// List-detail (session 21): two panes from 840 px, navigation below that.
/// The selected order lives HERE, above the layout decision, so resizing keeps it.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.orders});
  final List<Order> orders;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  // TODO(3): list-detail. From 840 px wide (use LayoutBuilder), show the list in a 360 px pane
  // and the selected order (or PickAnOrder) on the right. Below that, keep pushing a page.
  // Keep the selected id here, above the layout decision, so resizing doesn't lose it.

  @override
  Widget build(BuildContext context) => OrderList(
        orders: widget.orders,
        onOpen: (order) => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => Scaffold(appBar: AppBar(title: Text(order.number)), body: OrderDetail(order: order)),
        )),
      );
}
/// Doesn't know whether a tap navigates or selects: events up (session 13 and 21).
class OrderList extends StatelessWidget {
  const OrderList({super.key, required this.orders, required this.onOpen, this.selectedId});

  final List<Order> orders;
  final ValueChanged<Order> onOpen;
  final String? selectedId;

  @override
  Widget build(BuildContext context) => ListView.separated(
        itemCount: orders.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) => OrderRow(
          key: ValueKey(orders[i].id),
          order: orders[i],
          selected: orders[i].id == selectedId,
          onTap: () => onOpen(orders[i]),
        ),
      );
}
