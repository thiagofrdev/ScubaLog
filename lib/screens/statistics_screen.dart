import 'package:flutter/material.dart';

import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../components/stat_card.dart';
import '../models/dive.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';

/// Numbers about the logged user's dives. They are calculated from the
/// current list, so they change when a dive is added, edited or deleted.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    await Future.delayed(loadingDelay);
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dives = appState.myDives; // most recent first

    Widget body;
    if (_loading) {
      body = LoadingIndicator(message: tr('loadingStatistics'));
    } else if (dives.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(tr('emptyStatisticsText'), textAlign: TextAlign.center),
        ),
      );
    } else {
      body = _statistics(dives);
    }

    return MainScaffold(title: tr('statisticsTitle'), body: body);
  }

  Widget _statistics(List<Dive> dives) {
    // Totals
    var totalMinutes = 0;
    var totalDepth = 0.0;
    var maxDepth = 0.0;
    for (final dive in dives) {
      totalMinutes += dive.bottomTimeMinutes;
      totalDepth += dive.maxDepthMeters;
      if (dive.maxDepthMeters > maxDepth) maxDepth = dive.maxDepthMeters;
    }
    final averageDepth = totalDepth / dives.length;

    final lastDive = dives.first;
    final favoriteSpot = _mostFrequentLocation(dives);
    final favoriteSpotCount =
        dives.where((dive) => dive.location == favoriteSpot).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _pair(
          StatCard(
            icon: Icons.scuba_diving,
            value: '${dives.length}',
            label: tr('totalDives'),
          ),
          StatCard(
            icon: Icons.timer_outlined,
            value: _formatDuration(totalMinutes),
            label: tr('totalBottomTime'),
          ),
        ),
        const SizedBox(height: 12),
        _pair(
          StatCard(
            icon: Icons.arrow_downward,
            value: formatLength(maxDepth),
            label: tr('maxDepth'),
          ),
          StatCard(
            icon: Icons.straighten,
            value: formatLength(averageDepth, fixedDecimal: true),
            label: tr('averageDepth'),
          ),
        ),
        const SizedBox(height: 12),
        StatCard(
          icon: Icons.event,
          value: formatDate(lastDive.date),
          label: tr('lastDive'),
          detail: lastDive.location,
        ),
        const SizedBox(height: 12),
        StatCard(
          icon: Icons.place_outlined,
          value: favoriteSpot,
          label: tr('favoriteSpot'),
          detail: favoriteSpotCount == 1
              ? tr('oneDive')
              : tr('divesCount', {'count': '$favoriteSpotCount'}),
        ),
      ],
    );
  }

  // Two cards side by side with the same height
  Widget _pair(Widget left, Widget right) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }

  /// 125 minutes -> "2h 5m"
  String _formatDuration(int minutes) {
    return '${minutes ~/ 60}h ${minutes % 60}m';
  }

  /// Location that appears most often. On a tie, the most recent one wins
  /// (the list is sorted from the most recent dive).
  String _mostFrequentLocation(List<Dive> dives) {
    final counts = <String, int>{};
    for (final dive in dives) {
      counts[dive.location] = (counts[dive.location] ?? 0) + 1;
    }

    var best = dives.first.location;
    for (final dive in dives) {
      if (counts[dive.location]! > counts[best]!) best = dive.location;
    }
    return best;
  }
}
