import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../services/auth_service.dart';
import '../mainpage.dart';
import 'login_page.dart';

/// Decides the first screen after splash based on auth state:
/// - signed in (real account OR anonymous "lanjut tanpa akun") → dashboard
/// - not signed in → login / register screen
///
/// Because it listens to [AuthService.authState], logging in or signing out
/// anywhere in the app automatically routes back here.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authState(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const MainPage();
        }
        return const LoginPage(isEntry: true);
      },
    );
  }
}
