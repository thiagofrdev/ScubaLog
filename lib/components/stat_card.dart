import 'package:flutter/material.dart';

/// Card with an icon, a highlighted value and a label (e.g. "28 m" / "Max depth").
class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String? detail; // optional extra line below the label

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 2),
              Text(detail!, style: textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
