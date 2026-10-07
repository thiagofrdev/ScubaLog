import 'package:flutter/material.dart';

import '../components/dive_card.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../state_manager.dart';
import '../translations.dart';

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
      body = LoadingIndicator(message: tr('loadingLogbook'));
    } else if (dives.isEmpty) {
      body = _emptyState(context);
    } else {
      body = ListView.builder(
        // Extra space at the bottom so the + button does not cover the last card
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        itemCount: dives.length,
        itemBuilder: (context, index) =>
            DiveCard(dive: dives[index], origin: InDisplay.myLogbook),
      );
    }

    return MainScaffold(
      title: tr('myLogbookTitle'),
      body: body,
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

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
