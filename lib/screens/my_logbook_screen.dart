import 'package:flutter/material.dart';

import '../components/dive_card.dart';
import '../components/error_message.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../models/dive.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';

/// Dives of the logged user, most recent first.
class MyLogbookScreen extends StatefulWidget {
  const MyLogbookScreen({super.key});

  @override
  State<MyLogbookScreen> createState() => _MyLogbookScreenState();
}

class _MyLogbookScreenState extends State<MyLogbookScreen> {
  List<Dive> _dives = [];
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadDives();
  }

  /// Asks the dives service for the logged user's dives (most recent first).
  Future<void> _loadDives() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final dives = await Api.logbook(appState.user!.id, 0, 100);
      if (!mounted) return;
      setState(() {
        _dives = dives;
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
    final dives = _dives;

    Widget body;
    if (_loading) {
      body = LoadingIndicator(message: tr('loadingLogbook'));
    } else if (_error) {
      body = ErrorMessage(onRetry: _loadDives);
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
