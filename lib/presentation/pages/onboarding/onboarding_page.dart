import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/wallet/wallet_event.dart';
import '../../router/app_router.dart';
import '../auth/setup_pin_page.dart';

/// Shown when no wallet exists. Lets user create or import a wallet.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.account_balance_wallet_rounded,
                size: 72,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome to\nMyCryptoVault',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'A non-custodial wallet. Your keys never leave your device.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => _createWallet(context),
                child: const Text('Create New Wallet'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _showImportSheet(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Import Existing Wallet'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _createWallet(BuildContext context) {
    Navigator.of(context).pushNamed(
      AppRoutes.setupPin,
      arguments: const SetupPinArgs(WalletCreateRequested(name: 'My Wallet')),
    );
  }

  void _showImportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (_) => BlocProvider.value(
            value: context.read<WalletBloc>(),
            child: const _ImportWalletSheet(),
          ),
    );
  }
}

class _ImportWalletSheet extends StatefulWidget {
  const _ImportWalletSheet();

  @override
  State<_ImportWalletSheet> createState() => _ImportWalletSheetState();
}

class _ImportWalletSheetState extends State<_ImportWalletSheet> {
  final _controller = TextEditingController();
  bool _isSeedPhrase = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Import Wallet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Seed Phrase')),
              ButtonSegment(value: false, label: Text('Private Key')),
            ],
            selected: {_isSeedPhrase},
            onSelectionChanged: (v) => setState(() => _isSeedPhrase = v.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: _isSeedPhrase ? 4 : 1,
            obscureText: !_isSeedPhrase,
            decoration: InputDecoration(
              hintText:
                  _isSeedPhrase
                      ? 'Enter 12 or 24-word seed phrase'
                      : 'Enter private key (hex)',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final value = _controller.text.trim();
              if (value.isEmpty) return;
              final event =
                  _isSeedPhrase
                      ? WalletImportFromSeedRequested(
                        seedPhrase: value,
                        name: 'Imported Wallet',
                      )
                      : WalletImportFromKeyRequested(
                        privateKey: value,
                        name: 'Imported Wallet',
                      );
              // Close bottom sheet first, then navigate to PIN setup
              Navigator.pop(context);
              Navigator.of(
                context,
              ).pushNamed(AppRoutes.setupPin, arguments: SetupPinArgs(event));
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }
}
