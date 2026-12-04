import 'package:firebase_auth/firebase_auth.dart';

import '../cart/cart_store.dart';

/// Everything the app knows about signing in (session 33).
class AuthRepository {
  AuthRepository(this._auth, this._carts);
  final FirebaseAuth _auth;
  final CartStore _carts;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Guests first: everyone can shop before they commit.
  Future<User> ensureGuest() async =>
      _auth.currentUser ?? (await _auth.signInAnonymously()).user!;

  Future<User> signIn(String email, String password) async => (await _auth
          .signInWithEmailAndPassword(email: email.trim(), password: password))
      .user!;

  Future<User> signUp(String email, String password) async {
    final credential = EmailAuthProvider.credential(email: email.trim(), password: password);
    final user = await upgrade(credential); // a guest becomes a user, same uid
    await user.sendEmailVerification();
    return user;
  }

  /// The warm-up fix: link, don't replace.
  Future<User> upgrade(AuthCredential credential) async {
    final guest = _auth.currentUser;
    if (guest == null || !guest.isAnonymous) {
      return (await _auth.signInWithCredential(credential)).user!;
    }
    return AccountUpgrade(
      link: (c) async => (await guest.linkWithCredential(c)).user!,
      signIn: (c) async => (await _auth.signInWithCredential(c)).user!,
      carts: _carts,
    ).run(guest.uid, credential);
  }

  /// Session 33: stop listeners and clear local data before this.
  Future<void> signOut() => _auth.signOut();

  /// Returns false if Firebase wants a recent sign-in first.
  Future<bool> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') return false;
      rethrow;
    }
  }
}

/// Upgrading a guest, with the Firebase calls passed in, so the logic is testable.
class AccountUpgrade {
  AccountUpgrade({required this.link, required this.signIn, required this.carts});
  final Future<User> Function(AuthCredential) link;
  final Future<User> Function(AuthCredential) signIn;
  final CartStore carts;

  Future<User> run(String guestUid, AuthCredential credential) async {
    try {
      return await link(credential); // same uid, data kept
    } on FirebaseAuthException catch (e) {
      if (e.code != 'credential-already-in-use' && e.code != 'email-already-in-use') rethrow;
      // They already have an account. Carry the guest's cart across.
      final cart = await carts.load(guestUid); // read first, while we're still the guest
      final user = await signIn(e.credential ?? credential);
      await carts.mergeInto(user.uid, cart);
      return user;
    }
  }
}

/// Turn error codes into messages people understand. Match codes, never text.
String messageFor(FirebaseAuthException e) => switch (e.code) {
      'invalid-credential' => 'That email and password don’t match.',
      'email-already-in-use' => 'There’s already an account with that email.',
      'weak-password' => 'Choose a longer password.',
      'too-many-requests' => 'Too many attempts. Try again in a few minutes.',
      'network-request-failed' => 'You’re offline. Check your connection.',
      _ => 'Something went wrong. Please try again.',
    };