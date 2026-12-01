import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/loading_view.dart';
import 'admin/system_admin_home_screen.dart';
import 'auth/login_screen.dart';
import 'user/user_home_screen.dart';

/// Decides which screen to show: login, regular user, or System Admin.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.initializing) {
      return const Scaffold(body: LoadingView(message: 'Loading...'));
    }
    if (!auth.isSignedIn) return const LoginScreen();

    if (auth.appUser == null) {
      return Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LoadingView(message: 'Setting up your account...'),
            const SizedBox(height: 24),
            TextButton(onPressed: auth.logout, child: const Text('Log out')),
          ],
        ),
      );
    }
    return auth.isAdmin
        ? const SystemAdminHomeScreen()
        : const UserHomeScreen();
  }
}