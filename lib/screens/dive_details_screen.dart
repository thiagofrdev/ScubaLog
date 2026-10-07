import 'package:flutter/material.dart';

import '../components/dive_image.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../models/dive.dart';
import '../state_manager.dart';

/// All the information of the selected dive.
class DiveDetailsScreen extends StatefulWidget {
  const DiveDetailsScreen({super.key});

  @override
  State<DiveDetailsScreen> createState() => _DiveDetailsScreenState();
}

class _DiveDetailsScreenState extends State<DiveDetailsScreen> {
  bool _loading = true;

  // The JSON stores these values in English; here we show them in Portuguese
  static const _gasLabels = {'Air': 'Ar'};
  static const _seaLabels = {
    'Calm': 'Calmo',
    'Moderate': 'Moderado',
    'Rough': 'Agitado',
  };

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
      body = const Center(child: Text('Mergulho não encontrado.'));
    } else {
      body = _details(context, dive);
    }

    return MainScaffold(
      title: 'Detalhes do mergulho',
      onBack: appState.closeDetails,
      actions: [if (dive != null) _favoriteButton(context, dive)],
      body: body,
    );
  }

  Widget _favoriteButton(BuildContext context, Dive dive) {
    final isFavorite = appState.isFavorite(dive.id);

    return IconButton(
      tooltip: isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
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
      _infoRow(Icons.arrow_downward, 'Profundidade máxima',
          '${formatNumber(dive.maxDepthMeters)} m'),
      _infoRow(Icons.timer_outlined, 'Tempo de fundo',
          '${dive.bottomTimeMinutes} min'),
      if (dive.waterTempCelsius != null)
        _infoRow(Icons.thermostat, 'Temperatura da água',
            '${formatNumber(dive.waterTempCelsius!)} °C'),
      if (dive.visibilityMeters != null)
        _infoRow(Icons.visibility_outlined, 'Visibilidade',
            '${formatNumber(dive.visibilityMeters!)} m'),
      if (dive.gasType != null)
        _infoRow(Icons.air, 'Gás',
            _gasLabels[dive.gasType] ?? dive.gasType!),
      if (dive.tankSizeLiters != null)
        _infoRow(Icons.propane_tank_outlined, 'Cilindro',
            '${formatNumber(dive.tankSizeLiters!)} L'),
      if (dive.startPressureBar != null)
        _infoRow(Icons.speed, 'Pressão inicial',
            '${dive.startPressureBar} bar'),
      if (dive.endPressureBar != null)
        _infoRow(Icons.speed, 'Pressão final', '${dive.endPressureBar} bar'),
      if (dive.weightKg != null)
        _infoRow(Icons.fitness_center, 'Lastro',
            '${formatNumber(dive.weightKg!)} kg'),
      if (dive.seaConditions != null)
        _infoRow(Icons.waves, 'Condições do mar',
            _seaLabels[dive.seaConditions] ?? dive.seaConditions!),
      if (dive.buddy != null)
        _infoRow(Icons.people_outline, 'Dupla', dive.buddy!),
      if (dive.equipment != null)
        _infoRow(Icons.backpack_outlined, 'Equipamento', dive.equipment!),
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
                    ? dive.formattedDate
                    : '${dive.formattedDate}  •  $diver',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(child: Column(children: rows)),
              if (dive.notes != null) ...[
                const SizedBox(height: 16),
                Text('Observações', style: textTheme.titleMedium),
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
      leading: Icon(icon),
      title: Text(value),
      subtitle: Text(label),
    );
  }
}
