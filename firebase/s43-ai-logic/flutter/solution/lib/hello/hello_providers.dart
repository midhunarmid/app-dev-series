import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'hello_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final helloRepositoryProvider =
    Provider((ref) => HelloRepository(ref.watch(firestoreProvider)));

final latestHellosProvider = StreamProvider.autoDispose<List<String>>(
    (ref) => ref.watch(helloRepositoryProvider).latest());