import 'package:flutter/material.dart';

import '../authenticator.dart';
import '../state_manager.dart';

/// Scaffold shared by the screens: AppBar with login/account menu and,
/// for logged users, the bottom navigation bar.
class MainScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  // When set, shows a back arrow and hides the bottom bar and account menu
  // (used by the screens that are not tabs: details and login).
  final VoidCallback? onBack;
  final List<Widget> actions;

  const MainScaffold({
    super.key,
    required this.title,
    required this.body,
    this.onBack,
    this.actions = const [],
  });

  // Screens reachable from the bottom bar, in the order of the tabs
  static const _tabs = [InDisplay.explore, InDisplay.myLogbook];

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
                tooltip: 'Voltar',
                onPressed: onBack,
              ),
        actions: [
          ...actions,
          if (isTabScreen) _accountAction(context),
        ],
      ),
      body: body,
      bottomNavigationBar:
          isTabScreen && appState.isLoggedIn ? _bottomBar() : null,
    );
  }

  Widget _accountAction(BuildContext context) {
    final user = appState.user;

    if (user == null) {
      return TextButton.icon(
        onPressed: appState.showLogin,
        icon: const Icon(Icons.login),
        label: const Text('Entrar'),
      );
    }

    return PopupMenuButton<String>(
      tooltip: 'Conta',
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
        const PopupMenuItem(
          value: 'logout',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout),
            title: Text('Sair'),
          ),
        ),
      ],
    );
  }

  Widget _bottomBar() {
    return BottomNavigationBar(
      currentIndex: _tabs.indexOf(appState.display),
      onTap: (index) {
        if (_tabs[index] == InDisplay.explore) {
          appState.showExplore();
        } else {
          appState.showMyLogbook();
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explorar'),
        BottomNavigationBarItem(
          icon: Icon(Icons.menu_book),
          label: 'Meu Logbook',
        ),
      ],
    );
  }
}
