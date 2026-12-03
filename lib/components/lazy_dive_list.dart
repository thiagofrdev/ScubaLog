import 'package:flutter/material.dart';

import '../models/dive.dart';
import '../state_manager.dart';
import '../translations.dart';
import 'dive_card.dart';
import 'error_message.dart';
import 'loading_indicator.dart';

/// Asks the back-end for the next page. [loaded] has the dives received so
/// far, so each screen decides how to continue: Explore sends the id of the
/// last dive (cursor) and My Logbook sends how many arrived (offset).
typedef PageLoader = Future<List<Dive>> Function(List<Dive> loaded);

/// List of dives with lazy-loading: it starts with one page and asks for the
/// next one when the user scrolls near the end. Pulling down reloads it.
class LazyDiveList extends StatefulWidget {
  final PageLoader loadPage;
  final int pageSize;
  final InDisplay origin; // screen to return to when leaving the details
  final String loadingMessage;
  final Widget? header; // first item of the list (banner, filter...)
  final Widget empty; // shown when the server has no dive to show
  // Hides dives without asking the server again (e.g. a dive unfavorited
  // while the "favorites only" filter is on)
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
  final List<Dive> _dives = []; // every dive received so far
  bool _loading = false;
  bool _hasMore = true; // false when the server sent its last page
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

  /// Called on every scroll: near the end of the list (less than 300 pixels
  /// left), the next page is requested.
  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    // Only one request at a time, and none after the last page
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
        // A page smaller than the size asked means there is nothing more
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

  /// If the pages received do not fill the screen yet, there is nothing to
  /// scroll (and _onScroll is never called), so the next page is loaded now.
  void _fillScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scrollController.hasClients &&
          _scrollController.position.maxScrollExtent <= 0) {
        _loadNextPage();
      }
    });
  }

  /// Pull to refresh: forgets the dives and starts again from the first page.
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
    // First page: the whole screen shows the loading or the error
    if (_dives.isEmpty && _loading) {
      return LoadingIndicator(message: widget.loadingMessage);
    }
    if (_dives.isEmpty && _error) {
      return ErrorMessage(onRetry: _loadNextPage);
    }

    final show = widget.show;
    final dives = show == null ? _dives : _dives.where(show).toList();
    final header = widget.header;
    // The empty message takes the place of the cards
    final showEmpty = dives.isEmpty && !_hasMore;
    final middleCount = showEmpty ? 1 : dives.length;

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        controller: _scrollController,
        // Lets the user pull to refresh even when the list is short
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 8, bottom: widget.bottomPadding),
        // [header] + cards (or the empty message) + footer
        itemCount: (header != null ? 1 : 0) + middleCount + 1,
        // Only the items that appear on the screen are built
        itemBuilder: (context, index) {
          if (header != null) {
            if (index == 0) return header;
            index--; // the header took the first position
          }
          if (index == middleCount) return _footer();
          if (showEmpty) return widget.empty;
          return DiveCard(dive: dives[index], origin: widget.origin);
        },
      ),
    );
  }

  /// End of the list: loading the next page, an error, or nothing.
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
