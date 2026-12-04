import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';
import '../auth/auth_providers.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final repo = ref.read(authRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(user?.email ?? ''),
          if (user != null && !user.emailVerified)
            const Text('Check your inbox to verify your email.'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              if (user != null) await ref.read(pushServiceProvider).unregister(user.uid);
              await repo.signOut();
              await repo.ensureGuest(); // back to shopping as a guest
              if (context.mounted) context.go('/');
            },
            child: const Text('Sign out'),
          ),
          TextButton(
            onPressed: () async {
              final deleted = await repo.deleteAccount();
              if (!context.mounted) return;
              if (deleted) {
                await repo.ensureGuest();
                if (context.mounted) context.go('/');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Please sign in again, then delete your account.')));
                context.go('/login?from=/account');
              }
            },
            child: const Text('Delete my account'),
          ),
        ],
      ),
    );
  }
}