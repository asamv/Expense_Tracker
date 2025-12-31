import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_v2/providers/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wallet, size: 80, color: Colors.blue),
            const Text(
              'ExpenseTracker',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            // This universal button works for both mobile and web, fixing the build issue.
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text("Sign in with Google"),
              onPressed: () =>
                  context.read<AuthProvider>().signInWithGoogle(),
            ),
          ],
        ),
      ),
    );
  }
}
