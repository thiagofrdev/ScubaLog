import 'package:flutter/material.dart';

import '../components/lazy_dive_list.dart';
import '../components/main_scaffold.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';

/// Public dives shared by other divers. Available to guests and logged users.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final onlyFavorites = appState.onlyFavorites;

    return MainScaffold(
      title: tr('exploreTitle'),
      body: LazyDiveList(
        // A new key creates a new list: turning the filter on or off starts
        // again from the first page
        key: ValueKey(onlyFavorites),
        pageSize: explorePageSize,
        loadPage: (loaded) async {
          // On the first page (opening the screen or pulling to refresh),
          // the hearts are also updated from the favorites service
          if (loaded.isEmpty) await appState.reloadFavorites();

          // Paginated by CURSOR: asks for the dives after the id of the last
          // one received (0 for the first page)
          return Api.publicDives(
            loaded.isEmpty ? 0 : loaded.last.id,
            explorePageSize,
            // With the filter on, the server sends only the user's favorites
            favoritesOf: onlyFavorites ? appState.user?.id : null,
          );
        },
        origin: InDisplay.explore,
        loadingMessage: tr('loadingDives'),
        // The first item is an invitation to log in for guests, or the
        // "favorites only" filter for logged users
        header: appState.isLoggedIn
            ? _favoritesFilter()
            : _guestBanner(context),
        // With the filter on, a dive unfavorited here leaves the list at once
        show: onlyFavorites ? (dive) => appState.isFavorite(dive.id) : null,
        empty: onlyFavorites ? _noFavorites(context) : const SizedBox.shrink(),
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
