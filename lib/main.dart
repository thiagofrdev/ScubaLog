import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/dive_details_screen.dart';
import 'screens/dive_form_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_logbook_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/statistics_screen.dart';
import 'state_manager.dart';
import 'translations.dart';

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

  static const _seedColor = Color(0xFF0277BD);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StateManager>();
    final language = state.language;

    return MaterialApp(
      title: 'ScubaLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: state.themeMode,
      locale: Locale(language.name),
      supportedLocales: [
        for (final appLanguage in AppLanguage.values) Locale(appLanguage.name),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    appState = context.watch<StateManager>();

    return PopScope(
      canPop: appState.display == InDisplay.explore,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) appState.goBack();
      },
      child: _currentScreen(),
    );
  }

  Widget _currentScreen() {
    switch (appState.display) {
      case InDisplay.splash:
        return SplashScreen();
      case InDisplay.explore:
        return ExploreScreen();
      case InDisplay.diveDetails:
        return DiveDetailsScreen();
      case InDisplay.login:
        return LoginScreen();
      case InDisplay.myLogbook:
        return MyLogbookScreen();
      case InDisplay.statistics:
        return StatisticsScreen();
      case InDisplay.diveForm:
        return DiveFormScreen();
    }
  }
}
