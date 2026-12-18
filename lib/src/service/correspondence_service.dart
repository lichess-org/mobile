import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/bearer.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/correspondence/correspondence_game_storage.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/notifications/notification_dismissal.dart';
import 'package:lichess_mobile/src/model/notifications/notifications.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/network/socket_host.dart';
import 'package:lichess_mobile/src/service/notification_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart' show currentNavigatorKeyProvider;
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:logging/logging.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A provider for [CorrespondenceService].
final correspondenceServiceProvider = Provider<CorrespondenceService>((Ref ref) {
  final service = CorrespondenceService(Logger('CorrespondenceService'), ref: ref);
  ref.onDispose(() => service.dispose());
  return service;
}, name: 'CorrespondenceServiceProvider');

/// Service that manages correspondence games.
class CorrespondenceService(final Logger _log, {required final Ref ref}) {
  StreamSubscription<ParsedLocalNotification>? _notificationResponseSubscription;
  StreamSubscription<ReceivedFcmMessage>? _fcmSubscription;

  void start() {
    _fcmSubscription = NotificationService.fcmMessageStream.listen((data) {
      final (message: fcmMessage, :fromBackground) = data;
      switch (fcmMessage) {
        case CorresGameUpdateFcmMessage(:final fullId, :final game):
          _onServerUpdateEvent(fullId, game, fromBackground: fromBackground);

        case _:
          break;
      }
    });

    _notificationResponseSubscription = NotificationService.responseStream.listen((data) {
      final (_, notification) = data;
      switch (notification) {
        case CorresGameUpdateNotification(:final fullId):
          _onNotificationResponse(fullId);
        case _:
          break;
      }
    });
  }

  void dispose() {
    _fcmSubscription?.cancel();
    _notificationResponseSubscription?.cancel();
  }

  /// Handles a notification response that caused the app to open.
  Future<void> _onNotificationResponse(GameFullId fullId) async {
    final context = ref.read(currentNavigatorKeyProvider).currentContext;
    if (context == null || !context.mounted) return;

    final rootNavState = Navigator.of(context, rootNavigator: true);
    if (rootNavState.canPop()) {
      rootNavState.popUntil((route) => route.isFirst);
    }

    Navigator.of(
      context,
      rootNavigator: true,
    ).push(GameScreen.buildRoute(source: ExistingGameSource(fullId)));
  }

  /// Syncs offline correspondence games with the server.
  Future<void> syncGames() async {
    if (_authUser == null) {
      return;
    }

    _log.info('Syncing correspondence games...');

    await playRegisteredMoves();

    final storedOngoingGames = await (await _storage).fetchOngoingGames(_authUser?.user.id);

    try {
      final gameRepository = ref.read(gameRepositoryProvider);
      final ongoingGames = await ref.read(ongoingGamesProvider.future);
      for (final sg in storedOngoingGames) {
        final game = ongoingGames.firstWhereOrNull((e) => e.id == sg.$2.id);
        if (game == null) {
          _log.info(
            'Deleting correspondence game ${sg.$2.id} because it is not present on the server anymore',
          );
          (await _storage).delete(sg.$2.id);
        }
      }

      final playableGames = await gameRepository.getMyGamesByIds(
        ISet(ongoingGames.map((e) => e.id)),
      );

      await Future.wait([
        for (final playableGame in playableGames)
          updateStoredGame(
            ongoingGames.firstWhere((e) => e.id == playableGame.id).fullId,
            playableGame,
          ),
      ]);
    } catch (e, st) {
      _log.warning('Failed to sync correspondence games', e, st);
    }
  }

  /// Plays correspondence moves that were registered while the user was offline.
  ///
  /// Returns a [Future] that completes with the number of moves played.
  Future<int> playRegisteredMoves() async {
    _log.info('Playing registered correspondence moves...');

    final games = await (await _storage)
        .fetchGamesWithRegisteredMove(_authUser?.user.id)
        .then((games) => games.map((e) => e.$2).toList());

    final channelFactory = ref.read(webSocketChannelFactoryProvider);
    final wsHeaders = {
      'User-Agent': ref.read(userAgentProvider),
      if (_authUser != null) 'Authorization': 'Bearer ${signBearerToken(_authUser!.token)}',
    };

    int movesPlayed = 0;

    final resolver = ref.read(socketHostResolverProvider);

    for (final gameToSync in games) {
      if (gameToSync.registeredMoveAtPgn == null) {
        continue;
      }
      // Resolved for each game, so that a failure moves the next ones to another host. The games
      // share one request for the socket domains, and the wait for it is capped.
      final host = await resolver.resolve();
      final uri = lichessWSUri('/play/${gameToSync.fullId}/v6', host: host);
      WebSocketChannel? channel;
      StreamSubscription<SocketEvent>? streamSubscription;
      try {
        try {
          channel = await channelFactory.create(
            uri.toString(),
            headers: wsHeaders,
            timeout: const Duration(seconds: 5),
          );
        } catch (e) {
          if (isSocketHostFailure(e)) unawaited(resolver.reportFailure(host));
          rethrow;
        }

        final eventStream = channel.stream
            .where((e) => e != '0')
            .map((e) => SocketEvent.fromJson(jsonDecode(e as String) as Map<String, dynamic>));

        final Completer<PlayableGame> gameCompleter = Completer();
        final Completer<void> movePlayedCompleter = Completer();

        streamSubscription = eventStream.listen((event) {
          switch (event.topic) {
            case 'full':
              final playableGame = GameFullEvent.fromJson(event.data as Map<String, dynamic>).game;
              gameCompleter.complete(playableGame);

            case 'move':
              final moveEvent = MoveEvent.fromJson(event.data as Map<String, dynamic>);
              // move acknowledged
              if (moveEvent.uci == gameToSync.registeredMoveAtPgn!.$2.uci) {
                movesPlayed++;
                movePlayedCompleter.complete();
                streamSubscription?.cancel();
              }
          }
        });

        final playableGame = await gameCompleter.future;
        if (playableGame.sanMoves == gameToSync.registeredMoveAtPgn!.$1) {
          _log.info(
            'Playing move ${gameToSync.registeredMoveAtPgn!.$2} on game ${gameToSync.id} now...',
          );
          channel.sink.add(
            jsonEncode({
              't': 'move',
              'd': {'u': gameToSync.registeredMoveAtPgn!.$2.uci},
            }),
          );

          await movePlayedCompleter.future.timeout(const Duration(seconds: 3));

          (await ref.read(correspondenceGameStorageProvider.future))
              .save(gameToSync.copyWith(registeredMoveAtPgn: null));
        } else {
          _log.info('Cannot play game ${gameToSync.id} move because its state has changed');
          updateStoredGame(gameToSync.fullId, playableGame);
        }
      } catch (e, st) {
        _log.severe('Failed to sync correspondence game ${gameToSync.id}', e, st);
      } finally {
        streamSubscription?.cancel();
        channel?.sink.close();
      }
    }

    return movesPlayed;
  }

  /// Handles a game update event from the server.
  Future<void> _onServerUpdateEvent(
    GameFullId fullId,
    PlayableGame? game, {
    required bool fromBackground,
  }) async {
    if (game != null) {
      await updateStoredGame(fullId, game);
    }

    try {
      ref.invalidate(ongoingGamesProvider);
      final ongoingGames = await ref.read(ongoingGamesProvider.future);
      final current = ongoingGames.firstWhereOrNull((g) => g.fullId == fullId);
      if (current == null || !current.isMyTurn) {
        ref.read(notificationDismissalBusProvider).emit(GameNoLongerRelevant(fullId));
      }
    } catch (e, st) {
      _log.warning('Could not resolve correspondence game relevance:', e, st);
    }
  }

  /// Updates a stored correspondence game.
  Future<void> updateStoredGame(GameFullId fullId, PlayableGame game) async {
    return await (await ref.read(correspondenceGameStorageProvider.future)).save(
      OfflineCorrespondenceGame(
        id: game.id,
        fullId: fullId,
        meta: game.meta,
        rated: game.meta.rated,
        steps: game.steps,
        initialFen: game.initialFen,
        status: game.status,
        variant: game.meta.variant,
        speed: game.meta.speed,
        perf: game.meta.perf,
        white: game.white,
        black: game.black,
        youAre: game.youAre,
        daysPerTurn: game.meta.daysPerTurn,
        clock: game.correspondenceClock,
        winner: game.winner,
        isThreefoldRepetition: game.isThreefoldRepetition,
      ),
    );
  }

  AuthUser? get _authUser => ref.read(authControllerProvider);

  Future<CorrespondenceGameStorage> get _storage =>
      ref.read(correspondenceGameStorageProvider.future);
}
