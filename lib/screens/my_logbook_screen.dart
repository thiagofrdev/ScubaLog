import 'package:flutter/material.dart';

import '../components/dive_card.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../state_manager.dart';

/// Dives of the logged user, most recent first.
class MyLogbookScreen extends StatefulWidget {
  const MyLogbookScreen({super.key});

  @override
  State<MyLogbookScreen> createState() => _MyLogbookScreenState();
}

class _MyLogbookScreenState extends State<MyLogbookScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDives();
  }

  Future<void> _loadDives() async {
    await Future.delayed(loadingDelay);
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dives = appState.myDives;

    Widget body;
    if (_loading) {
      body = const LoadingIndicator(message: 'Carregando seu logbook...');
    } else if (dives.isEmpty) {
      body = _emptyState(context);
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: dives.length,
        itemBuilder: (context, index) =>
            DiveCard(dive: dives[index], origin: InDisplay.myLogbook),
      );
    }

    return MainScaffold(title: 'Meu Logbook', body: body);
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book, size: 72, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              'Nenhum mergulho registrado',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Seus mergulhos vão aparecer aqui.',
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
