import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/wallet/wallet_event.dart';
import '../../blocs/wallet/wallet_state.dart';
import '../../router/app_router.dart';
import '../onboarding/onboarding_page.dart';

/// Startup screen — owns all navigation decisions.
///
/// Flow:
///   1. Fire WalletLoadRequested
///   2a. WalletNotFound  → OnboardingPage
///   2b. WalletLoaded    → fire AuthCheckRequested
///   3a. AuthAuthenticated → DashboardPage
///   3b. AuthLocked      → biometric prompt
///   3c. AuthPinRequired → PIN dialog (biometrics unavailable fallback)
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Step 1: check whether a wallet exists
    context.read<WalletBloc>().add(const WalletLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return MultiBlocListener(
      listeners: [
        // Step 2: wallet result
        BlocListener<WalletBloc, WalletState>(
          listener: (context, state) {
            if (state is WalletNotFound) {
              // No wallet — go to onboarding
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const OnboardingPage()),
              );
            } else if (state is WalletLoaded) {
              // Wallet exists — now check auth
              context.read<AuthBloc>().add(const AuthCheckRequested());
            }
          },
        ),

        // Step 3: auth result
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
            } else if (state is AuthLocked) {
              // Try biometrics first
              context.read<AuthBloc>().add(const AuthBiometricRequested());
            } else if (state is AuthPinRequired) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.unlockPin);
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.lock_rounded, size: 44, color: cs.primary),
              ),
              const SizedBox(height: 20),
              Text(
                'MyCryptoVault',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your keys. Your crypto.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator.adaptive(),
            ],
          ),
        ),
      ),
    );
  }
}
