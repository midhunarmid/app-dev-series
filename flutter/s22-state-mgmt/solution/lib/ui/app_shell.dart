import 'package:flutter/material.dart';

import 'window_size.dart';

class Destination {
  const Destination(this.label, this.icon, this.page);
  final String label;
  final IconData icon;
  final Widget page;
}

/// Adaptive navigation (session 21): a bottom bar when compact, a rail otherwise,
/// extended on large windows. One list of destinations, one selected index.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.destinations});
  final List<Destination> destinations;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;

  void onSelect(int i) => setState(() => selected = i);

  @override
  Widget build(BuildContext context) {
    final size = context.windowSize;
    final page = widget.destinations[selected].page;
    final title = Text(widget.destinations[selected].label);

    if (size == WindowSize.compact) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: page,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: onSelect,
          destinations: [
            for (final d in widget.destinations) NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: title),
      body: Row(children: [
        NavigationRail(
          selectedIndex: selected,
          onDestinationSelected: onSelect,
          extended: size == WindowSize.large,
          labelType: size == WindowSize.large ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          destinations: [
            for (final d in widget.destinations)
              NavigationRailDestination(icon: Icon(d.icon), label: Text(d.label)),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: page),
      ]),
    );
  }
}
