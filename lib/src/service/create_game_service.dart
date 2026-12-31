import 'dart:async';

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';

/// The game outlived its challenge, but the server could not identify our player seat.
final class const ChallengePlayerUnavailable() implements Exception;

/// A provider for the [CreateGameService].
final createGameServiceProvider = Provider.autoDispose<CreateGameService>((Ref ref) {
  final service = CreateGameService(
    Logger('CreateGameService'),
    ref: ref,
    sri: ref.read(preloadedDataProvider).requireValue.sri,
  );
  ref.onDispose(() {
    service.dispose();
  });
  return service;
}, name: 'CreateGameServiceProvider');

/// A service to create a new game from the lobby or from a challenge.
class CreateGameService(final Logger _log, {required final Ref ref, required final String sri}) {
  LichessClient get lichessClient => ref.read(lichessClientProvider);
  ChallengeRepository get challengeRepository => ref.read(challengeRepositoryProvider);

  /// The current lobby connection if we are creating a game from the lobby.
  (StreamSubscription<SocketEvent>, Completer<GameSeekResponse>)? _lobbyConnection;

  /// Whether the request to create the seek of [_lobbyConnection] has been sent.
  bool _isSeekSent = false;

  /// The current challenge connection if we are creating a game from a challenge.
  (
    ChallengeId,
    StreamSubscription<void>, // socket connects events
    StreamSubscription<SocketEvent>, // socket events
    Completer<ChallengeResponse>,
  )?
  _challengeConnection;

  /// The current correspondence challenge connection
  (
    ChallengeId,
    StreamSubscription<void>, // socket connects events
    StreamSubscription<SocketEvent>, // socket events
  )?
  _correspondenceChallengeConnection;

  Timer? _challengePingTimer;

  /// Create a new game from the lobby.
  Future<GameSeekResponse> newLobbyGame(GameSeek seek) async {
    ref.read(recentGameSeekProvider.notifier).addSeek(seek);
    if (_lobbyConnection != null) {
      throw StateError('Already creating a game.');
    }

    final socketPool = ref.read(socketPoolProvider);
    final socketClient = socketPool.open(Uri(path: '/lobby/socket/v5'));

    _isSeekSent = false;

    // ensure the pending game connection is closed in any case
    final completer = Completer<GameSeekResponse>()..future.whenComplete(dispose);

    _lobbyConnection = (
      socketClient.stream.listen((event) {
        if (event.topic == 'redirect') {
          final data = event.data as Map<String, dynamic>;
          completer.complete(GameSeekCreated(fullId: pick(data['id']).asGameFullIdOrThrow()));
        }
      }),
      completer,
    );

    _log.info('Creating new online game');

    // Wait for the socket to be ready, or for the seek to be cancelled: the socket may then never
    // connect.
    await Future.any([socketClient.firstConnection, completer.future]);

    // Once cancelled or disposed, the seek must not be created.
    bool isCancelled() => completer.isCompleted || _lobbyConnection?.$2 != completer;
    if (isCancelled()) return await completer.future;

    GameSeek actualSeek = seek;

    // if we have a rating delta, we need to get the account to get the rating
    // and set the rating range
    if (seek.ratingDelta != null) {
      final account = await ref.read(accountProvider.future);
      if (account != null) {
        actualSeek = actualSeek.withRatingRangeOf(account);
      }
      if (isCancelled()) return await completer.future;
    }

    try {
      _isSeekSent = true;
      await LobbyRepository(lichessClient).createSeek(actualSeek, sri: sri);
    } catch (e, st) {
      _log.warning('Failed to create seek', e, st);
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }

    return await completer.future;
  }

  /// Create a new correspondence game.
  Future<void> newCorrespondenceGame(GameSeek seek) async {
    _log.info('Creating new correspondence game');

    await ref.withClient((client) => LobbyRepository(client).createSeek(seek, sri: sri));
  }

  /// Create a new challenge that is either open or a directed real-time challenge.
  Future<Challenge> newOpenOrRealTimeChallenge(ChallengeRequest challengeReq) async {
    assert(challengeReq.isOpenOrRealTime);

    if (_challengeConnection != null) {
      throw StateError('Already creating a challenge.');
    }

    return await challengeRepository.create(challengeReq);
  }

  /// Wait for a response to a [challenge].
  ///
  /// Listen to the challenge socket until the challenge is accepted, declined, or cancelled.
  Future<ChallengeResponse> waitForChallengeResponse(Challenge challenge) async {
    assert(challenge.isOpenOrRealTime);
    if (_challengeConnection case (final id, _, _, final waiting)) {
      if (!waiting.isCompleted && id == challenge.id) return await waiting.future;
      if (!waiting.isCompleted) waiting.complete(const ChallengeResponseCancelled());
      _closeChallengeConnection();
    }

    final keepAlive = ref.keepAlive();

    final completer = Completer<ChallengeResponse>();

    Future<void> recoverExpiredChallenge() async {
      final id = GameId(challenge.id.value);
      try {
        final games = await ref.read(gameRepositoryProvider).getGamesByIds(ISet({id}));
        if (completer.isCompleted) return;
        final game = games.firstOrNull;
        if (game == null) {
          completer.complete(const ChallengeResponseCancelled());
        } else if (game.fullId case final fullId?) {
          completer.complete(ChallengeResponseAccepted(gameFullId: fullId));
        } else {
          completer.completeError(const ChallengePlayerUnavailable());
        }
      } on Exception catch (error, stackTrace) {
        // Leave the wait active so a later socket reload or reconnect can retry.
        _log.warning('Failed to look up game for expired challenge', error, stackTrace);
      }
    }

    Future<void> refreshChallenge() async {
      if (completer.isCompleted) return;
      try {
        final updated = await challengeRepository.show(challenge.id);
        if (completer.isCompleted) return;
        switch (updated.status) {
          case .created || .offline:
            break;
          case .accepted:
            if (updated.gameFullId case final fullId?) {
              completer.complete(ChallengeResponseAccepted(gameFullId: fullId));
            }
          case .declined:
            completer.complete(
              ChallengeResponseDeclined(challenge: challenge, declineReason: updated.declineReason),
            );
          case .canceled:
            completer.complete(const ChallengeResponseCancelled());
        }
      } on ServerException catch (error, stackTrace) {
        if (error.statusCode == 404 && challenge.isWaitingForOpponent && !completer.isCompleted) {
          await recoverExpiredChallenge();
        } else {
          _log.warning('Failed to reload challenge', error, stackTrace);
        }
      } catch (error, stackTrace) {
        _log.warning('Failed to reload challenge', error, stackTrace);
      }
    }

    try {
      final socketPool = ref.read(socketPoolProvider);
      final socketClient = socketPool.open(
        Uri(
          path: '/challenge/${challenge.id}/socket/v5',
          queryParameters: {if (challenge.socketVersion case final version?) 'v': '$version'},
        ),
        forceReconnect: challenge.isWaitingForOpponent,
      );

      _challengeConnection = (
        challenge.id,
        socketClient.connectedStream.listen((_) {
          socketClient.send('ping', null);
          _challengePingTimer?.cancel();
          _challengePingTimer = Timer.periodic(
            const Duration(seconds: 9),
            // Not queued while the socket is down: these say the user is still waiting *now*, and
            // the listener above sends a fresh one as soon as it is back up.
            (_) => socketClient.send('ping', null, noRetry: true),
          );
          // A game can start before this socket connects or while the app is disconnected.
          if (challenge.isWaitingForOpponent) unawaited(refreshChallenge());
        }),
        socketClient.stream.listen((event) {
          if (event.topic == 'reload') unawaited(refreshChallenge());
        }),
        completer,
      );
    } catch (e, st) {
      _log.warning('Failed to create challenge socket, completing with error', e, st);
      // if the completer is not yet completed, complete it with an error
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
    }

    try {
      return await completer.future;
    } finally {
      if (_challengeConnection?.$4 == completer) _closeChallengeConnection();
      keepAlive.close();
    }
  }

  /// Create a new correspondence challenge.
  ///
  /// It will wait a little bit in case of an immediate decline (e.g. bots), in that case a
  /// [ChallengeDeclineReason] will be returned.
  /// Otherwise, it means the challenge was created successfully.
  Future<ChallengeDeclineReason?> newCorrespondenceChallenge(ChallengeRequest challengeReq) async {
    assert(
      challengeReq.timeControl == ChallengeTimeControlType.correspondence ||
          challengeReq.timeControl == ChallengeTimeControlType.unlimited,
    );

    if (_correspondenceChallengeConnection != null) {
      throw StateError('Already creating a correspondence challenge.');
    }

    // ensure the pending connection is closed in any case
    final completer = Completer<ChallengeDeclineReason?>()..future.whenComplete(dispose);

    try {
      _log.info('Creating new correspondence|unlimited challenge');

      final challenge = await challengeRepository.create(challengeReq);

      final socketPool = ref.read(socketPoolProvider);
      final socketClient = socketPool.open(
        Uri(
          path: '/challenge/${challenge.id}/socket/v5',
          queryParameters: {'v': challenge.socketVersion.toString()},
        ),
      );

      _correspondenceChallengeConnection = (
        challenge.id,
        socketClient.connectedStream.listen((_) {
          socketClient.send('ping', null);
          _challengePingTimer?.cancel();
          _challengePingTimer = Timer.periodic(
            const Duration(seconds: 9),
            // Not queued while the socket is down: these say the user is still waiting *now*, and
            // the listener above sends a fresh one as soon as it is back up.
            (_) => socketClient.send('ping', null, noRetry: true),
          );
        }),
        socketClient.stream.listen((event) async {
          if (event.topic == 'reload') {
            try {
              final updatedChallenge = await challengeRepository.show(challenge.id);
              if (updatedChallenge.status == ChallengeStatus.declined) {
                completer.complete(
                  updatedChallenge.declineReason ?? ChallengeDeclineReason.generic,
                );
              }
            } catch (e, st) {
              _log.warning('Failed to reload challenge', e, st);
            }
          }
        }),
      );

      // wait a bit to see if the challenge is declined immediately
      await Future<void>.delayed(const Duration(seconds: 1));
      // if the completer is not yet completed, complete it with null
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    } catch (e, st) {
      _log.warning('Failed to create challenge', e, st);
      // if the completer is not yet completed, complete it with an error
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
    }

    return await completer.future;
  }

  /// Cancel the current game creation. No-op if no active lobby seek.
  Future<void> cancelSeek() async {
    final completer = _lobbyConnection?.$2;
    if (completer == null || completer.isCompleted) return;
    _log.info('Cancelling game creation');
    if (!_isSeekSent) {
      // The server doesn't know this seek, and [newLobbyGame] won't send it once cancelled.
      completer.complete(const GameSeekCancelled());
      return;
    }
    try {
      await LobbyRepository(lichessClient).cancelSeek(sri: sri);
      if (!completer.isCompleted) {
        completer.complete(const GameSeekCancelled());
      }
    } catch (e, st) {
      _log.warning('Failed to cancel seek: $e', e, st);
      rethrow;
    }
  }

  /// Cancel the current real-time challenge creation.
  Future<void> cancelChallenge() async {
    if (_challengeConnection case (final id, _, _, final waiting)) {
      try {
        _log.info('Cancelling challenge');
        await challengeRepository.cancel(id);
        if (!waiting.isCompleted) {
          waiting.complete(const ChallengeResponseCancelled());
        }
      } catch (e, st) {
        _log.warning('Failed to cancel challenge: $e', e, st);
        rethrow;
      }
    }
  }

  void _closeChallengeConnection() {
    _challengePingTimer?.cancel();
    _challengeConnection?.$2.cancel();
    _challengeConnection?.$3.cancel();
    _challengeConnection = null;
  }

  /// Dispose the service.
  void dispose() {
    _lobbyConnection?.$1.cancel();
    _lobbyConnection = null;
    _closeChallengeConnection();
    _correspondenceChallengeConnection?.$2.cancel();
    _correspondenceChallengeConnection?.$3.cancel();
    _correspondenceChallengeConnection = null;
  }
}
