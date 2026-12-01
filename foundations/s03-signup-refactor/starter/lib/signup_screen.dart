// Session 3 exercise: the "sample signup screen".
// One widget does everything: validation, networking, analytics, navigation and UI.
// Refactor it in small, safe steps (session 3, "Refactor in small steps"):
//   1. Name things so they explain themselves.
//   2. Extract pure validation into a class you can unit-test.
//   3. Move the "submit" logic out of the widget, behind an interface you can fake.
//   4. Split the giant build method into small widget classes.
// Keep the existing widget test passing after every step.
import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final c1 = TextEditingController();
  final c2 = TextEditingController();
  final c3 = TextEditingController();
  bool b = false;
  bool l = false;
  String? e1;
  String? e2;
  String? e3;
  String? err;
  int tries = 0;

  void go() async {
    // validate everything, here, inline
    e1 = null;
    e2 = null;
    e3 = null;
    if (c1.text.trim().isEmpty) {
      e1 = 'Enter your name';
    } else if (c1.text.trim().length < 2) {
      e1 = 'Name is too short';
    }
    if (!c2.text.contains('@') || !c2.text.contains('.') || c2.text.startsWith('@')) {
      e2 = 'Enter a valid email';
    }
    if (c3.text.length < 8) {
      e3 = 'At least 8 characters';
    } else if (!c3.text.contains(RegExp(r'[0-9]'))) {
      e3 = 'Include a number';
    } else if (c3.text.toLowerCase() == c3.text) {
      e3 = 'Include a capital letter';
    }
    if (!b) {
      err = 'Please accept the terms';
    } else {
      err = null;
    }
    setState(() {});
    if (e1 != null || e2 != null || e3 != null || !b) {
      debugPrint('analytics: signup_validation_failed');
      return;
    }
    setState(() => l = true);
    tries++;
    // "network call", right in the widget
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final taken = c2.text.trim().toLowerCase() == 'taken@example.com';
    if (!mounted) return;
    if (taken) {
      setState(() {
        l = false;
        err = 'That email already has an account';
      });
      debugPrint('analytics: signup_email_taken');
      return;
    }
    debugPrint('analytics: signup_success tries=$tries');
    setState(() => l = false);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => Scaffold(body: Center(child: Text('Welcome, ${c1.text.trim()}!'))),
    ));
  }

  @override
  void dispose() {
    c1.dispose();
    c2.dispose();
    c3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: c1,
            decoration: InputDecoration(labelText: 'Name', errorText: e1),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: c2,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'Email', errorText: e2),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: c3,
            obscureText: true,
            decoration: InputDecoration(labelText: 'Password', errorText: e3),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: b,
            onChanged: (v) => setState(() => b = v ?? false),
            title: const Text('I accept the terms'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          if (err != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(err!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          FilledButton(
            onPressed: l ? null : go,
            child: l
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Create account'),
          ),
        ],
      ),
    );
  }
}
