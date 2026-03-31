import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/wallet/wallet_event.dart';
import '../../blocs/wallet/wallet_state.dart';
import '../../router/app_router.dart';
import 'pin_numpad.dart';

/// Arguments passed when pushing [SetupPinPage].
///
/// [pendingEvent] is the wallet event to dispatch after PIN setup succeeds —
/// either [WalletCreateRequested] or one of the import variants.
class SetupPinArgs {
  final WalletEvent pendingEvent;
  const SetupPinArgs(this.pendingEvent);
}

/// Guides the user through creating and confirming a 6-digit PIN, then
/// dispatches [AuthPinSetRequested] + the [SetupPinArgs.pendingEvent].
///
/// Navigate here instead of directly firing wallet events on the onboarding
/// screen so every new wallet is always PIN-protected from the start.
class SetupPinPage extends StatefulWidget {
  final SetupPinArgs args;
  const SetupPinPage({super.key, required this.args});

  @override
  State<SetupPinPage> createState() => _SetupPinPageState();
}

class _SetupPinPageState extends State<SetupPinPage> {
  static const int _pinLength = AppConstants.pinLength;

  /// The PIN the user entered in the first step.
  String _firstPin = '';

  /// Digits currently typed in the active step.
  String _current = '';

  /// True when we are on the confirmation step.
  bool _confirming = false;

  String? _errorMessage;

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

  void _onPinComplete() {
    if (!_confirming) {
      // First entry done — move to confirmation step
      setState(() {
        _firstPin = _current;
        _current = '';
        _confirming = true;
      });
    } else {
      // Confirmation step — check match
      if (_current == _firstPin) {
        _submit();
      } else {
        setState(() {
          _current = '';
          _errorMessage = 'PINs do not match. Please try again.';
          _confirming = false;
          _firstPin = '';
        });
      }
    }
  }

  void _submit() {
    // 1. Save the hashed PIN via AuthBloc
    context.read<AuthBloc>().add(AuthPinSetRequested(_current));
    // 2. Trigger wallet creation / import via WalletBloc
    context.read<WalletBloc>().add(widget.args.pendingEvent);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocConsumer<WalletBloc, WalletState>(
      listenWhen: (_, curr) => curr is WalletLoaded || curr is WalletError,
      listener: (context, state) {
        if (state is WalletLoaded) {
          // Wallet created/imported — go to dashboard, clear back-stack
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.dashboard, (_) => false);
        } else if (state is WalletError) {
          setState(() {
            _errorMessage = state.message;
            _current = '';
            _confirming = false;
            _firstPin = '';
          });
        }
      },
      builder:
          (context, walletState) => Stack(
            children: [
              Scaffold(
                appBar: AppBar(
                  title: const Text('Secure Your Wallet'),
                  centerTitle: true,
                ),
                body: SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),

                      // ── Header ──────────────────────────────────────────────────
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 48,
                        color: cs.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _confirming ? 'Confirm your PIN' : 'Create a PIN',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _confirming
                            ? 'Re-enter your PIN to confirm'
                            : 'This PIN will be required every time you open the app',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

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

                      // ── Numpad ───────────────────────────────────────────────────
                      PinNumpad(onDigit: _onDigitPressed, onDelete: _onDelete),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              if (walletState is WalletLoading)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black38,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
    );
  }
}
