import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../orders/order.dart';
import '../orders/orders_providers.dart';
import 'photo_service.dart';

/// Thumbnails of an order's photos, and an "Add photo" button with progress.
class PhotoStrip extends ConsumerStatefulWidget {
  const PhotoStrip({super.key, required this.order});
  final Order order;

  @override
  ConsumerState<PhotoStrip> createState() => _PhotoStripState();
}

class _PhotoStripState extends ConsumerState<PhotoStrip> {
  double? _progress;

  Future<void> _add() async {
    final file = await PhotoService.pick();
    if (file == null) return;
    final service = ref.read(photoServiceProvider);
    await for (final state in service.addPhoto(widget.order.ownerId, widget.order.id, file)) {
      if (!mounted) return;
      setState(() => _progress = state is Uploading ? state.fraction : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(photoServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 96,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final path in widget.order.photoPaths)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: FutureBuilder(
                    future: service.bytes(path),
                    builder: (_, snap) => snap.data == null
                        ? const SizedBox(width: 88, child: Center(child: CircularProgressIndicator()))
                        : Image.memory(snap.data!, width: 88, height: 88, cacheWidth: 176, fit: BoxFit.cover),
                  ),
                ),
            ],
          ),
        ),
        if (_progress != null) LinearProgressIndicator(value: _progress),
        TextButton.icon(
          onPressed: _progress == null && widget.order.photoPaths.length < 10 ? _add : null,
          icon: const Icon(Icons.add_a_photo),
          label: const Text('Add photo'),
        ),
      ],
    );
  }
}
