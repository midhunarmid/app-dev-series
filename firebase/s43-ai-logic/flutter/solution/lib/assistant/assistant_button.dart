import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../flags/flag_providers.dart';
import '../orders/order.dart';
import '../telemetry/error_reporter.dart';
import 'order_assistant.dart';

final assistantProvider = Provider((ref) => OrderAssistant(
      GeminiAssistantModel(ref.watch(featureFlagsProvider).assistantModel),
      CrashlyticsReporter(FirebaseCrashlytics.instance),
    ));

/// Off by default; a kill switch away from disappearing (sessions 41 and 43).
final assistantEnabledProvider =
    StreamProvider<bool>((ref) => ref.watch(featureFlagsProvider).watchAssistantEnabled());

class AskAboutOrderButton extends ConsumerWidget {
  const AskAboutOrderButton({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(assistantEnabledProvider).value ?? false)) return const SizedBox.shrink();
    return TextButton.icon(
      icon: const Icon(Icons.auto_awesome),
      label: const Text('Ask about this order'),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) => _AskDialog(order: order),
      ),
    );
  }
}

class _AskDialog extends ConsumerStatefulWidget {
  const _AskDialog({required this.order});
  final Order order;

  @override
  ConsumerState<_AskDialog> createState() => _AskDialogState();
}

class _AskDialogState extends ConsumerState<_AskDialog> {
  final _question = TextEditingController(text: 'Where is my order?');
  AssistantReply? _reply;
  bool _busy = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    setState(() => _busy = true);
    final reply = await ref.read(assistantProvider).ask(widget.order, _question.text);
    if (!mounted) return;
    setState(() {
      _reply = reply;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Order assistant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(controller: _question, maxLength: 200),
            if (_busy) const LinearProgressIndicator(),
            if (_reply != null) ...[
              Text(_reply!.answer),
              const SizedBox(height: 8),
              // Label it, and show the source (session 43).
              Text('AI-generated, based on order ${widget.order.number}.',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
        actions: [
          if (_reply?.needsSupport ?? false)
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Contact support')),
          FilledButton(onPressed: _busy ? null : _ask, child: const Text('Ask')),
        ],
      );
}
