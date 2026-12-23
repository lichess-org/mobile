import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_preferences.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_providers.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_repository.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';

part 'broadcast_round_controller.freezed.dart';

/// A provider for observed games of a broadcast round, decoupled from [BroadcastRoundController].
final observedGamesControllerProvider = NotifierProvider.autoDispose
    .family<ObservedGamesController, ISet<BroadcastGameId>, BroadcastRoundId>(
      ObservedGamesController.new,
      name: 'ObservedGamesControllerProvider',
    );

class ObservedGamesController(final BroadcastRoundId roundId)
    extends Notifier<ISet<BroadcastGameId>> {
  @override
  ISet<BroadcastGameId> build() {
    return ISet();
  }

  void add(BroadcastGameId gameId) {
    state = state.add(gameId);
  }

  void remove(BroadcastGameId gameId) {
    state = state.remove(gameId);
  }

  void clear() {
    state = ISet();
  }
}

/// A provider for [BroadcastRoundController].
final broadcastRoundControllerProvider = AsyncNotifierProvider.autoDispose
    .family<BroadcastRoundController, BroadcastRoundState, BroadcastRoundId>(
      BroadcastRoundController.new,
      name: 'BroadcastRoundControllerProvider',
    );

class BroadcastRoundController(final BroadcastRoundId broadcastRoundId)
    extends AsyncNotifier<BroadcastRoundState> {
  static Uri broadcastSocketUri(BroadcastRoundId broadcastRoundId) =>
      Uri(path: 'study/$broadcastRoundId/socket/v6');

  StreamSubscription<SocketEvent>? _subscription;
  StreamSubscription<void>? _socketOpenSubscription;
  AppLifecycleListener? _appLifecycleListener;

  late SocketClient _socketClient;

  /// The first connection that [build] waits for, see [reopenSocketIfNeeded].
  Future<void>? _awaitedConnection;

  final _syncRoundDebouncer = Debouncer(const Duration(milliseconds: 150));
  final _evalRequestDebouncer = Debouncer(const Duration(milliseconds: 200));

  Timer? _teamMatchesRefreshTimer;

  Object? _key = Object();

  @override
  Future<BroadcastRoundState> build() async {
    ref.onDispose(() {
      _key = null;
      _subscription?.cancel();
      _socketOpenSubscription?.cancel();
      _appLifecycleListener?.dispose();
      _syncRoundDebouncer.cancel();
      _evalRequestDebouncer.cancel();
      _teamMatchesRefreshTimer?.cancel();
    });

    ref.listen(observedGamesControllerProvider(broadcastRoundId), (prev, next) {
      if (prev != next) {
        _evalRequestDebouncer(_sendEvalMultiGet);
      }
    });

    _socketClient = ref
        .watch(socketPoolProvider)
        .open(BroadcastRoundController.broadcastSocketUri(broadcastRoundId));

    _subscription = _socketClient.stream.listen(_handleSocketEvent);

    _socketOpenSubscription = _socketClient.connectedStream.listen((_) {
      if (ref.mounted && state.value?.round.status == RoundStatus.live) {
        _syncRoundDebouncer(() {
          _syncRound();
        });
      }
    });

    await (_awaitedConnection = _socketClient.firstConnection);

    _appLifecycleListener = AppLifecycleListener(
      onResume: () {
        if (ref.mounted && state.value?.round.status == RoundStatus.live) {
          _syncRoundDebouncer(() {
            _syncRound();
          });
        }
      },
    );

    final round = await ref.read(broadcastRepositoryProvider).getRound(broadcastRoundId);
    return BroadcastRoundState(
      round: round.round,
      games: round.games,
      isTeamTournament: round.tournament.teamTable == true,
      isSubscribed: round.isSubscribed,
    );
  }

  /// Reopens the socket of the round if another screen took it.
  ///
  /// The app has a single active socket. Opening a game of another round closes this one, but this
  /// controller is kept alive by its screen, further down in the navigation stack: [build], which
  /// opens the socket, doesn't run again when coming back. Without this the boards stay frozen.
  ///
  /// The updates missed in the meantime are loaded by [_syncRound] once the socket is connected.
  ///
  /// The screen must only call this while it is the top route: it would otherwise take the socket
  /// from the screen on top of it.
  void reopenSocketIfNeeded() {
    // Closing a socket replaces its [SocketClient.firstConnection] without completing the previous
    // one. A [build] still waiting for that one would never end, so it has to start again.
    if ((state.isLoading || !state.hasValue) &&
        _awaitedConnection != _socketClient.firstConnection) {
      ref.invalidateSelf();
      return;
    }

    final pool = ref.read(socketPoolProvider);
    if (pool.currentClient.route != _socketClient.route) {
      // The client is the same as before, so the stream subscriptions are still valid.
      pool.open(_socketClient.route);
    }
  }

  Future<void> _syncRound() async {
    if (state.hasValue == false) return;

    final key = _key;
    final round = await ref.read(broadcastRepositoryProvider).getRound(broadcastRoundId);
    // check provider is still mounted
    if (key == _key) {
      final isTeamTournament = round.tournament.teamTable == true;
      state = AsyncData(
        BroadcastRoundState(
          round: round.round,
          games: round.games,
          isTeamTournament: isTeamTournament,
          isSubscribed: round.isSubscribed,
        ),
      );
      _sendEvalMultiGet();
      if (isTeamTournament) {
        ref.invalidate(broadcastTeamMatchesProvider(broadcastRoundId));
      }
    }
  }

  void _handleSocketEvent(SocketEvent event) {
    if (!state.hasValue) return;

    switch (event.topic) {
      // Sent when a node is recevied from the broadcast
      case 'addNode':
        _handleAddNodeEvent(event);
      // Sent when a new board is added
      case 'addChapter':
        _handleAddBoardEvent();
      // Sent when the state of games changes
      case 'chapters':
        _handleGamesChangeEvent(event);
      // Sent when clocks are updated from the broadcast
      case 'clock':
        _handleClockEvent(event);
      // Sent when new evals are received for the fens to which we subscribed
      case 'evalHitMulti':
        _handleEvalMultiHit(event);
    }
  }

  void _handleAddNodeEvent(SocketEvent event) {
    // The path of the last and current move of the broadcasted game
    // Its value is "!" if the path is identical to one of the node that was received
    final currentPath = pick(event.data, 'relayPath').asUciPathOrNull();

    // We check that the event we received is for the last move of the game
    if (currentPath?.value != '!') return;

    final broadcastGameId = pick(event.data, 'p', 'chapterId').asBroadcastGameIdOrThrow();
    final fen = pick(event.data, 'n', 'fen').asStringOrThrow();

    final playingSide = Setup.parseFen(fen).turn;

    state = AsyncData(
      state.requireValue.copyWith(
        round: state.requireValue.round,
        games: state.requireValue.games.update(
          broadcastGameId,
          (broadcastGame) => broadcastGame.copyWith(
            players: IMap({
              playingSide: broadcastGame.players[playingSide]!,
              playingSide.opposite: broadcastGame.players[playingSide.opposite]!.copyWith(
                clock: pick(event.data, 'n', 'clock').asDurationFromCentiSecondsOrNull(),
              ),
            }),
            fen: fen,
            lastMove: pick(event.data, 'n', 'uci').asUciMoveOrThrow(),
            updatedClockAt: DateTime.now(),
            cp: null,
            mate: null,
          ),
        ),
      ),
    );

    if (ref.read(observedGamesControllerProvider(broadcastRoundId)).contains(broadcastGameId)) {
      _sendEvalMultiGet();
    }
  }

  void _handleAddBoardEvent() {
    _syncRound();
  }

  void _handleGamesChangeEvent(SocketEvent event) {
    final games = IMap.fromEntries(pick(event.data).asListOrThrow(gameFromPick));

    state = AsyncData(state.requireValue.copyWith(round: state.requireValue.round, games: games));

    _sendEvalMultiGet();
    if (state.requireValue.isTeamTournament) {
      // Add delay before invalidating team matches to allow server to update scores
      _teamMatchesRefreshTimer?.cancel();
      _teamMatchesRefreshTimer = Timer(
        const Duration(seconds: 5),
        () => ref.invalidate(broadcastTeamMatchesProvider(broadcastRoundId)),
      );
    }
  }

  void _handleClockEvent(SocketEvent event) {
    final broadcastGameId = pick(event.data, 'p', 'chapterId').asBroadcastGameIdOrThrow();
    final relayClocks = pick(event.data, 'p', 'relayClocks');

    // We check that the clocks for the broadcast game preview have been updated else we do nothing
    if (relayClocks.value == null) return;

    state = AsyncData(
      state.requireValue.copyWith(
        round: state.requireValue.round,
        games: state.requireValue.games.update(
          broadcastGameId,
          (broadcastsGame) => broadcastsGame.copyWith(
            players: IMap({
              Side.white: broadcastsGame.players[Side.white]!.copyWith(
                clock: relayClocks(0).asDurationFromCentiSecondsOrNull(),
              ),
              Side.black: broadcastsGame.players[Side.black]!.copyWith(
                clock: relayClocks(1).asDurationFromCentiSecondsOrNull(),
              ),
            }),
            updatedClockAt: DateTime.now(),
          ),
        ),
      ),
    );
  }

  void _handleEvalMultiHit(SocketEvent event) {
    final multiEval = event.data as Map<String, dynamic>;

    if (multiEval.containsKey('multi')) {
      pick(event.data, 'multi').asListOrThrow(_pickFromEval);
    } else {
      pick(event.data).letOrThrow(_pickFromEval);
    }
  }

  void _pickFromEval(RequiredPick eval) {
    final fen = eval('fen').asStringOrThrow();

    final cp = eval('cp').asIntOrNull();
    final mate = eval('mate').asIntOrNull();
    assert(cp != null || mate != null);

    final round = state.requireValue;

    state = AsyncData(
      round.copyWith(
        games: round.games.updateAll(
          (id, game) => (game.fen == fen) ? game.copyWith(cp: cp, mate: mate) : game,
        ),
      ),
    );
  }

  /// Subscribes to, or unsubscribes from, the tournament this round belongs to.
  ///
  /// The state is updated right away and reverted if the request fails.
  Future<void> setSubscribed(BroadcastTournamentId tournamentId, bool subscribed) async {
    if (!state.hasValue) return;

    final previous = state.requireValue.isSubscribed;
    state = AsyncData(state.requireValue.copyWith(isSubscribed: subscribed));

    try {
      await ref.read(broadcastRepositoryProvider).setSubscribed(tournamentId, subscribed);
    } catch (e) {
      if (state.hasValue) {
        state = AsyncData(state.requireValue.copyWith(isSubscribed: previous));
      }
      rethrow;
    }
  }

  /// Requests the evals of the observed games that are part of the round.
  ///
  /// The observed set is maintained by the widgets showing the games, so it may briefly hold ids of
  /// games that the round no longer has: those are skipped.
  void _sendEvalMultiGet() {
    // Supersedes any pending debounced request, since this one reads the latest observed set.
    _evalRequestDebouncer.cancel();
    if (!state.hasValue) return;
    final games = state.requireValue.games;
    final prefs = ref.read(broadcastPreferencesProvider);
    if (prefs.showRoundEvaluationGauges == false) return;

    final fens = [
      for (final id in ref.read(observedGamesControllerProvider(broadcastRoundId)))
        if (games[id] case final game?) game.fen,
    ];
    if (fens.isEmpty) return;

    _socketClient.send('evalGetMulti', {'fens': fens});
  }
}

@freezed
sealed class BroadcastRoundState with _$BroadcastRoundState {
  const factory({
    /// The broadcast round
    required BroadcastRound round,

    /// The games of the round
    required IMap<BroadcastGameId, BroadcastGame> games,

    /// Whether the tournament is a team event
    required bool isTeamTournament,

    /// Whether the user is subscribed to the tournament this round belongs to.
    required bool? isSubscribed,
  }) = _BroadcastRoundState;
}
