import 'package:flutter/material.dart';

import '../components/dive_card.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../state_manager.dart';
import '../translations.dart';

/// Public dives shared by other divers. Available to guests and logged users.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDives();
  }

  Future<void> _loadDives() async {
    await Future.delayed(loadingDelay);
    // The user may have left this screen during the delay
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dives = appState.publicDives;
    // Guests see an extra first item inviting them to log in
    final showBanner = !appState.isLoggedIn;

    return MainScaffold(
      title: tr('exploreTitle'),
      body: _loading
          ? LoadingIndicator(message: tr('loadingDives'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: showBanner ? dives.length + 1 : dives.length,
              itemBuilder: (context, index) {
                if (showBanner) {
                  if (index == 0) return _guestBanner(context);
                  index--; // the banner took the first position
                }
                return DiveCard(dive: dives[index], origin: InDisplay.explore);
              },
            ),
    );
  }

  Widget _guestBanner(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.primaryContainer,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: colors.onPrimaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tr('guestBanner'),
                style: TextStyle(color: colors.onPrimaryContainer),
              ),
            ),
            TextButton(
              onPressed: appState.showLogin,
              child: Text(tr('login')),
            ),
          ],
        ),
      ),
    );
  }
}
