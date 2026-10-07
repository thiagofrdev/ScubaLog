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
    final dives = appState.onlyFavorites
        ? appState.publicDives
            .where((dive) => appState.isFavorite(dive.id))
            .toList()
        : appState.publicDives;

    // The first item of the list is a header: an invitation to log in for
    // guests, or the "favorites only" filter for logged users
    final header = appState.isLoggedIn
        ? _favoritesFilter()
        : _guestBanner(context);

    return MainScaffold(
      title: tr('exploreTitle'),
      body: _loading
          ? LoadingIndicator(message: tr('loadingDives'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              // header + dives (or header + "no favorites" message)
              itemCount: 1 + (dives.isEmpty ? 1 : dives.length),
              itemBuilder: (context, index) {
                if (index == 0) return header;
                if (dives.isEmpty) return _noFavorites(context);
                // index - 1 because the header took the first position
                return DiveCard(
                  dive: dives[index - 1],
                  origin: InDisplay.explore,
                );
              },
            ),
    );
  }

  Widget _favoritesFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilterChip(
          avatar: const Icon(Icons.favorite),
          label: Text(tr('onlyFavorites')),
          selected: appState.onlyFavorites,
          showCheckmark: false,
          onSelected: appState.setOnlyFavorites,
        ),
      ),
    );
  }

  Widget _noFavorites(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.favorite_border, size: 56, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            tr('noFavorites'),
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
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
