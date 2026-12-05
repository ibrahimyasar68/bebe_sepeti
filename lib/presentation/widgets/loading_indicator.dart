import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';

/// Analiz sırasında gösterilen yarı saydam tam ekran yükleme katmanı.
/// [onCancel] verilirse bir "İptal" düğmesi gösterilir.
class LoadingOverlay extends StatelessWidget {
  final String message;
  final VoidCallback? onCancel;

  const LoadingOverlay({
    super.key,
    this.message = AppStrings.analyzing,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(message, style: Theme.of(context).textTheme.bodyMedium),
                if (onCancel != null) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: onCancel,
                    child: const Text(AppStrings.cancel),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
