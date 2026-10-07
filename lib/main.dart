import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/dive_details_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_logbook_screen.dart';
import 'screens/splash_screen.dart';
import 'state_manager.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StateManager(),
      child: const ScubaLogApp(),
    ),
  );
}

class ScubaLogApp extends StatelessWidget {
  const ScubaLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScubaLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0277BD)),
      ),
      home: const MainScreen(),
    );
  }
}

/// Shows the screen chosen in the state manager.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch() rebuilds this widget every time notifyListeners() is called
    appState = context.watch<StateManager>();

    switch (appState.display) {
      case InDisplay.splash:
        return const SplashScreen();
      case InDisplay.explore:
        return const ExploreScreen();
      case InDisplay.diveDetails:
        return const DiveDetailsScreen();
      case InDisplay.login:
        return const LoginScreen();
      case InDisplay.myLogbook:
        return const MyLogbookScreen();
    }
  }
}
