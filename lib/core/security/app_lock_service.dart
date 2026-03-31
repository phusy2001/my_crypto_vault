import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';
import 'biometric_service.dart';

/// Hive key used to persist the chosen auto-lock timeout.
const _kTimeoutMinutesKey = 'auto_lock_timeout_minutes';

/// Hive key used to persist the biometric-enabled preference.
const _kBiometricEnabledKey = 'biometric_enabled';

/// Sentinel value stored in Hive when the user picks "Never".
const _kNeverValue = 0;

/// Handles auto-locking the app after a period of inactivity.
///
/// • [currentTimeout] is the active [Duration]; [Duration.zero] means never.
/// • [lockStream] emits `true` when the app locks and `false` when it unlocks.
/// • Call [onUserActivity] on any tap/scroll to reset the inactivity timer.
class AppLockService {
  final BiometricService _biometricService;

  Duration _timeout = AppConstants.autoLockTimeout;
  Timer? _inactivityTimer;
  bool _isLocked = false;
  bool _biometricEnabled = false; // opt-in; enabled by user in Settings

  final StreamController<bool> _lockController =
      StreamController<bool>.broadcast();

  Stream<bool> get lockStream => _lockController.stream;
  bool get isLocked => _isLocked;

  /// The currently active auto-lock timeout.
  /// [Duration.zero] means auto-lock is disabled ("Never").
  Duration get currentTimeout => _timeout;

  /// Whether the user has opted in to biometric unlock.
  bool get biometricEnabled => _biometricEnabled;

  AppLockService({required BiometricService biometricService})
    : _biometricService = biometricService;

  /// Call once from main() after Hive boxes are open.
  /// Reads the persisted timeout and starts the inactivity timer.
  Future<void> initialize() async {
    final box = Hive.box(AppConstants.settingsBox);
    final minutes = box.get(_kTimeoutMinutesKey) as int?;
    if (minutes != null) {
      _timeout =
          minutes == _kNeverValue ? Duration.zero : Duration(minutes: minutes);
    }
    final biometric = box.get(_kBiometricEnabledKey) as bool?;
    if (biometric != null) _biometricEnabled = biometric;
    _resetTimer();
  }

  /// Persists and applies a new auto-lock timeout.
  /// Pass [Duration.zero] to disable auto-lock ("Never").
  Future<void> setAutoLockTimeout(Duration duration) async {
    _timeout = duration;
    final box = Hive.box(AppConstants.settingsBox);
    await box.put(_kTimeoutMinutesKey, duration.inMinutes);
    _resetTimer();
  }

  /// Persists the biometric-enabled preference.
  Future<void> setBiometricEnabled(bool enabled) async {
    _biometricEnabled = enabled;
    final box = Hive.box(AppConstants.settingsBox);
    await box.put(_kBiometricEnabledKey, enabled);
  }

  /// Call on any user interaction to reset the inactivity timer.
  void onUserActivity() {
    if (!_isLocked) _resetTimer();
  }

  void _resetTimer() {
    _inactivityTimer?.cancel();
    // Duration.zero → "Never" — do not schedule a timer.
    if (_timeout == Duration.zero) return;
    _inactivityTimer = Timer(_timeout, _lock);
  }

  void _lock() {
    _isLocked = true;
    _lockController.add(true);
  }

  /// Unlocks the app without biometrics (used after a successful PIN entry).
  /// Resets [isLocked] and restarts the inactivity timer.
  void markUnlocked() {
    _isLocked = false;
    _lockController.add(false);
    _resetTimer();
  }

  /// Prompts biometric auth and unlocks on success.
  Future<bool> unlock() async {
    final authenticated = await _biometricService.authenticate(
      reason: 'Unlock MyCryptoVault',
    );
    if (authenticated) {
      _isLocked = false;
      _lockController.add(false);
      _resetTimer();
    }
    return authenticated;
  }

  void dispose() {
    _inactivityTimer?.cancel();
    _lockController.close();
  }
}
