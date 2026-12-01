import 'package:flutter/foundation.dart';

import 'signup_validator.dart';

/// Depend on what you need, not how it's built (session 3, "D: dependency inversion").
abstract interface class AccountsApi {
  /// Returns false if the email already has an account.
  Future<bool> createAccount({required String name, required String email, required String password});
}

abstract interface class Analytics {
  void track(String event);
}

/// The pretend backend, kept out of the widget.
class FakeDelayAccountsApi implements AccountsApi {
  @override
  Future<bool> createAccount({required String name, required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return email.trim().toLowerCase() != 'taken@example.com';
  }
}

class DebugAnalytics implements Analytics {
  @override
  void track(String event) => debugPrint('analytics: $event');
}

/// The screen's logic, testable without pumping a widget.
class SignupController extends ChangeNotifier {
  SignupController({
    required AccountsApi api,
    required Analytics analytics,
    SignupValidator validator = const SignupValidator(),
  })  : _api = api,
        _analytics = analytics,
        _validator = validator;

  final AccountsApi _api;
  final Analytics _analytics;
  final SignupValidator _validator;

  SignupErrors errors = const SignupErrors();
  String? formError;
  bool submitting = false;
  String? welcomedName;

  Future<void> submit(SignupForm form) async {
    errors = _validator.validate(form);
    formError = errors.terms;
    if (!errors.isValid) {
      _analytics.track('signup_validation_failed');
      notifyListeners();
      return;
    }
    submitting = true;
    notifyListeners();

    final created = await _api.createAccount(name: form.name.trim(), email: form.email.trim(), password: form.password);
    submitting = false;
    if (created) {
      _analytics.track('signup_success');
      welcomedName = form.name.trim();
    } else {
      _analytics.track('signup_email_taken');
      formError = 'That email already has an account';
    }
    notifyListeners();
  }
}
