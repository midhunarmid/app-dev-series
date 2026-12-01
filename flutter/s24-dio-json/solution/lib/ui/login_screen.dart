import 'package:flutter/material.dart';

import '../auth/auth_controller.dart';

/// Logging in only changes auth state. The router's redirect does the navigating,
/// including sending the user on to the deep link they started from.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sign in')),
        body: Center(
          child: FilledButton(onPressed: auth.logIn, child: const Text('Sign in as demo user')),
        ),
      );
}
