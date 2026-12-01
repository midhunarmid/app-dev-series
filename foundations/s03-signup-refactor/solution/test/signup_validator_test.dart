import 'package:flutter_test/flutter_test.dart';
import 'package:signup_refactor/signup_controller.dart';
import 'package:signup_refactor/signup_validator.dart';

class FakeApi implements AccountsApi {
  FakeApi({this.accept = true});
  final bool accept;
  @override
  Future<bool> createAccount({required String name, required String email, required String password}) async => accept;
}

class FakeAnalytics implements Analytics {
  final events = <String>[];
  @override
  void track(String event) => events.add(event);
}

void main() {
  const v = SignupValidator();

  group('SignupValidator: pure rules, no widgets', () {
    test('names', () {
      expect(v.nameError(''), 'Enter your name');
      expect(v.nameError(' A '), 'Name is too short');
      expect(v.nameError('Asha'), isNull);
    });

    test('passwords', () {
      expect(v.passwordError('short1A'), 'At least 8 characters');
      expect(v.passwordError('longenough'), 'Include a number');
      expect(v.passwordError('longenough1'), 'Include a capital letter');
      expect(v.passwordError('Longenough1'), isNull);
    });
  });

  group('SignupController: logic without pumping a widget', () {
    const good = SignupForm(name: 'Asha', email: 'asha@example.com', password: 'Secret123', acceptedTerms: true);

    test('a taken email sets a form error and tracks it', () async {
      final analytics = FakeAnalytics();
      final c = SignupController(api: FakeApi(accept: false), analytics: analytics);
      await c.submit(good);
      expect(c.formError, 'That email already has an account');
      expect(analytics.events, ['signup_email_taken']);
    });

    test('success welcomes the user by name', () async {
      final c = SignupController(api: FakeApi(), analytics: FakeAnalytics());
      await c.submit(good);
      expect(c.welcomedName, 'Asha');
    });
  });
}
