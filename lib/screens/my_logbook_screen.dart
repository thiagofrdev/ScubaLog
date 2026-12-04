import 'package:flutter/material.dart';

import '../components/lazy_dive_list.dart';
import '../components/main_scaffold.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';

/// Dives of the logged user, most recent first.
class MyLogbookScreen extends StatelessWidget {
  const MyLogbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = appState.user!.id;

    return MainScaffold(
      title: tr('myLogbookTitle'),
      body: LazyDiveList(
        pageSize: logbookPageSize,
        // Paginated by OFFSET: the logbook is ordered by date, not by id, so
        // the app says how many dives it already has and the server skips them
        loadPage: (loaded) =>
            Api.logbook(userId, loaded.length, logbookPageSize),
        origin: InDisplay.myLogbook,
        loadingMessage: tr('loadingLogbook'),
        empty: _emptyState(context),
        // Extra space at the bottom so the + button does not cover the last card
        bottomPadding: 88,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: tr('newDive'),
        onPressed: () => appState.showDiveForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Inside the list (so pull to refresh works), a bit below the top
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 96, 32, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book, size: 72, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              tr('emptyLogbookTitle'),
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              tr('emptyLogbookText'),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
