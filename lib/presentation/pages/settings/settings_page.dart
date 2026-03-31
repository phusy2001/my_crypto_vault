import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/key_manager.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/theme/theme_cubit.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/wallet/wallet_event.dart';
import '../../router/app_router.dart';

/// Available auto-lock timeout options shown in the picker.
/// [Duration.zero] means "Never".
const _timeoutOptions = [
  Duration(minutes: 1),
  Duration(minutes: 2),
  Duration(minutes: 3),
  Duration(minutes: 5),
  Duration(minutes: 10),
  Duration(minutes: 15),
  Duration.zero, // Never
];

String _timeoutLabel(Duration d) {
  if (d == Duration.zero) return 'Never';
  if (d.inMinutes == 1) return '1 minute';
  return '${d.inMinutes} minutes';
}

String _themeModeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'Light',
  ThemeMode.dark => 'Dark',
  ThemeMode.system => 'System default',
};

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Duration _autoLockTimeout;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _autoLockTimeout = getIt<AppLockService>().currentTimeout;
    _biometricEnabled = getIt<AppLockService>().biometricEnabled;
    _loadBiometricAvailability();
  }

  Future<void> _loadBiometricAvailability() async {
    final available = await getIt<BiometricService>().isAvailable();
    if (mounted) setState(() => _biometricAvailable = available);
  }

  Future<void> _onBiometricToggled(bool enabled) async {
    if (enabled) {
      try {
        final confirmed = await getIt<BiometricService>().authenticate(
          reason: 'Confirm your biometric to enable unlock',
        );
        if (!mounted) return;
        if (!confirmed) return; // user cancelled — leave toggle as-is
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Biometric error: ${e.toString()}')),
        );
        return;
      }
    }
    await getIt<AppLockService>().setBiometricEnabled(enabled);
    if (mounted) setState(() => _biometricEnabled = enabled);
  }

  Future<void> _pickAutoLockTimeout() async {
    final chosen = await showModalBottomSheet<Duration>(
      context: context,
      builder: (ctx) => _TimeoutPicker(current: _autoLockTimeout),
    );
    if (chosen == null || !mounted) return;
    await getIt<AppLockService>().setAutoLockTimeout(chosen);
    setState(() => _autoLockTimeout = chosen);
  }

  Future<void> _pickThemeMode(BuildContext context, ThemeMode current) async {
    final chosen = await showModalBottomSheet<ThemeMode>(
      context: context,
      builder: (_) => _ThemeModePicker(current: current),
    );
    if (chosen == null || !mounted) return;
    context.read<ThemeCubit>().setThemeMode(chosen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Appearance ──────────────────────────────────────────────────
          _SectionHeader(title: 'Appearance'),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder:
                (context, themeMode) => ListTile(
                  leading: const Icon(Icons.brightness_6_rounded),
                  title: const Text('Theme'),
                  subtitle: Text(_themeModeLabel(themeMode)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickThemeMode(context, themeMode),
                ),
          ),

          // ── Security ────────────────────────────────────────────────────
          _SectionHeader(title: 'Security'),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint_rounded),
            title: const Text('Biometric Authentication'),
            subtitle: Text(
              _biometricAvailable
                  ? 'Use Face ID or fingerprint to unlock'
                  : 'Not available on this device',
            ),
            value: _biometricAvailable && _biometricEnabled,
            onChanged: _biometricAvailable ? _onBiometricToggled : null,
          ),
          ListTile(
            leading: const Icon(Icons.pin_rounded),
            title: const Text('Change PIN'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.pushNamed(context, AppRoutes.changePin),
          ),
          ListTile(
            leading: const Icon(Icons.lock_clock_rounded),
            title: const Text('Auto-lock Timeout'),
            subtitle: Text(_timeoutLabel(_autoLockTimeout)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: _pickAutoLockTimeout,
          ),

          // ── Wallet ──────────────────────────────────────────────────────
          _SectionHeader(title: 'Wallet'),
          ListTile(
            leading: const Icon(Icons.backup_rounded),
            title: const Text('Back Up Seed Phrase'),
            subtitle: const Text('Write down your 12-word recovery phrase'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _showSeedPhrase(context),
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_forever_rounded,
              color: Colors.red,
            ),
            title: const Text(
              'Delete Wallet',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _confirmDeleteWallet(context),
          ),

          // ── About ───────────────────────────────────────────────────────
          _SectionHeader(title: 'About'),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('Version'),
            trailing: const Text('1.0.0', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Future<void> _showSeedPhrase(BuildContext context) async {
    // Require biometric auth before revealing seed phrase
    final bloc = context.read<AuthBloc>();
    bloc.add(const AuthBiometricRequested());

    // Retrieve and display seed phrase (only while sheet is open)
    try {
      final phrase = await getIt<KeyManager>().getDecryptedSeedPhrase();
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => AlertDialog(
                title: const Text('Your Seed Phrase'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Write these words down and store them safely. '
                      'Never share them with anyone.',
                      style: TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        phrase,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'monospace',
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('I wrote it down'),
                  ),
                ],
              ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  void _confirmDeleteWallet(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Delete Wallet?'),
            content: const Text(
              'This will remove all wallet data from this device. '
              'Make sure you have backed up your seed phrase first.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  context.read<WalletBloc>().add(const WalletDeleteRequested());
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AppRoutes.splash, (_) => false);
                },
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// Bottom sheet that lets the user pick an auto-lock timeout from
/// the predefined [_timeoutOptions] list.
class _TimeoutPicker extends StatelessWidget {
  final Duration current;
  const _TimeoutPicker({required this.current});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Auto-lock Timeout',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          ..._timeoutOptions.map((option) {
            final selected = option == current;
            return ListTile(
              title: Text(_timeoutLabel(option)),
              trailing:
                  selected
                      ? Icon(Icons.check_rounded, color: cs.primary)
                      : null,
              onTap: () => Navigator.pop(context, option),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Bottom sheet that lets the user choose between Light, Dark, and System.
class _ThemeModePicker extends StatelessWidget {
  final ThemeMode current;
  const _ThemeModePicker({required this.current});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Theme',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          ...ThemeMode.values.map((mode) {
            final selected = mode == current;
            return ListTile(
              leading: Icon(_themeModeIcon(mode)),
              title: Text(_themeModeLabel(mode)),
              trailing:
                  selected
                      ? Icon(Icons.check_rounded, color: cs.primary)
                      : null,
              onTap: () => Navigator.pop(context, mode),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  IconData _themeModeIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.light => Icons.light_mode_rounded,
    ThemeMode.dark => Icons.dark_mode_rounded,
    ThemeMode.system => Icons.brightness_auto_rounded,
  };
}
