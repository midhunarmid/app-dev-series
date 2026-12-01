import 'package:flutter/foundation.dart';

/// Auth state as a Listenable, so the router re-runs its redirect on every change
/// (session 23, "Auth state"). In a real app the session comes from an auth repository.
class AuthController extends ChangeNotifier {
  AuthController({bool loggedIn = false}) {
    _loggedIn = loggedIn;
  }

  bool _loggedIn = false;
  bool get isLoggedIn => _loggedIn;

  void logIn() {
    _loggedIn = true;
    notifyListeners();
  }

  void logOut() {
    _loggedIn = false;
    notifyListeners();
  }
}
