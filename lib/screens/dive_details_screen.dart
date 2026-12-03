import 'package:flutter/material.dart';

import '../components/dive_card.dart';
import '../components/dive_image.dart';
import '../components/error_message.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../components/stat_card.dart';
import '../models/dive.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';

/// All the information of the selected dive.
class DiveDetailsScreen extends StatefulWidget {
  const DiveDetailsScreen({super.key});

  @override
  State<DiveDetailsScreen> createState() => _DiveDetailsScreenState();
}

class _DiveDetailsScreenState extends State<DiveDetailsScreen> {
  Dive? _dive;
  bool _loading = true;
  bool _error = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadDive();
  }

  /// Asks the dives service for the selected dive. It is always read again,
  /// so the screen shows the changes made in the form.
  Future<void> _loadDive() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final dive = await Api.dive(appState.selectedDiveId);
      if (!mounted) return;
      setState(() {
        _dive = dive; // null if it does not exist anymore
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dive = _dive;

    Widget body;
    if (_loading) {
      body = const LoadingIndicator();
    } else if (_error) {
      body = ErrorMessage(onRetry: _loadDive);
    } else if (dive == null) {
      body = Center(child: Text(tr('diveNotFound')));
    } else {
      body = _details(context, dive);
    }

    return MainScaffold(
      title: tr('detailsTitle'),
      onBack: appState.closeDetails,
      actions: [if (dive != null && !_loading) _favoriteButton(context, dive)],
      body: body,
    );
  }

  Widget _favoriteButton(BuildContext context, Dive dive) {
    final isFavorite = appState.isFavorite(dive.id);

    return IconButton(
      tooltip: tr(isFavorite ? 'removeFavorite' : 'addFavorite'),
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      onPressed: () => toggleFavorite(context, dive.id),
    );
  }

  Widget _details(BuildContext context, Dive dive) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Public dives have a diver name; the user's own dives belong to them
    final diver = dive.diverName ?? appState.user?.name;
    // Only the owner can change the dive (public dives have no owner)
    final isOwner = dive.ownerId != null && dive.ownerId == appState.user?.id;

    // Only the optional fields that were filled are shown
    final rows = <Widget>[
      if (dive.waterTempCelsius != null)
        _infoRow(Icons.thermostat, tr('waterTemp'),
            formatTemperature(dive.waterTempCelsius!)),
      if (dive.visibilityMeters != null)
        _infoRow(Icons.visibility_outlined, tr('visibility'),
            formatLength(dive.visibilityMeters!)),
      if (dive.gasType != null)
        _infoRow(Icons.air, tr('gas'), trValue('gas', dive.gasType!)),
      if (dive.tankSizeLiters != null)
        _infoRow(Icons.propane_tank_outlined, tr('tankSize'),
            formatTankSize(dive.tankSizeLiters!)),
      if (dive.startPressureBar != null)
        _infoRow(Icons.speed, tr('startPressure'),
            formatPressure(dive.startPressureBar!)),
      if (dive.endPressureBar != null)
        _infoRow(Icons.speed, tr('endPressure'),
            formatPressure(dive.endPressureBar!)),
      if (dive.weightKg != null)
        _infoRow(Icons.fitness_center, tr('weight'),
            formatWeight(dive.weightKg!)),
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
              if (isOwner) ...[
                const SizedBox(height: 12),
                _ownerActions(dive),
              ],
              const SizedBox(height: 16),
              // The two required numbers get a highlight, side by side
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.arrow_downward,
                        value: formatLength(dive.maxDepthMeters),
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

  Widget _ownerActions(Dive dive) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: _deleting ? null : () => appState.showDiveForm(dive: dive),
          icon: const Icon(Icons.edit_outlined),
          label: Text(tr('edit')),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: _deleting ? null : () => _confirmDelete(dive),
          style: TextButton.styleFrom(foregroundColor: colors.error),
          icon: _deleting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.delete_outline),
          label: Text(tr('delete')),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(Dive dive) async {
    final colors = Theme.of(context).colorScheme;

    // showDialog returns the value passed to Navigator.pop: true = delete.
    // (Navigator is used only to close dialogs; screens change through the
    // state manager.)
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: Text(tr('deleteTitle')),
        content: Text(tr('deleteMessage', {'location': dive.location})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Taken before the await and the screen change, to show the message
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _deleting = true;
    });
    try {
      await Api.deleteDive(dive);
      appState.diveDeleted(dive.id);
      messenger.showSnackBar(SnackBar(content: Text(tr('diveDeleted'))));
    } catch (_) {
      if (mounted) {
        setState(() {
          _deleting = false;
        });
      }
      messenger.showSnackBar(SnackBar(content: Text(tr('deleteError'))));
    }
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
