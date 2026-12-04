import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cart/cart_store.dart';
import '../hello/hello_providers.dart';
import 'auth_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final cartStoreProvider = Provider((ref) => CartStore(ref.watch(firestoreProvider)));

final authRepositoryProvider = Provider(
    (ref) => AuthRepository(ref.watch(firebaseAuthProvider), ref.watch(cartStoreProvider)));

final currentUserProvider = StreamProvider<User?>(
    (ref) => ref.watch(authRepositoryProvider).authStateChanges());