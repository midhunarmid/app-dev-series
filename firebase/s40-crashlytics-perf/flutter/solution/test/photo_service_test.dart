import 'dart:io';
import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/photos/photo_service.dart';

class FakeUploader implements PhotoUploader {
  final uploaded = <String>[];

  @override
  Stream<UploadState> upload(String path, File file) async* {
    yield const Uploading(0.5);
    uploaded.add(path);
    yield Uploaded(path);
  }

  @override
  Future<Uint8List?> download(String path, {int maxBytes = 0}) async => Uint8List(3);
}

void main() {
  setUpAll(FakeFirebaseFirestore.new);

  test('paths put the owner and the order in the path', () {
    expect(PhotoService.pathFor('alice', 'o1', 'p1'), 'users/alice/orders/o1/p1.jpg');
  });

  test('upload first, then link the path to the order', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('orders/o1').set({'ownerId': 'alice', 'photoPaths': <String>[]});
    final uploader = FakeUploader();
    final service = PhotoService(db, uploader);

    final states = await service.addPhoto('alice', 'o1', File('photo.jpg')).toList();

    expect(states.first, isA<Uploading>());
    expect(states.last, isA<Uploaded>());
    final paths = (await db.doc('orders/o1').get()).data()!['photoPaths'] as List;
    expect(paths, [uploader.uploaded.single]);
    expect(paths.single, startsWith('users/alice/orders/o1/'));
  });

  test('downloads are cached by path', () async {
    final service = PhotoService(FakeFirebaseFirestore(), FakeUploader());
    final a = service.bytes('users/alice/orders/o1/p1.jpg');
    final b = service.bytes('users/alice/orders/o1/p1.jpg');
    expect(identical(a, b), isTrue);
  });
}
