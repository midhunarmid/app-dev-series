import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Upload progress, from 0 to 1, then done with the stored path.
sealed class UploadState {
  const UploadState();
}

class Uploading extends UploadState {
  const Uploading(this.fraction);
  final double fraction;
}

class Uploaded extends UploadState {
  const Uploaded(this.path);
  final String path;
}

/// The one Storage call we need, behind an interface so tests can fake it.
abstract interface class PhotoUploader {
  Stream<UploadState> upload(String path, File file);
  Future<Uint8List?> download(String path, {int maxBytes});
}

class FirebasePhotoUploader implements PhotoUploader {
  FirebasePhotoUploader(this._storage);
  final FirebaseStorage _storage;

  @override
  Stream<UploadState> upload(String path, File file) async* {
    final ref = _storage.ref(path);
    final task = ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    await for (final s in task.snapshotEvents) {
      if (s.state == TaskState.success) {
        yield Uploaded(ref.fullPath);
        return;
      }
      if (s.totalBytes > 0) yield Uploading(s.bytesTransferred / s.totalBytes);
    }
  }

  /// Private photos: rules are checked on every download (session 37).
  @override
  Future<Uint8List?> download(String path, {int maxBytes = 2 * 1024 * 1024}) =>
      _storage.ref(path).getData(maxBytes);
}

/// Order photos (session 37): shrink, upload, then link. Upload first, then link.
class PhotoService {
  PhotoService(this._db, this._uploader);
  final FirebaseFirestore _db;
  final PhotoUploader _uploader;
  final _cache = <String, Future<Uint8List?>>{};

  /// The owner is in the path, so rules check it without a database read.
  static String pathFor(String uid, String orderId, String photoId) =>
      'users/$uid/orders/$orderId/$photoId.jpg';

  /// Shrinks at pick time: 1600 px, JPEG quality 80. Also converts HEIC and drops GPS.
  static Future<File?> pick() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    return picked == null ? null : File(picked.path);
  }

  /// Uploads, then adds the path to the order. Progress comes through the stream.
  Stream<UploadState> addPhoto(String uid, String orderId, File file) async* {
    final photoId = _db.collection('orders').doc().id; // random: never overwrite
    await for (final state in _uploader.upload(pathFor(uid, orderId, photoId), file)) {
      if (state is Uploaded) await link(orderId, state.path);
      yield state;
    }
  }

  /// arrayUnion: no read first. The rules let owners add, never remove.
  Future<void> link(String orderId, String path) => _db.doc('orders/$orderId').update({
        'photoPaths': FieldValue.arrayUnion([path]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Cached, so a list doesn't download again on every scroll.
  Future<Uint8List?> bytes(String path) => _cache.putIfAbsent(path, () => _uploader.download(path));
}
