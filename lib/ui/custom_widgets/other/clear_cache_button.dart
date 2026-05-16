import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ClearCacheButton extends StatelessWidget {
  final Future<void> Function() onClear;
  final String label;

  const ClearCacheButton({
    super.key,
    required this.onClear,
    this.label = 'Clear Cache',
  });

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return FloatingActionButton.extended(
      onPressed: () async {
        await onClear();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cache cleared for both disk and memory!'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      },
      backgroundColor: Colors.red,
      icon: const Icon(Icons.delete_sweep, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
