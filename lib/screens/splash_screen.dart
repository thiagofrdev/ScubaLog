import 'package:flutter/material.dart';

import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';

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
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    await _connect();
  }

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

    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Image.asset('assets/images/app_logo.png', width: 160),
          ),
          Align(
            alignment: const Alignment(0, 0.6),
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
