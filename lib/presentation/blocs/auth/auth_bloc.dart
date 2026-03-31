import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/security/app_lock_service.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/key_manager.dart';
import '../../../core/utils/crypto_utils.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final BiometricService _biometricService;
  final AppLockService _appLockService;
  final KeyManager _keyManager;

  AuthBloc({
    required BiometricService biometricService,
    required AppLockService appLockService,
    required KeyManager keyManager,
  }) : _biometricService = biometricService,
       _appLockService = appLockService,
       _keyManager = keyManager,
       super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthBiometricRequested>(_onBiometric);
    on<AuthPinSubmitted>(_onPinSubmitted);
    on<AuthPinSetRequested>(_onPinSet);
    on<AuthLockRequested>(_onLock);
  }

  Future<void> _onCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final biometricReady =
        _appLockService.biometricEnabled &&
        await _biometricService.isAvailable();
    // AuthLocked → splash triggers biometric prompt
    // AuthPinRequired → splash navigates directly to PIN page
    emit(biometricReady ? const AuthLocked() : const AuthPinRequired());
  }

  Future<void> _onBiometric(
    AuthBiometricRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final available = await _biometricService.isAvailable();
    if (!available) {
      emit(const AuthPinRequired());
      return;
    }
    final success = await _appLockService.unlock();
    // On cancel / failure fall back to PIN rather than re-emitting AuthLocked
    // (which would trigger an infinite biometric loop from SplashPage).
    emit(success ? const AuthAuthenticated() : const AuthPinRequired());
  }

  Future<void> _onPinSubmitted(
    AuthPinSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final storedHash = await _keyManager.getPinHash();
    if (storedHash == null) {
      emit(const AuthError('No PIN set. Please use biometrics.'));
      return;
    }
    final valid = CryptoUtils.verifyPin(event.pin, storedHash);
    if (valid) {
      _appLockService.markUnlocked();
      emit(const AuthAuthenticated());
    } else {
      emit(const AuthError('Incorrect PIN'));
    }
  }

  Future<void> _onPinSet(
    AuthPinSetRequested event,
    Emitter<AuthState> emit,
  ) async {
    final hash = CryptoUtils.sha256Hash(event.pin);
    await _keyManager.storePinHash(hash);
    emit(const AuthAuthenticated());
  }

  Future<void> _onLock(AuthLockRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLocked());
  }
}
