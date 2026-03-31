import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import 'pin_numpad.dart';

/// Guides the user through three PIN steps:
///   1. Verify current PIN
///   2. Enter new PIN
///   3. Confirm new PIN
///
/// Uses the same dot-indicator + numpad UI as [SetupPinPage] / [UnlockPinPage].
class ChangePinPage extends StatefulWidget {
  const ChangePinPage({super.key});

  @override
  State<ChangePinPage> createState() => _ChangePinPageState();
}

class _ChangePinPageState extends State<ChangePinPage> {
  static const int _pinLength = AppConstants.pinLength;

  /// 0 = verify current PIN, 1 = enter new PIN, 2 = confirm new PIN.
  int _step = 0;

  /// New PIN captured in step 1.
  String _newPin = '';

  /// Digits currently typed in the active step.
  String _current = '';

  String? _errorMessage;

  // ── Numpad callbacks ───────────────────────────────────────────────────────

  void _onDigitPressed(String digit) {
    if (_current.length >= _pinLength) return;
    setState(() {
      _current += digit;
      _errorMessage = null;
    });
    if (_current.length == _pinLength) _onPinComplete();
  }

  void _onDelete() {
    if (_current.isEmpty) return;
    setState(() => _current = _current.substring(0, _current.length - 1));
  }

  // ── Step logic ─────────────────────────────────────────────────────────────

  void _onPinComplete() {
    switch (_step) {
      case 0:
        // Verify the current PIN via AuthBloc
        context.read<AuthBloc>().add(AuthPinSubmitted(_current));
      case 1:
        // Store new PIN and move to confirmation
        setState(() {
          _newPin = _current;
          _current = '';
          _step = 2;
        });
      case 2:
        if (_current == _newPin) {
          // Save the new PIN
          context.read<AuthBloc>().add(AuthPinSetRequested(_current));
        } else {
          setState(() {
            _current = '';
            _newPin = '';
            _step = 1;
            _errorMessage = 'PINs do not match. Please try again.';
          });
        }
    }
  }

  // ── UI helpers ─────────────────────────────────────────────────────────────

  String get _title => switch (_step) {
    0 => 'Enter current PIN',
    1 => 'Create new PIN',
    _ => 'Confirm new PIN',
  };

  String get _subtitle => switch (_step) {
    0 => 'Verify your identity before changing',
    1 => 'Choose a new 6-digit PIN',
    _ => 'Re-enter your new PIN to confirm',
  };

  IconData get _icon => switch (_step) {
    0 => Icons.lock_rounded,
    _ => Icons.lock_outline_rounded,
  };

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          if (_step == 0) {
            // Current PIN verified — proceed to new PIN entry
            setState(() {
              _current = '';
              _step = 1;
            });
          } else if (_step == 2) {
            // New PIN saved — go back to Settings
            Navigator.of(context).pop();
          }
        } else if (state is AuthError) {
          setState(() {
            _current = '';
            _errorMessage = state.message;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Change PIN'), centerTitle: true),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 32),

              // ── Header ─────────────────────────────────────────────────
              Icon(_icon, size: 48, color: cs.primary),
              const SizedBox(height: 16),
              Text(
                _title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 32),

              // ── PIN dots ───────────────────────────────────────────────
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

              // ── Error message ──────────────────────────────────────────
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

              // ── Numpad ─────────────────────────────────────────────────
              PinNumpad(onDigit: _onDigitPressed, onDelete: _onDelete),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
