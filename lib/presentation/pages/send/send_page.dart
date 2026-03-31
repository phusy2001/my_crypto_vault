import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/utils/crypto_utils.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/transaction/transaction_event.dart';
import '../../blocs/transaction/transaction_state.dart';

class SendPage extends StatefulWidget {
  const SendPage({super.key});

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  final _addressCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _selectedToken = 'ETH';
  double? _estimatedFee;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Sent! TX: ${state.transaction.hash.substring(0, 10)}...',
              ),
              backgroundColor: Colors.green,
            ),
          );
          // Refresh history so the new transaction appears immediately
          context.read<TransactionBloc>().add(
            const TransactionHistoryLoadRequested(),
          );
          Navigator.pop(context);
        } else if (state is TransactionFeeEstimated) {
          setState(() => _estimatedFee = state.feeEth);
        } else if (state is TransactionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Send')),
        body: BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, state) {
            final isLoading = state is TransactionLoading;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Token selector ────────────────────────────────────
                  DropdownButtonFormField<String>(
                    initialValue: _selectedToken,
                    decoration: const InputDecoration(labelText: 'Token'),
                    items:
                        const ['ETH', 'BNB', 'MATIC']
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => _selectedToken = v!),
                  ),
                  const SizedBox(height: 16),

                  // ── Recipient address ──────────────────────────────────
                  TextField(
                    controller: _addressCtrl,
                    decoration: InputDecoration(
                      labelText: 'Recipient Address',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        onPressed: _openQrScanner,
                      ),
                    ),
                    onChanged: (_) => _estimateFee(),
                  ),
                  const SizedBox(height: 16),

                  // ── Amount ────────────────────────────────────────────
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      suffixText: _selectedToken,
                    ),
                    onChanged: (_) => _estimateFee(),
                  ),
                  const SizedBox(height: 16),

                  // ── Fee estimate ──────────────────────────────────────
                  if (_estimatedFee != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Estimated Fee'),
                          Text('${_estimatedFee!.toStringAsFixed(6)} ETH'),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // ── Send button ───────────────────────────────────────
                  FilledButton(
                    onPressed: isLoading ? null : _send,
                    child:
                        isLoading
                            ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Text('Review & Send'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _estimateFee() {
    final address = _addressCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text);
    if (!CryptoUtils.isValidEthAddress(address) ||
        amount == null ||
        amount <= 0)
      return;

    context.read<TransactionBloc>().add(
      TransactionFeeEstimateRequested(
        toAddress: address,
        amount: amount,
        tokenSymbol: _selectedToken,
      ),
    );
  }

  void _send() {
    final address = _addressCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text);

    if (!CryptoUtils.isValidEthAddress(address)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid address')));
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid amount')));
      return;
    }

    context.read<TransactionBloc>().add(
      TransactionSendRequested(
        toAddress: address,
        amount: amount,
        tokenSymbol: _selectedToken,
      ),
    );
  }

  void _openQrScanner() {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => _QrScannerSheet(
            onScanned: (value) {
              _addressCtrl.text = value;
              _estimateFee();
            },
          ),
    );
  }
}

class _QrScannerSheet extends StatelessWidget {
  final void Function(String) onScanned;
  const _QrScannerSheet({required this.onScanned});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 320,
      child: MobileScanner(
        onDetect: (capture) {
          final barcode = capture.barcodes.firstOrNull;
          if (barcode?.rawValue != null) {
            onScanned(barcode!.rawValue!);
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}
