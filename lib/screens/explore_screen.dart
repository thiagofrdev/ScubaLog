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
    final dives = appState.publicDives;

    return MainScaffold(
      title: tr('exploreTitle'),
      body: _loading
          ? LoadingIndicator(message: tr('loadingDives'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: dives.length,
              itemBuilder: (context, index) =>
                  DiveCard(dive: dives[index], origin: InDisplay.explore),
            ),
    );
  }
}
