import 'package:flutter/material.dart';

import '../components/error_message.dart';
import '../components/loading_indicator.dart';
import '../components/main_scaffold.dart';
import '../components/stat_card.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';

/// Numbers about the logged user's dives, calculated by the statistics
/// service, so they include every dive (the logbook arrives in pages).
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, dynamic>? _statistics;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final statistics = await Api.statistics(appState.user!.id);
      if (!mounted) return;
      setState(() {
        _statistics = statistics;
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
    Widget body;
    if (_loading) {
      body = LoadingIndicator(message: tr('loadingStatistics'));
    } else if (_error) {
      body = ErrorMessage(onRetry: _loadStatistics);
    } else if (_statistics!['totalDives'] == 0) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(tr('emptyStatisticsText'), textAlign: TextAlign.center),
        ),
      );
    } else {
      body = _cards(_statistics!);
    }

    return MainScaffold(title: tr('statisticsTitle'), body: body);
  }

  /// [statistics] is the JSON of the service, e.g.
  /// {"totalDives": 7, "totalBottomMinutes": 310, "maxDepthMeters": 24.0,
  ///  "averageDepthMeters": 16.0, "lastDive": {"date": ..., "location": ...},
  ///  "favoriteSpot": {"location": ..., "count": 2}}
  Widget _cards(Map<String, dynamic> statistics) {
    final int favoriteSpotCount = statistics['favoriteSpot']['count'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _pair(
          StatCard(
            icon: Icons.scuba_diving,
            value: '${statistics['totalDives']}',
            label: tr('totalDives'),
          ),
          StatCard(
            icon: Icons.timer_outlined,
            value: _formatDuration(statistics['totalBottomMinutes']),
            label: tr('totalBottomTime'),
          ),
        ),
        const SizedBox(height: 12),
        _pair(
          StatCard(
            icon: Icons.arrow_downward,
            value: formatLength(_toDouble(statistics['maxDepthMeters'])),
            label: tr('maxDepth'),
          ),
          StatCard(
            icon: Icons.straighten,
            value: formatLength(
              _toDouble(statistics['averageDepthMeters']),
              fixedDecimal: true,
            ),
            label: tr('averageDepth'),
          ),
        ),
        const SizedBox(height: 12),
        StatCard(
          icon: Icons.event,
          value: formatDate(statistics['lastDive']['date']),
          label: tr('lastDive'),
          detail: statistics['lastDive']['location'],
        ),
        const SizedBox(height: 12),
        StatCard(
          icon: Icons.place_outlined,
          value: statistics['favoriteSpot']['location'],
          label: tr('favoriteSpot'),
          detail: favoriteSpotCount == 1
              ? tr('oneDive')
              : tr('divesCount', {'count': '$favoriteSpotCount'}),
        ),
      ],
    );
  }

  // In JSON, "24" is read as int and "24.5" as double
  double _toDouble(dynamic value) => (value as num).toDouble();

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
}
