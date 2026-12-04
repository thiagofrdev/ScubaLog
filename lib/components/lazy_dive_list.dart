import 'package:flutter/material.dart';

import '../models/dive.dart';
import '../state_manager.dart';
import '../translations.dart';
import 'dive_card.dart';
import 'error_message.dart';
import 'loading_indicator.dart';

typedef PageLoader = Future<List<Dive>> Function(List<Dive> loaded);

class LazyDiveList extends StatefulWidget {
  final PageLoader loadPage;
  final int pageSize;
  final InDisplay origin;
  final String loadingMessage;
  final Widget? header;
  final Widget empty;
  final bool Function(Dive dive)? show;
  final double bottomPadding;

  const LazyDiveList({
    super.key,
    required this.loadPage,
    required this.pageSize,
    required this.origin,
    required this.loadingMessage,
    required this.empty,
    this.header,
    this.show,
    this.bottomPadding = 8,
  });

  @override
  State<LazyDiveList> createState() => _LazyDiveListState();
}

class _LazyDiveListState extends State<LazyDiveList> {
  final _scrollController = ScrollController();
  final List<Dive> _dives = [];
  bool _loading = false;
  bool _hasMore = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadNextPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_loading || !_hasMore) return;

    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final page = await widget.loadPage(_dives);
      if (!mounted) return;
      setState(() {
        _dives.addAll(page);
        _hasMore = page.length == widget.pageSize;
        _loading = false;
      });
      _fillScreen();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  void _fillScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scrollController.hasClients &&
          _scrollController.position.maxScrollExtent <= 0) {
        _loadNextPage();
      }
    });
  }

  Future<void> _reload() async {
    if (_loading) return;
    setState(() {
      _dives.clear();
      _hasMore = true;
    });
    await _loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    if (_dives.isEmpty && _loading) {
      return LoadingIndicator(message: widget.loadingMessage);
    }
    if (_dives.isEmpty && _error) {
      return ErrorMessage(onRetry: _loadNextPage);
    }

    final show = widget.show;
    final dives = show == null ? _dives : _dives.where(show).toList();
    final header = widget.header;
    final showEmpty = dives.isEmpty && !_hasMore;
    final middleCount = showEmpty ? 1 : dives.length;

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 8, bottom: widget.bottomPadding),
        itemCount: (header != null ? 1 : 0) + middleCount + 1,
        itemBuilder: (context, index) {
          if (header != null) {
            if (index == 0) return header;
            index--;
          }
          if (index == middleCount) return _footer();
          if (showEmpty) return widget.empty;
          return DiveCard(dive: dives[index], origin: widget.origin);
        },
      ),
    );
  }

  Widget _footer() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(tr('serverError'), textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: _loadNextPage,
              icon: const Icon(Icons.refresh),
              label: Text(tr('tryAgain')),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
