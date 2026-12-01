import 'package:flutter/material.dart';

import '../../model/order.dart';
import 'order_detail.dart';
import 'order_row.dart';

/// List-detail (session 21): two panes from 840 px, navigation below that.
/// The selected order lives HERE, above the layout decision, so resizing keeps it.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.orders, this.favourites = const {}, this.onToggleFavourite});
  final List<Order> orders;
  final Set<String> favourites;
  final ValueChanged<String>? onToggleFavourite;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String? selectedId;

  Order? get selected => widget.orders.where((o) => o.id == selectedId).firstOrNull;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder: the space THIS widget was given, not the whole window.
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 840;
      final list = OrderList(
        orders: widget.orders,
        favourites: widget.favourites,
        onToggleFavourite: widget.onToggleFavourite,
        selectedId: wide ? selectedId : null,
        onOpen: (order) {
          setState(() => selectedId = order.id);
          if (!wide) {
            Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => Scaffold(appBar: AppBar(title: Text(order.number)), body: OrderDetail(order: order)),
            ));
          }
        },
      );
      if (!wide) return list;
      return Row(children: [
        SizedBox(width: 360, child: list),
        const VerticalDivider(width: 1),
        Expanded(child: switch (selected) {
          final order? => OrderDetail(key: ValueKey(order.id), order: order),
          null => const PickAnOrder(),
        }),
      ]);
    });
  }
}

/// Doesn't know whether a tap navigates or selects: events up (session 13 and 21).
class OrderList extends StatelessWidget {
  const OrderList({
    super.key,
    required this.orders,
    required this.onOpen,
    this.selectedId,
    this.favourites = const {},
    this.onToggleFavourite,
  });

  final List<Order> orders;
  final ValueChanged<Order> onOpen;
  final String? selectedId;
  final Set<String> favourites;
  final ValueChanged<String>? onToggleFavourite;

  @override
  Widget build(BuildContext context) => ListView.separated(
        itemCount: orders.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) => OrderRow(
          key: ValueKey(orders[i].id),
          order: orders[i],
          selected: orders[i].id == selectedId,
          onTap: () => onOpen(orders[i]),
          trailing: onToggleFavourite == null
              ? null
              : FavouriteButton(
                  favourite: favourites.contains(orders[i].id),
                  onPressed: () => onToggleFavourite!(orders[i].id),
                ),
        ),
      );
}

/// State in, events out: the button doesn't own whether it's a favourite.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.favourite, required this.onPressed});
  final bool favourite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: favourite ? 'Remove from favourites' : 'Add to favourites',
        icon: Icon(favourite ? Icons.favorite : Icons.favorite_border),
      );
}