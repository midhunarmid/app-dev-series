import 'package:flutter/material.dart';

class Destination {
  const Destination(this.label, this.icon, this.page);
  final String label;
  final IconData icon;
  final Widget page;
}

/// TODO(2): make this adaptive. Today it's a phone layout everywhere, so on a tablet the
/// bottom bar's icons sit a foot apart. Use a NavigationBar when compact, a NavigationRail
/// otherwise (extended when large). Keep ONE selected index so resizing keeps your place.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.destinations});
  final List<Destination> destinations;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.destinations[selected].label)),
        body: widget.destinations[selected].page,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (i) => setState(() => selected = i),
          destinations: [
            for (final d in widget.destinations) NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
}