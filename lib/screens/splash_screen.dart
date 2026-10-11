import 'package:flutter/material.dart';

import '../state_manager.dart';

/// Welcome screen shown while the JSON files are loaded.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Android keeps its own launch screen until Flutter draws the first
    // frame, so the 2 seconds only start counting once this screen is visible
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;

    // Loads the data and waits at least 2 seconds, both at the same time,
    // so the splash does not just blink on fast devices.
    await Future.wait([
      appState.initialize(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    appState.showExplore();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.scuba_diving, size: 96, color: colors.onPrimary),
            const SizedBox(height: 16),
            Text(
              'ScubaLog',
              style: textTheme.headlineLarge?.copyWith(
                color: colors.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Seu diário de mergulho, sempre com você',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(color: colors.onPrimary),
              ),
            ),
            const SizedBox(height: 40),
            CircularProgressIndicator(color: colors.onPrimary),
          ],
        ),
      ),
    );
  }
}
