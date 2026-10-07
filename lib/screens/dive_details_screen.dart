import 'package:flutter/material.dart';

import '../components/dive_image.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../components/stat_card.dart';
import '../models/dive.dart';
import '../state_manager.dart';
import '../translations.dart';

/// All the information of the selected dive.
class DiveDetailsScreen extends StatefulWidget {
  const DiveDetailsScreen({super.key});

  @override
  State<DiveDetailsScreen> createState() => _DiveDetailsScreenState();
}

class _DiveDetailsScreenState extends State<DiveDetailsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDive();
  }

  Future<void> _loadDive() async {
    await Future.delayed(loadingDelay);
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dive = appState.selectedDive;

    Widget body;
    if (_loading) {
      body = const LoadingIndicator();
    } else if (dive == null) {
      body = Center(child: Text(tr('diveNotFound')));
    } else {
      body = _details(context, dive);
    }

    return MainScaffold(
      title: tr('detailsTitle'),
      onBack: appState.closeDetails,
      actions: [if (dive != null) _favoriteButton(context, dive)],
      body: body,
    );
  }

  Widget _favoriteButton(BuildContext context, Dive dive) {
    final isFavorite = appState.isFavorite(dive.id);

    return IconButton(
      tooltip: tr(isFavorite ? 'removeFavorite' : 'addFavorite'),
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      onPressed: () {
        if (appState.isLoggedIn) {
          appState.toggleFavorite(dive.id);
        } else {
          appState.showLogin();
        }
      },
    );
  }

  Widget _details(BuildContext context, Dive dive) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Public dives have a diver name; the user's own dives belong to them
    final diver = dive.diverName ?? appState.user?.name;

    // Only the optional fields that were filled are shown
    final rows = <Widget>[
      if (dive.waterTempCelsius != null)
        _infoRow(Icons.thermostat, tr('waterTemp'),
            '${formatNumber(dive.waterTempCelsius!)} °C'),
      if (dive.visibilityMeters != null)
        _infoRow(Icons.visibility_outlined, tr('visibility'),
            '${formatNumber(dive.visibilityMeters!)} m'),
      if (dive.gasType != null)
        _infoRow(Icons.air, tr('gas'), trValue('gas', dive.gasType!)),
      if (dive.tankSizeLiters != null)
        _infoRow(Icons.propane_tank_outlined, tr('tankSize'),
            '${formatNumber(dive.tankSizeLiters!)} L'),
      if (dive.startPressureBar != null)
        _infoRow(Icons.speed, tr('startPressure'),
            '${dive.startPressureBar} bar'),
      if (dive.endPressureBar != null)
        _infoRow(Icons.speed, tr('endPressure'), '${dive.endPressureBar} bar'),
      if (dive.weightKg != null)
        _infoRow(Icons.fitness_center, tr('weight'),
            '${formatNumber(dive.weightKg!)} kg'),
      if (dive.seaConditions != null)
        _infoRow(Icons.waves, tr('seaConditions'),
            trValue('sea', dive.seaConditions!)),
      if (dive.buddy != null)
        _infoRow(Icons.people_outline, tr('buddy'), dive.buddy!),
      if (dive.equipment != null)
        _infoRow(Icons.backpack_outlined, tr('equipment'), dive.equipment!),
    ];

    return ListView(
      children: [
        DiveImage(image: dive.image, height: 220),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dive.location, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                diver == null
                    ? formatDate(dive.date)
                    : '${formatDate(dive.date)}  •  $diver',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              // The two required numbers get a highlight, side by side
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.arrow_downward,
                        value: '${formatNumber(dive.maxDepthMeters)} m',
                        label: tr('maxDepth'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.timer_outlined,
                        value: '${dive.bottomTimeMinutes} min',
                        label: tr('bottomTime'),
                      ),
                    ),
                  ],
                ),
              ),
              if (rows.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(children: rows),
                  ),
                ),
              ],
              if (dive.notes != null) ...[
                const SizedBox(height: 16),
                Text(tr('notes'), style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(dive.notes!, style: textTheme.bodyLarge),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // Value on top and the label below, so long texts can wrap
  Widget _infoRow(IconData icon, String label, String value) {
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Icon(icon),
      title: Text(value, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text(label),
    );
  }
}
