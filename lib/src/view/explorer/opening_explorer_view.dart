import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_preferences.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_repository.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_widgets.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

/// Displays an opening explorer for the given position.
///
/// It shows the top moves, games, and recent games for the given position in a list view.
/// By default, the view is scrollable, but it can be disabled by setting [scrollable] to false.
///
/// This widget is meant to be embedded in the analysis, broadcast, and study screens.
///
/// Network requests are throttled: The position is requested immediately,
/// unless the previous one was shown within a short waiting period. The waiting
/// period depends on the kind of interaction (stepping through moves vs
/// interacting directly with the explorer).
class const OpeningExplorerView({
  required final Side pov,
  required final Position position,
  required final void Function(Move) onMoveSelected,
  final Opening? opening,
  final bool scrollable = true,

  /// Whether to display recent and top games in the explorer.
  final bool shouldDisplayGames = true,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<OpeningExplorerView> createState() => _OpeningExplorerState();
}

const _kThrottle = Duration(milliseconds: 350);
const _kThrottleAfterExplorerMove = Duration(milliseconds: 50);

typedef _Request = ({String fen, Variant variant});

_Request _requestOf(Position position) =>
    (fen: position.fen, variant: Variant.fromRule(position.rule));

class _OpeningExplorerState() extends ConsumerState<OpeningExplorerView> {
  // Variant is part of the key because the same FEN string can be queried
  // against different explorer datasets.
  final Map<({String fen, Variant variant, OpeningExplorerPrefs prefs}), OpeningExplorerEntry>
  cache = {};

  /// Last explorer content shown, displayed under a loading indicator while the new content is
  /// being fetched.
  List<Widget>? lastExplorerWidgets;

  /// The position requested from the explorer, which lags behind the shown one while throttled.
  late _Request _requested = _requestOf(widget.position);

  /// Active during the wait after a position was shown.
  Timer? _throttleTimer;

  /// Whether the last move was selected in the explorer.
  bool _isExplorerMove = false;

  @override
  void didUpdateWidget(OpeningExplorerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final request = _requestOf(widget.position);
    if (request == _requestOf(oldWidget.position)) return;

    final isThrottled = _throttleTimer?.isActive ?? false;
    _throttleTimer?.cancel();
    if (!isThrottled) _requested = request;
    _throttleTimer = Timer(_isExplorerMove ? _kThrottleAfterExplorerMove : _kThrottle, () {
      if (mounted && _requested != request) setState(() => _requested = request);
    });
    _isExplorerMove = false;
  }

  @override
  void dispose() {
    _throttleTimer?.cancel();
    super.dispose();
  }

  void _onExplorerMoveSelected(Move move) {
    _isExplorerMove = true;
    widget.onMoveSelected(move);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.position.ply >= 50) {
      return _buildListView(children: [ExplorerMessage(context.l10n.maxDepthReached)]);
    }

    final isOnline = ref.watch(isDeviceOnlineProvider);
    if (!isOnline) {
      return _buildListView(
        children: [ExplorerMessage(context.l10n.mobileOpeningExplorerNotAvailableOffline)],
      );
    }

    final prefs = ref.watch(openingExplorerPreferencesProvider);
    final isLoggedIn = ref.watch(isLoggedInProvider);
    final variant = Variant.fromRule(widget.position.rule);

    final db = prefs.effectiveDb(isLoggedIn: isLoggedIn, variant: variant);
    if (db == null) {
      return _buildListView(children: [ExplorerMessage(context.l10n.youNeedAnAccountToDoThat)]);
    }
    if (db == OpeningDatabase.player && prefs.playerDb.username == null) {
      return _buildListView(
        children: [const ExplorerMessage('Select a Lichess player in the settings.')],
      );
    }

    final request = (fen: widget.position.fen, variant: variant);
    final cacheKey = (fen: widget.position.fen, variant: variant, prefs: prefs.copyWith(db: db));
    final cacheOpeningExplorer = cache[cacheKey];
    final isThrottled = _requested != request;
    final openingExplorerAsync = cacheOpeningExplorer != null
        ? AsyncValue.data((entry: cacheOpeningExplorer, isIndexing: false))
        : isThrottled
        ? const AsyncValue<({OpeningExplorerEntry entry, bool isIndexing})?>.loading()
        : ref.watch(openingExplorerProvider(request));

    if (cacheOpeningExplorer == null && !isThrottled) {
      ref.listen(openingExplorerProvider(request), (_, curAsync) {
        curAsync.whenData((cur) {
          if (cur != null && !cur.isIndexing) {
            cache[cacheKey] = cur.entry;
          }
        });
      });
    }

    switch (openingExplorerAsync) {
      case AsyncData(:final value):
        if (value == null) {
          return _buildListView(isLoading: true, children: lastExplorerWidgets ?? _loadingChildren);
        }

        final topGames = value.entry.topGames;
        final recentGames = value.entry.recentGames;

        final ply = widget.position.ply;

        final children = [
          OpeningExplorerMoveTable(
            moves: value.entry.moves,
            whiteWins: value.entry.white,
            draws: value.entry.draws,
            blackWins: value.entry.black,
            onMoveSelected: _onExplorerMoveSelected,
            isIndexing: value.isIndexing,
          ),
          if (widget.shouldDisplayGames && topGames != null && topGames.isNotEmpty) ...[
            OpeningExplorerHeaderTile(
              key: const Key('topGamesHeader'),
              child: Text(context.l10n.topGames),
            ),
            ...List.generate(topGames.length, (int index) {
              return OpeningExplorerGameTile(
                pov: widget.pov,
                key: Key('top-game-${topGames.get(index).id}'),
                game: topGames.get(index),
                color: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
                ply: ply,
              );
            }, growable: false),
          ],
          if (widget.shouldDisplayGames && recentGames != null && recentGames.isNotEmpty) ...[
            OpeningExplorerHeaderTile(
              key: const Key('recentGamesHeader'),
              child: Text(context.l10n.recentGames),
            ),
            ...List.generate(recentGames.length, (int index) {
              return OpeningExplorerGameTile(
                pov: widget.pov,
                key: Key('recent-game-${recentGames.get(index).id}'),
                game: recentGames.get(index),
                color: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
                ply: ply,
              );
            }, growable: false),
          ],
        ];

        return _buildListView(children: children);
      case AsyncError(:final error):
        debugPrint('SEVERE: [OpeningExplorerView] could not load opening explorer data; $error');
        final message = ref.watch(isDeviceOnlineProvider)
            ? 'Could not load opening explorer data.'
            : context.l10n.mobileOpeningExplorerNotAvailableOffline;
        return _buildListView(children: [ExplorerMessage(message)]);
      case _:
        return _buildListView(isLoading: true, children: lastExplorerWidgets ?? _loadingChildren);
    }
  }

  static const List<Widget> _loadingChildren = [
    Shimmer(child: ShimmerLoading(isLoading: true, child: OpeningExplorerMoveTable.loading())),
  ];

  /// Builds the explorer list, always prepending the [OpeningNameHeader] (when
  /// an opening is known) so the opening name stays visible in every state.
  ///
  /// Unless [isLoading], the [children] are kept to be shown while the next position loads, whether
  /// they show data, an error or a message.
  Widget _buildListView({required List<Widget> children, bool isLoading = false}) {
    if (!isLoading) lastExplorerWidgets = children;
    return _ExplorerListView(
      scrollable: widget.scrollable,
      isLoading: isLoading,
      children: [
        if (widget.opening != null) OpeningNameHeader(opening: widget.opening!),
        ...children,
      ],
    );
  }
}

class const _ExplorerListView({
  required final List<Widget> children,
  required final bool isLoading,
  required final bool scrollable,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final loadingOverlay = Positioned.fill(
      child: IgnorePointer(
        ignoring: !isLoading,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          curve: Curves.fastOutSlowIn,
          opacity: isLoading ? 0.20 : 0.0,
          child: ColoredBox(color: brightness == Brightness.dark ? Colors.black : Colors.white),
        ),
      ),
    );

    return Stack(
      children: [
        if (scrollable)
          ListView(
            // Scrolls under a bar floating over it.
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: children,
          )
        else
          ListBody(children: children),
        loadingOverlay,
      ],
    );
  }
}
