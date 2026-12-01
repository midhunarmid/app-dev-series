import 'package:flutter/material.dart';

import 'signup_controller.dart';
import 'signup_validator.dart';

/// Session 3, refactored: the widget only renders state and forwards events.
/// Names explain themselves; rules, networking and analytics live elsewhere.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.api, this.analytics});
  final AccountsApi? api;
  final Analytics? analytics;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _acceptedTerms = false;

  late final SignupController _controller = SignupController(
    api: widget.api ?? FakeDelayAccountsApi(),
    analytics: widget.analytics ?? DebugAnalytics(),
  )..addListener(_onChanged);

  void _onChanged() {
    final name = _controller.welcomedName;
    if (name != null && mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => WelcomeScreen(name: name)));
    } else {
      setState(() {});
    }
  }

  void _submit() => _controller.submit(SignupForm(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        acceptedTerms: _acceptedTerms,
      ));

  @override
  void dispose() {
    _controller.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errors = _controller.errors;
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LabeledField(controller: _name, label: 'Name', error: errors.name),
          LabeledField(controller: _email, label: 'Email', error: errors.email, keyboard: TextInputType.emailAddress),
          LabeledField(controller: _password, label: 'Password', error: errors.password, obscure: true),
          TermsCheckbox(value: _acceptedTerms, onChanged: (v) => setState(() => _acceptedTerms = v)),
          if (_controller.formError case final message?) FormErrorText(message),
          SubmitButton(busy: _controller.submitting, onPressed: _submit),
        ],
      ),
    );
  }
}

class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.controller,
    required this.label,
    this.error,
    this.obscure = false,
    this.keyboard,
  });

  final TextEditingController controller;
  final String label;
  final String? error;
  final bool obscure;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          decoration: InputDecoration(labelText: label, errorText: error),
        ),
      );
}

class TermsCheckbox extends StatelessWidget {
  const TermsCheckbox({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        title: const Text('I accept the terms'),
        controlAffinity: ListTileControlAffinity.leading,
      );
}

class FormErrorText extends StatelessWidget {
  const FormErrorText(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      );
}

class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, required this.busy, required this.onPressed});
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : const Text('Create account'),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Welcome, $name!')));
}
