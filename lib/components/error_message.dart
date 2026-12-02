import 'package:flutter/material.dart';

import '../translations.dart';

/// Shown when the back-end could not be reached, with a button to try again.
class ErrorMessage extends StatelessWidget {
  final VoidCallback onRetry;

  const ErrorMessage({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 64, color: colors.error),
            const SizedBox(height: 16),
            Text(
              tr('serverError'),
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              tr('serverErrorHint'),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(tr('tryAgain')),
            ),
          ],
        ),
      ),
    );
  }
}
