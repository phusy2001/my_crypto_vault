import 'package:flutter/material.dart';

/// Shared 3×4 numpad used by [SetupPinPage] and [UnlockPinPage].
class PinNumpad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  const PinNumpad({super.key, required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Column(
        children:
            keys.map((row) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children:
                    row.map((key) {
                      if (key.isEmpty)
                        return const SizedBox(width: 72, height: 72);

                      if (key == 'del') {
                        return _NumpadKey(
                          onTap: onDelete,
                          child: const Icon(Icons.backspace_outlined),
                        );
                      }

                      return _NumpadKey(
                        onTap: () => onDigit(key),
                        child: Text(
                          key,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      );
                    }).toList(),
              );
            }).toList(),
      ),
    );
  }
}

class _NumpadKey extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _NumpadKey({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(36),
      child: SizedBox(width: 72, height: 72, child: Center(child: child)),
    );
  }
}
