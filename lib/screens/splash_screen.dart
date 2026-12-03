import 'package:flutter/material.dart';

import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';

/// Welcome screen shown while the app checks that the back-end is running.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _serverDown = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Android keeps its own launch screen until Flutter draws the first
    // frame, so the 2 seconds only start counting once this screen is visible
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    await _connect();
  }

  /// Asks the dives service if it is running and waits at least 2 seconds,
  /// both at the same time, so the splash does not just blink.
  Future<void> _connect() async {
    setState(() {
      _serverDown = false;
    });
    final results = await Future.wait([
      Api.isAvailable(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;

    if (results[0] == true) {
      appState.showExplore();
    } else {
      setState(() {
        _serverDown = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // The logo stays exactly in the center, where Android draws the app icon
    // on its own launch screen, so the change between both is not noticed.
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Image.asset('assets/images/app_logo.png', width: 160),
          ),
          Align(
            alignment: const Alignment(0, 0.6), // below the logo
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ScubaLog',
                  style: textTheme.headlineLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    tr('splashTagline'),
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                if (_serverDown)
                  _serverDownMessage(colors)
                else ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(tr('connecting')),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serverDownMessage(ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Text(
            '${tr('serverError')}\n${tr('serverErrorHint')}',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.error),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _connect,
            icon: const Icon(Icons.refresh),
            label: Text(tr('tryAgain')),
          ),
        ],
      ),
    );
  }
}
