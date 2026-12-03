import 'package:flutter/material.dart';

import '../models/dive.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';
import 'dive_image.dart';

/// Card used in the dive lists (Explore and My Logbook).
class DiveCard extends StatelessWidget {
  final Dive dive;
  final InDisplay origin; // screen to return to when leaving the details

  const DiveCard({super.key, required this.dive, required this.origin});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isFavorite = appState.isFavorite(dive.id);

    return GestureDetector(
      onTap: () => appState.showDetails(dive.id, origin),
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DiveImage(image: dive.image, height: 150),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dive.location,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatDate(dive.date)}  •  '
                          '${formatLength(dive.maxDepthMeters)}  •  '
                          '${dive.bottomTimeMinutes} min',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (dive.diverName != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            tr('byDiver', {'name': dive.diverName!}),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: tr(isFavorite ? 'removeFavorite' : 'addFavorite'),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: colors.primary,
                    ),
                    onPressed: () => toggleFavorite(context, dive.id),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Heart button of the cards and of the details screen. Favoriting needs to
/// know who the user is, so guests go to the login screen.
Future<void> toggleFavorite(BuildContext context, int diveId) async {
  if (!appState.isLoggedIn) {
    appState.showLogin();
    return;
  }
  // Taken before the await, while the context is surely valid
  final messenger = ScaffoldMessenger.of(context);
  final saved = await appState.toggleFavorite(diveId);
  if (!saved) {
    messenger.showSnackBar(SnackBar(content: Text(tr('favoriteError'))));
  }
}
