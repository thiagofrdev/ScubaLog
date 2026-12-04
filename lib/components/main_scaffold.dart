import 'package:flutter/material.dart';

import '../authenticator.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';

class MainScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? floatingActionButton;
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

  static const _themeLabels = {
    ThemeMode.system: 'themeSystem',
    ThemeMode.light: 'themeLight',
    ThemeMode.dark: 'themeDark',
  };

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
            child: Text(tr(unitSystem.name)),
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
