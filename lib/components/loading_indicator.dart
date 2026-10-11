import 'package:flutter/material.dart';

/// Artificial delay used by the screens before showing their data.
/// The data is already in memory, so without it the loading would not be
/// visible. Reduce it or set it to Duration.zero to turn it off.
const loadingDelay = Duration(milliseconds: 600);

class LoadingIndicator extends StatelessWidget {
  final String? message;

  const LoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!),
          ],
        ],
      ),
    );
  }
}
