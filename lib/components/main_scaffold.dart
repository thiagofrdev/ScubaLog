import 'package:flutter/material.dart';

import '../authenticator.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';

/// Scaffold shared by the screens: AppBar with login/account menu and,
/// for logged users, the bottom navigation bar.
class MainScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  // When set, shows a back arrow and hides the bottom bar and account menu
  // (used by the screens that are not tabs: details and login).
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  // The form hides it: changing units while typing would mix up the values
  final bool showPreferences;

  const MainScaffold({
    super.key,
    required this.title,
    required this.body,
    this.onBack,
    this.actions = const [],
    this.floatingActionButton,
    this.showPreferences = true,
  });

  // Screens reachable from the bottom bar, in the order of the tabs
  static const _tabs = [
    InDisplay.explore,
    InDisplay.myLogbook,
    InDisplay.statistics,
  ];

  @override
  Widget build(BuildContext context) {
    final isTabScreen = onBack == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: isTabScreen
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: tr('back'),
                onPressed: onBack,
              ),
        actions: [
          ...actions,
          if (showPreferences) _preferencesMenu(),
          if (isTabScreen) _accountAction(context),
        ],
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar:
          isTabScreen && appState.isLoggedIn ? _bottomBar() : null,
    );
  }

  // Translation key of each theme option
  static const _themeLabels = {
    ThemeMode.system: 'themeSystem',
    ThemeMode.light: 'themeLight',
    ThemeMode.dark: 'themeDark',
  };

  /// Language, unit system and theme. The items have different value types,
  /// so onSelected checks which kind of option was chosen.
  Widget _preferencesMenu() {
    return PopupMenuButton<Object>(
      tooltip: tr('preferences'),
      icon: const Icon(Icons.settings_outlined),
      onSelected: (choice) {
        if (choice is AppLanguage) appState.setLanguage(choice);
        if (choice is UnitSystem) appState.setUnitSystem(choice);
        if (choice is ThemeMode) appState.setThemeMode(choice);
      },
      itemBuilder: (context) => [
        PopupMenuItem(enabled: false, child: Text(tr('language'))),
        for (final language in AppLanguage.values)
          CheckedPopupMenuItem(
            value: language,
            checked: language == appState.language,
            child: Text(languageNames[language]!),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(enabled: false, child: Text(tr('units'))),
        for (final unitSystem in UnitSystem.values)
          CheckedPopupMenuItem(
            value: unitSystem,
            checked: unitSystem == appState.unitSystem,
            child: Text(tr(unitSystem.name)), // 'metric' or 'imperial'
          ),
        const PopupMenuDivider(),
        PopupMenuItem(enabled: false, child: Text(tr('theme'))),
        for (final entry in _themeLabels.entries)
          CheckedPopupMenuItem(
            value: entry.key,
            checked: entry.key == appState.themeMode,
            child: Text(tr(entry.value)),
          ),
      ],
    );
  }

  Widget _accountAction(BuildContext context) {
    final user = appState.user;

    if (user == null) {
      return TextButton.icon(
        onPressed: appState.showLogin,
        icon: const Icon(Icons.login),
        label: Text(tr('login')),
      );
    }

    return PopupMenuButton<String>(
      tooltip: tr('account'),
      icon: const CircleAvatar(
        radius: 16,
        backgroundImage: AssetImage('assets/images/avatar.png'),
      ),
      onSelected: (value) async {
        if (value == 'logout') {
          await Authenticator.logout();
          appState.logout();
        }
      },
      itemBuilder: (context) => [
        // Disabled item: only shows who is logged in. The explicit color
        // avoids the greyed-out look of disabled items.
        PopupMenuItem(
          enabled: false,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              user.name,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            subtitle: Text(user.email),
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout),
            title: Text(tr('logout')),
          ),
        ),
      ],
    );
  }

  Widget _bottomBar() {
    return BottomNavigationBar(
      currentIndex: _tabs.indexOf(appState.display),
      onTap: (index) {
        switch (_tabs[index]) {
          case InDisplay.explore:
            appState.showExplore();
          case InDisplay.myLogbook:
            appState.showMyLogbook();
          default:
            appState.showStatistics();
        }
      },
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.explore),
          label: tr('exploreTitle'),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.menu_book),
          label: tr('myLogbookTitle'),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.bar_chart),
          label: tr('statisticsTitle'),
        ),
      ],
    );
  }
}
