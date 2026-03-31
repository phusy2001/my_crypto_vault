import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

/// Wraps local_auth to provide biometric authentication.
/// Called by [AppLockService] and during sensitive operations (send, backup).
class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Returns true if the device supports biometric authentication.
  Future<bool> isAvailable() async {
    final canCheck = await _auth.canCheckBiometrics;
    final isSupported = await _auth.isDeviceSupported();
    return canCheck && isSupported;
  }

  /// Returns the list of enrolled biometric types (fingerprint, face, etc.).
  Future<List<BiometricType>> getAvailableBiometrics() =>
      _auth.getAvailableBiometrics();

  /// Prompts the user to authenticate.
  ///
  /// [reason] is shown in the system dialog — keep it user-friendly.
  /// Returns true on success, false on failure/cancel.
  Future<bool> authenticate({
    String reason = 'Authenticate to access MyCryptoVault',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // allow device PIN fallback
          stickyAuth: true, // persist auth across backgrounding
        ),
      );
    } on PlatformException catch (e) {
      // User deliberately cancelled — treat as false, not an error.
      if (e.code == auth_error.notAvailable ||
          e.code == auth_error.notEnrolled ||
          e.code == auth_error.passcodeNotSet ||
          e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        return false;
      }
      // All other platform errors (e.g. biometricOnly + no biometrics) —
      // re-throw so callers can show a meaningful message.
      rethrow;
    }
  }
}
