import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import 'package:zikr_app/providers/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  @override
  Widget build(BuildContext context) {
    final authService = ref.read(firebaseAuthServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: ElevatedButton(
          child: const Text('Sign in with Google'),
            onPressed: () async {
              try {
                await authService.signInWithGoogle();
                // Navigate to home screen on successful sign-in
                Navigator.of(context).pushReplacementNamed('/');
              } on AuthException catch (e) {
                // Handle sign-in failure
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.message)),
                );                
              }
            },
        ),
      ),
    );
  }
}

