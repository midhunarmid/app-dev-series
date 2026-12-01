/// Pure rules, no Flutter: unit-testable in milliseconds (session 3, "S: one reason to change").
class SignupForm {
  const SignupForm({required this.name, required this.email, required this.password, required this.acceptedTerms});
  final String name;
  final String email;
  final String password;
  final bool acceptedTerms;
}

class SignupErrors {
  const SignupErrors({this.name, this.email, this.password, this.terms});
  final String? name;
  final String? email;
  final String? password;
  final String? terms;

  bool get isValid => name == null && email == null && password == null && terms == null;
}

class SignupValidator {
  const SignupValidator();

  SignupErrors validate(SignupForm f) => SignupErrors(
        name: nameError(f.name),
        email: emailError(f.email),
        password: passwordError(f.password),
        terms: f.acceptedTerms ? null : 'Please accept the terms',
      );

  String? nameError(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return 'Enter your name';
    if (name.length < 2) return 'Name is too short';
    return null;
  }

  String? emailError(String raw) {
    final email = raw.trim();
    final looksValid = email.contains('@') && email.contains('.') && !email.startsWith('@');
    return looksValid ? null : 'Enter a valid email';
  }

  String? passwordError(String password) {
    if (password.length < 8) return 'At least 8 characters';
    if (!password.contains(RegExp(r'[0-9]'))) return 'Include a number';
    if (password.toLowerCase() == password) return 'Include a capital letter';
    return null;
  }
}
