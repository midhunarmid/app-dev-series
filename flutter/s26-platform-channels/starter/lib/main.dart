import 'package:flutter/material.dart';

import 'battery.dart';

void main() => runApp(const MaterialApp(home: BatteryScreen()));

class BatteryScreen extends StatefulWidget {
  const BatteryScreen({super.key, this.battery = const Battery()});
  final Battery battery;

  @override
  State<BatteryScreen> createState() => _BatteryScreenState();
}

class _BatteryScreenState extends State<BatteryScreen> {
  int? level;

  Future<void> refresh() async {
    final l = await widget.battery.level();
    if (!mounted) return; // the widget may be gone after an await (session 19)
    setState(() => level = l);
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Battery bridge')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, spacing: 16, children: [
            Text(level == null ? 'Level unknown' : 'Battery: $level%',
                style: Theme.of(context).textTheme.headlineMedium),
            // StreamBuilder manages the subscription: cancelled when this widget goes away.
            StreamBuilder<bool>(
              stream: widget.battery.isCharging,
              builder: (_, snap) => Text(switch (snap) {
                AsyncSnapshot(hasError: true) => 'Charging status unavailable',
                AsyncSnapshot(:final data?) => data ? 'Charging' : 'On battery',
                _ => 'Waiting for charging status…',
              }),
            ),
            FilledButton(onPressed: refresh, child: const Text('Refresh level')),
          ]),
        ),
      );
}
