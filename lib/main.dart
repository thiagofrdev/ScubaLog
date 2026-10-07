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

  // Ocean blue: every color of the app is generated from it (light and dark)
  static const _seedColor = Color(0xFF0277BD);

  @override
  Widget build(BuildContext context) {
    // Watched here too, so the theme and Flutter's own widgets follow the
    // choices made in the preferences menu
    final state = context.watch<StateManager>();
    final language = state.language;

    return MaterialApp(
      title: 'ScubaLog',
      debugShowCheckedModeBanner: false,
      // The screens only use Theme.of(context).colorScheme, never fixed
      // colors, so switching between these two themes is all it takes
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: state.themeMode, // system (default), light or dark
      // Our texts come from translations.dart; these delegates translate
      // the texts that belong to Flutter itself (date picker, dialogs...).
      // AppLanguage names are the language codes: pt, en, es.
      locale: Locale(language.name),
      supportedLocales: [
        for (final appLanguage in AppLanguage.values) Locale(appLanguage.name),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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

    // Android back button: as there is no Navigator stack, PopScope decides
    // what it does. On Explore it closes the app (canPop: true); on the other
    // screens it is blocked and goBack() does what the back arrow does.
    return PopScope(
      canPop: appState.display == InDisplay.explore,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) appState.goBack();
      },
      child: _currentScreen(),
    );
  }

  Widget _currentScreen() {
    // The screens are NOT const on purpose: Flutter skips rebuilding a const
    // widget, and the screens must rebuild when the state changes
    // (favorites, language...). Their State (and _loading) is kept.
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
