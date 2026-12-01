import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'window_size.dart';

const _tabs = [
  (label: 'Orders', icon: Icons.receipt_long_outlined),
  (label: 'Profile', icon: Icons.person_outline),
];

/// The adaptive shell from session 21, now driven by go_router's StatefulNavigationShell:
/// per-tab stacks, deep links and web URLs, with a bar or a rail.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  /// Tapping the current tab again goes back to its root.
  void _onSelect(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final size = context.windowSize;
    if (size == WindowSize.compact) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _onSelect,
          destinations: [for (final t in _tabs) NavigationDestination(icon: Icon(t.icon), label: t.label)],
        ),
      );
    }
    return Scaffold(
      body: Row(children: [
        NavigationRail(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _onSelect,
          extended: size == WindowSize.large,
          labelType: size == WindowSize.large ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          destinations: [
            for (final t in _tabs) NavigationRailDestination(icon: Icon(t.icon), label: Text(t.label)),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: shell),
      ]),
    );
  }
}
