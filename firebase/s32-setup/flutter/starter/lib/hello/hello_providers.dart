import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'hello_repository.dart';

// TODO: a firestoreProvider, and HelloRepository(ref.watch(firestoreProvider))
final helloRepositoryProvider = Provider((ref) => HelloRepository());

final latestHellosProvider = StreamProvider.autoDispose<List<String>>(
    (ref) => ref.watch(helloRepositoryProvider).latest());
