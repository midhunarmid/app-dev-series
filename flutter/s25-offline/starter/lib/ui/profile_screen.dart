import 'package:flutter/material.dart';

import '../auth/auth_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          // After logOut, the redirect sends every location to /login, so pressing back
          // can never reveal this screen again (the session 23 warm-up bug).
          child: OutlinedButton(onPressed: auth.logOut, child: const Text('Sign out')),
        ),
      );
}
