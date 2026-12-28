import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/challenge_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_player_results_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_round_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/practice/practice_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/study/study_screen.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:logging/logging.dart';
import 'package:url_launcher/url_launcher.dart';

final _logger = Logger('AppLinks');

// Deeplink host/path for the iOS daily-puzzle widget tap.
// Must stay in sync with Deeplinks.swift in the iOS widget extension.
const _kDailyPuzzleDeeplinkHost = 'training';
const _kDailyPuzzleDeeplinkPath = 'daily';

final appLinksServiceProvider = Provider<AppLinksService>((ref) {
  final service = AppLinksService(ref);
  ref.onDispose(() => service.dispose());
  return service;
});

class AppLinksService(final Ref ref, {AppLinks? appLinks}) {
  /// Creates the service. [appLinks] is injectable so tests can supply a fake
  /// in place of the real (singleton, platform-channel backed) [AppLinks].
  this;

  final AppLinks _appLinks = appLinks ?? AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  Future<void> start() async {
    // app_links' uriLinkStream emits the link that cold-started the app as its
    // first event, followed by any links received while the app is running, so a
    // single subscription covers both. (Also calling getInitialLink() would
    // deliver the cold-start link a second time, running its side effects twice.)
    var isColdStart = true;
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      if (isColdStart) {
        isColdStart = false;
        // The cold-start link can arrive before the first frame, so defer until
        // the navigator is ready. Push without a transition — the user launched
        // the app via this link so the target screen should just be there.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(_handleUriLogged(uri, animated: false));
        });
      } else {
        // Links received while the app is already running get a normal transition.
        unawaited(_handleUriLogged(uri, animated: true));
      }
    });
  }

  Future<void> _handleUriLogged(Uri uri, {required bool animated}) async {
    try {
      await _handleUri(uri, animated: animated);
    } catch (e, st) {
      _logger.severe('Error handling app link:', e, st);
    }
  }

  Future<void> _handleUri(Uri uri, {required bool animated}) async {
    // File links are handled by the sharing intent logic, so we can ignore them here.
    if (uri.scheme == 'file' || uri.scheme == 'content') {
      return;
    }
    // Shared PGN deeplinks (from the iOS Share Extension) are handled natively by
    // SharePlugin, which reads the PGN from the shared App Group container.
    if (uri.scheme == kLichessCustomUriSchemeName && uri.host == 'shared-pgn') {
      return;
    }
    if (uri.scheme == kLichessCustomUriSchemeName && uri.host == 'open-web') {
      _handleOpenWebLink(uri);
      return;
    }
    final context = ref.read(currentNavigatorKeyProvider).currentContext;
    if (uri.scheme == kLichessCustomUriSchemeName &&
        uri.host == _kDailyPuzzleDeeplinkHost &&
        uri.pathSegments.firstOrNull == _kDailyPuzzleDeeplinkPath) {
      if (context != null && context.mounted) {
        await handleDailyPuzzleLink(
          context,
          uri.pathSegments.elementAtOrNull(1),
          animated: animated,
        );
      }
      return;
    }
    if (context != null && context.mounted) {
      // For app deep links, we don't want to allow falling back to the browser as it might trigger an infinite loop if the app isn't properly handling the link
      await handleAppLink(context, uri, animated: animated, allowBrowserFallback: false);
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }

  /// Resolves an app link [Uri] to one or more corresponding [Route]s.
  Future<List<Route<dynamic>>?> resolveAppLinkUri(BuildContext context, Uri appLinkUri) async {
    if (appLinkUri.pathSegments.isEmpty) return null;
    _logger.info('Resolving app link: $appLinkUri');
    switch (appLinkUri.pathSegments[0]) {
      case 'study':
        final id = appLinkUri.pathSegments.getOrNull(1);
        if (id == null || id.isEmpty) return null;
        final chapter = appLinkUri.pathSegments.getOrNull(2);
        return [
          StudyScreen.buildRoute((
            id: StudyId(id),
            initialChapter: chapter != null ? StudyChapterId(chapter) : null,
          )),
        ];
      case 'broadcast':
        final id = appLinkUri.pathSegments.getOrNull(3);
        if (id == null || id.isEmpty) return null;
        final roundId = BroadcastRoundId(id);
        if (appLinkUri.pathSegments.length > 4) {
          final gameId = BroadcastGameId(appLinkUri.pathSegments[4]);
          return [
            BroadcastRoundScreenLoading.buildRoute(roundId, initialTab: BroadcastRoundTab.boards),
            BroadcastGameScreen.buildRoute(roundId: roundId, gameId: gameId),
          ];
        } else {
          final fragment = appLinkUri.fragment;
          final tab = BroadcastRoundTab.tabOrNullFromString(fragment.split('/').first);
          if (tab == BroadcastRoundTab.players && fragment.length > 'players/'.length) {
            final playerId = Uri.decodeComponent(fragment.substring('players/'.length));
            return [
              BroadcastRoundScreenLoading.buildRoute(
                roundId,
                initialTab: BroadcastRoundTab.players,
              ),
              BroadcastPlayerResultsScreenLoading.buildRoute(roundId, playerId),
            ];
          }
          return [BroadcastRoundScreenLoading.buildRoute(roundId, initialTab: tab)];
        }
      case 'tournament':
        final id = appLinkUri.pathSegments.getOrNull(1);
        if (id == null || id.isEmpty) return null;
        final tournamentId = TournamentId(id);
        final playerName = appLinkUri.queryParameters['player'];
        final playerId = playerName != null ? UserId.fromUserName(playerName) : null;
        return [TournamentScreen.buildRoute(tournamentId, initialPlayerId: playerId)];
      case 'training':
        final id = appLinkUri.pathSegments.getOrNull(1);
        return [
          PuzzleScreen.buildRoute(
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
            puzzleId: id != null ? PuzzleId(id) : null,
            openCasual: id != null,
          ),
        ];
      case 'practice' when appLinkUri.pathSegments.length == 1:
        return [PracticeScreen.buildRoute()];
      case 'analysis':
        final options = _analysisOptionsFromLink(appLinkUri);
        return options != null ? [AnalysisScreen.buildRoute(options)] : null;
      case 'editor':
        final orientation = appLinkUri.queryParameters['color'] == 'black'
            ? Side.black
            : Side.white;
        final fen = appLinkUri.pathSegments.sublist(1).join('/').replaceAll('_', ' ').trim();
        String? initialFen;
        if (fen.isNotEmpty) {
          try {
            Setup.parseFen(fen);
            initialFen = fen;
          } catch (_) {
            if (context.mounted) {
              showSnackBar(context, 'Invalid FEN: $fen', type: SnackBarType.error);
            }
          }
        }
        return [
          BoardEditorScreen.buildRoute((
            initialVariant: Variant.standard,
            initialFen: initialFen,
            initialOrientation: orientation,
          )),
        ];
      case 'tv':
        if (appLinkUri.pathSegments.length < 2) return null;
        final channel = TvChannel.nameMap.entryOrNull(appLinkUri.pathSegments[1]);
        if (channel != null) {
          return [TvScreen.buildRoute(channel: channel.value)];
        } else {
          if (!context.mounted) return null;
          showSnackBar(
            context,
            'Invalid TV channel: ${appLinkUri.pathSegments[1]}',
            type: SnackBarType.error,
          );
          return [];
        }
      case '@':
        final isTv = appLinkUri.pathSegments.getOrNull(2) == 'tv';
        if (appLinkUri.pathSegments.length > 2 && !isTv) {
          return null;
        }
        try {
          final user = await ref
              .read(userRepositoryProvider)
              .getUser(UserId.fromUserName(appLinkUri.pathSegments[1]));
          if (!context.mounted) return null;

          return isTv
              ? [TvScreen.buildRoute(user: user.lightUser)]
              : [UserOrProfileScreen.buildRoute(user.lightUser)];
        } catch (e) {
          if (!context.mounted) return null;
          showSnackBar(
            context,
            'Cannot find user ${appLinkUri.pathSegments[1]}',
            type: SnackBarType.error,
          );
          return [];
        }
      // This might be a challenge or a game link. There's currently no API endpoint that resolves
      // both games and challenges at the same time, so check if it's a game link first, and if
      // that fails, we later check if it's a challenge link.
      case 'game':
        final gameRoutes = await _tryResolveGameLink(context, appLinkUri);
        if (gameRoutes != null) return gameRoutes;
      // Legacy /gameid link, which lila still redirects to /game/gameid. It comes after the other
      // cases so that a known route such as /training/white is never taken for a game.
      case _ when _isLegacyGameLink(appLinkUri):
        return await _tryResolveGameLink(
          context,
          appLinkUri.replace(pathSegments: ['game', ...appLinkUri.pathSegments]),
        );
    }

    return null;
  }

  /// Handles an `org.lichess.mobile://open-web?url=...` link (e.g. from the platform widget)
  /// by opening the encoded URL in the platform in-app browser.
  void _handleOpenWebLink(Uri uri) {
    final target = uri.queryParameters['url'];
    if (target != null) {
      final targetUri = Uri.tryParse(target);
      if (targetUri != null) {
        launchUrl(targetUri, mode: LaunchMode.inAppBrowserView);
      }
    }
  }

  /// Opens the native daily-puzzle screen (same path as tapping the daily-puzzle
  /// card on the puzzle tab) in response to `org.lichess.mobile://training/daily`
  /// or `org.lichess.mobile://training/daily/{id}` deeplinks emitted by the iOS
  /// home-screen widget.
  ///
  /// Always fetches the current daily puzzle first (cached, so no extra request
  /// in the common case). When [puzzleId] matches today's daily, it is used
  /// directly. When it differs (widget cached a stale id), that specific puzzle
  /// is fetched but NOT flagged as the daily so the user isn't confused when
  /// navigating back to the puzzle tab.
  @visibleForTesting
  Future<void> handleDailyPuzzleLink(
    BuildContext context,
    String? puzzleId, {
    bool animated = true,
  }) async {
    try {
      Puzzle puzzle;
      final dailyPuzzle = await ref.read(dailyPuzzleProvider.future);
      if (puzzleId == null || dailyPuzzle.puzzle.id == PuzzleId(puzzleId)) {
        puzzle = dailyPuzzle;
      } else {
        // Widget cached a different puzzle than today's daily — fetch it, but don't mark as daily
        // to avoid confusing the user.
        try {
          puzzle = await ref.read(puzzleRepositoryProvider).fetch(PuzzleId(puzzleId));
        } catch (e, st) {
          _logger.info('Failed to load widget puzzle id $puzzleId, falling back:', e, st);
          puzzle = dailyPuzzle;
        }
      }
      if (!context.mounted) return;
      final route = PuzzleScreen.buildRoute(
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        puzzle: puzzle,
      );
      await _pushDeepLinkRoute(
        Navigator.of(context, rootNavigator: true),
        route,
        animated: animated,
      );
    } catch (e, st) {
      _logger.severe('Failed to open daily puzzle from widget:', e, st);
    }
  }

  Future<bool> _tryResolveChallengeLink(BuildContext context, Uri appLinkUri) async {
    if (appLinkUri.pathSegments.firstOrNull != 'game') return false;
    try {
      final challengeId = ChallengeId(appLinkUri.pathSegments[1]);
      if (!challengeId.isValid) return false;
      final challenge = await ref.read(challengeRepositoryProvider).show(challengeId);
      if (!context.mounted) return false;

      ref.read(challengeServiceProvider).showConfirmDialog(context, challenge, fromLink: true);

      return true;
    } catch (e, st) {
      _logger.info('Not a challenge link:', e, st);
    }
    return false;
  }

  /// Reads the analysis board options of a lichess.org `/analysis` link, like lila's
  /// `UserAnalysis` controller does:
  ///
  /// - `/analysis`: the analysis board;
  /// - `/analysis/{variant}` and `/analysis/{variant}/{fen}`: a variant, from its initial position
  ///   or from the given one;
  /// - `/analysis/{fen}`, or `/analysis?fen={fen}`: a standard position;
  /// - `/analysis/pgn/{pgn}`: a game, with the spaces of the PGN written as `_` or `+`.
  ///
  /// A FEN in a link keeps its rank separators as path segments and writes its spaces as `_`.
  /// `?color=white|black` sets the orientation, which otherwise is the side to move of the
  /// position, or white.
  ///
  /// Returns null when the link has no valid position, so that it opens in the browser.
  static AnalysisOptions? _analysisOptionsFromLink(Uri appLinkUri) {
    final colorParam = appLinkUri.queryParameters['color'];
    final orientation = Side.values.firstWhereOrNull((side) => side.name == colorParam);
    final args = appLinkUri.pathSegments.sublist(1);

    if (args.firstOrNull == 'pgn') {
      final pgn = args.skip(1).join('/').replaceAll(RegExp('[_+]'), ' ').trim();
      if (pgn.isEmpty) return null;
      final rule = Rule.fromPgn(PgnGame.parsePgn(pgn).headers['Variant']);
      return AnalysisOptions.pgn(
        id: const StringId('app_link_analysis'),
        orientation: orientation ?? .white,
        pgn: pgn,
        isComputerAnalysisAllowed: true,
        variant: rule != null ? Variant.fromRule(rule) : .standard,
      );
    }

    // lila analyses a "from position" link as a standard one.
    final variant = switch (args.isNotEmpty ? Variant.nameMap[args.first] : null) {
      Variant.fromPosition => Variant.standard,
      final linkVariant => linkVariant,
    };
    final fenSegments = variant != null ? args.skip(1) : args;
    final fen =
        (fenSegments.isNotEmpty ? fenSegments.join('/') : appLinkUri.queryParameters['fen'] ?? '')
            .replaceAll('_', ' ')
            .trim();

    if (fen.isEmpty && (variant == null || variant == .standard)) {
      return AnalysisOptions.standalone(variant: .standard, orientation: orientation ?? .white);
    }

    final analysisVariant = variant ?? .standard;
    final Position position;
    try {
      position = fen.isEmpty
          ? Position.initialPosition(analysisVariant.rule)
          : Position.setupPosition(analysisVariant.rule, Setup.parseFen(fen));
    } catch (e) {
      _logger.info('Invalid analysis link position: $fen', e);
      return null;
    }

    return AnalysisOptions.pgn(
      id: const StringId('app_link_analysis'),
      orientation: orientation ?? (fen.isEmpty ? .white : position.turn),
      pgn: PgnGame(
        headers: {if (fen.isNotEmpty) 'FEN': position.fen, 'Variant': analysisVariant.pgnName},
        moves: PgnNode<PgnNodeData>(),
        comments: [],
      ).makePgn(),
      isComputerAnalysisAllowed: true,
      variant: analysisVariant,
    );
  }

  /// Whether [appLinkUri] is a legacy `/gameid` or `/gameid/{color}` game link.
  static bool _isLegacyGameLink(Uri appLinkUri) => switch (appLinkUri.pathSegments) {
    // The length check comes first because the GameId constructor asserts it.
    [final id] || [final id, 'black' || 'white'] => id.length == 8 && GameId(id).isValid,
    _ => false,
  };

  Future<List<Route<dynamic>>?> _tryResolveGameLink(BuildContext context, Uri appLinkUri) async {
    try {
      final gameId = GameId(appLinkUri.pathSegments[1]);
      if (!gameId.isValid) return null;

      final authUser = ref.read(authControllerProvider);
      if (authUser != null) {
        try {
          final ongoingGames = await ref.read(accountRepositoryProvider).getOngoingGames(nb: 3);
          final ongoing = ongoingGames.firstWhereOrNull((g) => g.id == gameId);
          if (ongoing != null) {
            ref.invalidate(ongoingGamesProvider);
            return [
              GameScreen.buildRoute(
                source: ExistingGameSource(ongoing.fullId),
                loadingPosition: (
                  variant: ongoing.variant,
                  fen: ongoing.fen,
                  orientation: ongoing.orientation,
                  lastMove: ongoing.lastMove,
                ),
              ),
            ];
          }
        } catch (e, st) {
          _logger.warning('Failed to fetch ongoing games for $gameId', e, st);
        }
      }

      if (!context.mounted) return null;

      final game = await ref.read(gameRepositoryProvider).getGame(gameId);
      final orientation = appLinkUri.pathSegments.getOrNull(2) == 'black' ? Side.black : Side.white;
      final int ply = int.tryParse(appLinkUri.fragment) ?? 0;

      if (!context.mounted) return null;

      if (game.finished || game.source == .import) {
        return [
          AnalysisScreen.buildRoute(
            AnalysisOptions.archivedGame(
              orientation: orientation,
              gameId: gameId,
              initialMoveCursor: ply,
            ),
          ),
        ];
      }

      final user = game.playerOf(orientation).user;
      if (user != null) {
        return [TvScreen.buildRoute(gameId: gameId, user: user, orientation: orientation)];
      }
    } catch (e, st) {
      _logger.info('Not a game link:', e, st);
    }

    return null;
  }

  /// Handles an app link [Uri] by navigating to the corresponding screen(s).
  Future<void> handleAppLink(
    BuildContext context,
    Uri uri, {
    bool animated = true,
    bool allowBrowserFallback = true,
  }) async {
    final routes = await resolveAppLinkUri(context, uri);
    if (!context.mounted) return;

    if (routes != null) {
      final navigator = Navigator.of(context, rootNavigator: true);
      for (final route in routes) {
        _pushDeepLinkRoute(navigator, route, animated: animated);
      }
    } else {
      final isChallengeLink = await _tryResolveChallengeLink(context, uri);
      if (isChallengeLink) return;

      if (allowBrowserFallback) {
        launchUrl(uri);
      } else {
        _logger.warning('Could not resolve app link $uri');
      }
    }
  }

  /// Pushes [route] onto [navigator], replacing the top route instead of
  /// stacking when the top is already the same screen type — preventing
  /// duplicates when the user taps a deep link while already on that screen.
  /// Also applies [_withNoTransition] when [animated] is `false`.
  static Future<void> _pushDeepLinkRoute(
    NavigatorState navigator,
    Route<dynamic> route, {
    required bool animated,
  }) {
    final pushed = animated ? route : _withNoTransition(route);
    Route<dynamic>? top;
    navigator.popUntil((r) {
      top = r;
      return true;
    });
    final topRoute = top;
    if (topRoute is ScreenRoute &&
        pushed is ScreenRoute &&
        topRoute.screen.runtimeType == pushed.screen.runtimeType) {
      return navigator.pushReplacement(pushed);
    }
    return navigator.push(pushed);
  }

  /// Returns a copy of [route] with [Duration.zero] transition so the screen
  /// appears instantly — used when the app is opened via a deep link and a
  /// transition would be jarring.
  static Route<dynamic> _withNoTransition(Route<dynamic> route) {
    if (route is ScreenRoute) {
      return MaterialScreenRoute(
        screen: route.screen,
        settings: route.settings,
        fullscreenDialog: route.fullscreenDialog,
        maintainState: route.maintainState,
        allowSnapshotting: route.allowSnapshotting,
        overrideTransitionDuration: Duration.zero,
      );
    }
    return route;
  }

  static const kLichessLinkifiers = [UrlLinkifier(), EmailLinkifier(), UserTagLinkifier()];

  /// Whether [url] is an http(s) URL whose parsed authority is exactly
  /// [kLichessHost] — a prefix match would accept hosts like `lichess.dev.evil.com`.
  static bool _isFirstPartyUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return false;
    final expected = Uri.parse('${uri.scheme}://$kLichessHost');
    return uri.host == expected.host && uri.port == expected.port;
  }

  /// Handles link clicks in RichLinkText and Markdown widgets throughout the app.
  Future<void> onLinkifyOpen(BuildContext context, LinkableElement link) async {
    if (link is UrlElement) {
      final uri = link.url.startsWith('/') ? lichessUri('').resolve(link.url) : Uri.parse(link.url);
      if (_isFirstPartyUrl(uri.toString())) {
        await handleAppLink(context, uri);
      } else {
        await launchUrl(uri);
      }
    } else if (link.originText.startsWith('@')) {
      final username = link.originText.substring(1);
      Navigator.of(context).push(
        UserOrProfileScreen.buildRoute(
          LightUser(id: UserId.fromUserName(username), name: username),
        ),
      );
    } else {
      launchUrl(Uri.parse(link.url));
    }
  }
}
