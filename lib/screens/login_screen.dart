import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.business_center, size: 72),
            const SizedBox(height: 16),
            Text('RemoteWard', style: Theme.of(context).textTheme.headlineMedium),
            const Text('Employee & Lead Manager'),
            const SizedBox(height: 32),
            BlocConsumer<AuthBloc, AuthState>(
              listener: (_, state) {
                if (state is Unauthenticated && state.error != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.error!)));
                }
              },
              builder: (_, state) => FilledButton.icon(
                onPressed: state is AuthLoading
                    ? null
                    : () => context.read<AuthBloc>().add(GoogleSignInRequested()),
                icon: const Icon(Icons.login),
                label: Text(state is AuthLoading ? 'Signing in…' : 'Sign in with Google'),
              ),
            ),
          ]),
        )),
      );
}
