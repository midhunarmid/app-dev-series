import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/auth/auth_repository.dart';
import 'package:orders_fire/cart/cart_store.dart';

void main() {
  late CartStore carts;
  final credential = GoogleAuthProvider.credential(idToken: 'google-token');

  setUp(() => carts = CartStore(FakeFirebaseFirestore()));

  test('a new visitor becomes a guest', () async {
    final repo = AuthRepository(MockFirebaseAuth(), carts);
    final user = await repo.ensureGuest();
    expect(user.isAnonymous, isTrue);
  });

  test('the warm-up: linking keeps the uid, so the cart stays', () async {
    await carts.add('guest-1', 'p_01', 6);
    final upgrade = AccountUpgrade(
      link: (_) async => MockUser(uid: 'guest-1', email: 'a@example.com'),
      signIn: (_) => fail('should link, not sign in'),
      carts: carts,
    );

    final user = await upgrade.run('guest-1', credential);

    expect(user.uid, 'guest-1');
    expect(await carts.load(user.uid), {'p_01': 6});
  });

  test('an existing account gets the guest cart merged in', () async {
    await carts.add('guest-1', 'p_01', 2);
    await carts.add('alice', 'p_03', 1);
    final upgrade = AccountUpgrade(
      link: (_) => throw FirebaseAuthException(
          code: 'credential-already-in-use', credential: credential),
      signIn: (_) async => MockUser(uid: 'alice', email: 'alice@example.com'),
      carts: carts,
    );

    final user = await upgrade.run('guest-1', credential);

    expect(user.uid, 'alice');
    expect(await carts.load('alice'), {'p_01': 2, 'p_03': 1});
  });

  test('other errors are not swallowed', () {
    final upgrade = AccountUpgrade(
      link: (_) => throw FirebaseAuthException(code: 'network-request-failed'),
      signIn: (_) => fail('no'),
      carts: carts,
    );
    expect(upgrade.run('guest-1', credential), throwsA(isA<FirebaseAuthException>()));
  });

  test('error codes become friendly messages', () {
    expect(messageFor(FirebaseAuthException(code: 'invalid-credential')),
        'That email and password don’t match.');
  });
}