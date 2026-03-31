import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/injection.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/security/biometric_service.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../router/app_router.dart';
import 'pin_numpad.dart';

/// Full-screen PIN entry page shown on every app launch when a wallet exists.
///
/// On success → navigates to dashboard (removes all back-stack).
/// On wrong PIN → shows an error and lets the user try again.
class UnlockPinPage extends StatefulWidget {
  final bool autoTriggerBiometric;
  const UnlockPinPage({super.key, this.autoTriggerBiometric = false});

  @override
  State<UnlockPinPage> createState() => _UnlockPinPageState();
}

class _UnlockPinPageState extends State<UnlockPinPage> {
  static const int _pinLength = AppConstants.pinLength;

  String _current = '';
  String? _errorMessage;
  int _attempts = 0;
  bool _showBiometricButton = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final enabled = getIt<AppLockService>().biometricEnabled;
    final available = await getIt<BiometricService>().isAvailable();
    if (!mounted) return;
    setState(() => _showBiometricButton = enabled && available);
    // Auto-trigger only when coming from the auto-lock timer (not from splash,
    // which already attempted biometric before navigating here).
    if (_showBiometricButton && widget.autoTriggerBiometric) {
      _triggerBiometric();
    }
  }

  void _triggerBiometric() {
    context.read<AuthBloc>().add(const AuthBiometricRequested());
  }

  void _onDigitPressed(String digit) {
    if (_current.length >= _pinLength) return;
    setState(() {
      _current += digit;
      _errorMessage = null;
    });
    if (_current.length == _pinLength) _submit();
  }

  void _onDelete() {
    if (_current.isEmpty) return;
    setState(() => _current = _current.substring(0, _current.length - 1));
  }

  void _submit() {
    context.read<AuthBloc>().add(AuthPinSubmitted(_current));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.dashboard, (_) => false);
        } else if (state is AuthError) {
          _attempts++;
          setState(() {
            _current = '';
            _errorMessage =
                _attempts >= AppConstants.maxPinAttempts
                    ? 'Too many incorrect attempts'
                    : 'Incorrect PIN. Try again.';
          });
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 56),

              // ── Header ──────────────────────────────────────────────────
              Icon(Icons.lock_rounded, size: 48, color: cs.primary),
              const SizedBox(height: 16),
              Text(
                'Enter your PIN',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Unlock MyCryptoVault',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),

              const SizedBox(height: 40),

              // ── PIN dots ────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pinLength, (i) {
                  final filled = i < _current.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? cs.primary : Colors.transparent,
                      border: Border.all(
                        color: filled ? cs.primary : cs.outline,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 12),

              // ── Error message ────────────────────────────────────────────
              AnimatedOpacity(
                opacity: _errorMessage != null ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _errorMessage ?? '',
                    style: TextStyle(color: cs.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              const Spacer(),

              // ── Biometric button ─────────────────────────────────────────
              if (_showBiometricButton)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      IconButton.filledTonal(
                        iconSize: 40,
                        icon: const Icon(Icons.fingerprint_rounded),
                        tooltip: 'Use biometric',
                        onPressed: _triggerBiometric,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Use biometric',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),

              // ── Numpad ───────────────────────────────────────────────────
              PinNumpad(onDigit: _onDigitPressed, onDelete: _onDelete),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
