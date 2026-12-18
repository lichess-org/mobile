import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/chat/chat_mixin.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/tv/tv_controller.dart';
import 'package:lichess_mobile/src/model/tv/tv_socket_events.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

part 'tv_game_controller.freezed.dart';

/// Identifies a single game watched on the TV screen.
///
/// [source] is the parameters of the [TvController] that produced this game,
/// and lets the game controller route channel switches back to it.
typedef TvGameControllerParams = ({GameId gameId, Side orientation, TvControllerParams source});

final tvGameControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TvGameController, TvGameState, TvGameControllerParams>(
      TvGameController.new,
      name: 'TvGameControllerProvider',
    );

/// Watches a single TV game: connects to its socket, exposes its state and,
/// when chat is enabled, its chat.
///
/// Chat is only enabled when watching a single game or a user's TV, not when
/// watching a TV channel.
class TvGameController(final TvGameControllerParams params)
    extends AsyncNotifier<TvGameState>
    with ChatMixin<TvGameState> {
  StreamSubscription<SocketEvent>? _socketSubscription;
  SocketClient? _socketClient;

  VoidCallback? _onReload;
  Timer? _moveOnTimer;

  bool get _chatEnabled => params.source.channel == null;

  @override
  @protected
  StringId get chatId => params.gameId;

  @override
  @protected
  String get chatReportResource => 'game/$chatId';

  @override
  @protected
  bool get chatIsPublic => true;

  @override
  Future<TvGameState> build() async {
    _onReload = ref.invalidateSelf;

    ref.onDispose(() {
      _socketSubscription?.cancel();
      _moveOnTimer?.cancel();
      _onReload = null;
    });

    // [ref] is the notifier's current one: after a rebuild it belongs to the build that replaced
    // this one, which [onFocusRegained] starts while this one is still waiting.
    final buildRef = ref;
    final (newState, fullVersion) = await _connectWebsocket();
    // A build that was replaced has its result ignored, and the socket is no longer its own.
    if (buildRef.mounted) _reconnectIfEventsWereMissed(fullVersion);
    return newState;
  }

  SoundService get _soundService => ref.read(soundServiceProvider);

  @override
  Future<void> onFocusRegained() async {
    // No state to update: the first build or a reload is still running, waiting on the subscription
    // that [onForegroundLost] cancelled, or the build failed. Building again starts from a new
    // connection, and drops the result of a build that was further along, now older than the game.
    if (!state.hasValue || state.isLoading) {
      ref.invalidateSelf();
      return;
    }
    // The full event sent on reconnecting updates the state, through [handleSocketEvent].
    await _connectWebsocket();
  }

  @override
  void onForegroundLost() {
    _socketSubscription?.cancel();
  }

  /// Connects to the game's socket, and builds a state from the first `full` event, along with the
  /// socket version of that event.
  Future<(TvGameState, int)> _connectWebsocket() async {
    final socketClient = ref
        .read(socketPoolProvider)
        .open(
          Uri(
            path: '/watch/${params.gameId}/${params.orientation.name}/v6',
            queryParameters: params.source.userId != null
                ? {'userTv': params.source.userId.toString()}
                : null,
          ),
          forceReconnect: true,
          onEventGapFailure: () {
            _onReload?.call();
          },
        );

    // The initial 'full' event is awaited through the controller's own subscription, so that
    // cancelling it on dispose always releases the socket client. A `stream.firstWhere` would add a
    // second listener that outlives the controller when the event never arrives (socket unable to
    // connect), keeping the client alive and reconnecting in the background forever.
    final fullEventCompleter = Completer<SocketEvent>();
    _socketSubscription?.cancel();
    _socketClient = socketClient;
    _socketSubscription = socketClient.stream.listen((event) {
      handleSocketEvent(event);
      if (event.topic == 'full' && !fullEventCompleter.isCompleted) {
        fullEventCompleter.complete(event);
      }
    });

    final rawFullEvent = await fullEventCompleter.future;
    final fullEvent = GameFullEvent.fromJson(rawFullEvent.data as Map<String, dynamic>);

    return (
      TvGameState(
        game: fullEvent.game,
        stepCursor: fullEvent.game.steps.length - 1,
        orientation: params.orientation,
        chatState: _chatEnabled ? await initChat(fullEvent.game.chat) : null,
      ),
      fullEvent.socketEventVersion,
    );
  }

  /// Reconnects if the socket went past [fullVersion] while the first state was being built.
  ///
  /// The socket takes the version of the `full` event as soon as it gets it, and the events right
  /// behind it went by while there was no state to apply them to. On reconnecting, the server sends
  /// the game as it is now, which [handleSocketEvent] applies to the state.
  void _reconnectIfEventsWereMissed(int fullVersion) {
    final socketClient = _socketClient;
    if (socketClient == null || socketClient.isDisposed || socketClient.version == fullVersion) {
      return;
    }
    socketClient.connect();
  }

  bool canGoBack() => state.mapOrNull(data: (d) => d.value.stepCursor > 0) ?? false;

  bool canGoForward() =>
      state.mapOrNull(data: (d) => d.value.stepCursor < d.value.game.steps.length - 1) ?? false;

  void toggleBoard() {
    if (state.hasValue) {
      final curState = state.requireValue;
      state = AsyncValue.data(curState.copyWith(orientation: curState.orientation.opposite));
    }
  }

  void cursorForward() {
    if (state.hasValue) {
      final curState = state.requireValue;
      if (curState.stepCursor < curState.game.steps.length - 1) {
        state = AsyncValue.data(curState.copyWith(stepCursor: curState.stepCursor + 1));
        final san = curState.game.stepAt(curState.stepCursor + 1).sanMove?.san;
        if (san != null) {
          _playReplayMoveSound(san);
        }
      }
    }
  }

  void cursorBackward() {
    if (state.hasValue) {
      final curState = state.requireValue;
      if (curState.stepCursor > 0) {
        state = AsyncValue.data(curState.copyWith(stepCursor: curState.stepCursor - 1));
        final san = curState.game.stepAt(curState.stepCursor - 1).sanMove?.san;
        if (san != null) {
          _playReplayMoveSound(san);
        }
      }
    }
  }

  void goToMove(int index) {
    if (state.hasValue) {
      final curState = state.requireValue;
      if (index >= 0 && index < curState.game.steps.length) {
        state = AsyncValue.data(curState.copyWith(stepCursor: index));
      }
    }
  }

  void _playReplayMoveSound(String san) {
    final soundService = ref.read(soundServiceProvider);
    if (san.contains('x')) {
      soundService.play(Sound.capture);
    } else {
      soundService.play(Sound.move);
    }
  }

  @protected
  @override
  void updateChatState(ChatState newState) {
    state = AsyncValue.data(state.requireValue.copyWith(chatState: newState));
  }

  Future<void> _onResyncOrRematchTaken() async {
    if (!ref.mounted) return;
    if (params.source.userId != null) {
      await ref.read(tvControllerProvider(params.source).notifier).resolveCurrentGame();
    } else {
      _onReload?.call();
    }
  }

  /// Looks up the next game of the channel or user, after the watched game ended while the socket
  /// was down.
  ///
  /// Right after a game ends, the lookup may still return it: it is tried again, 3 s apart, until
  /// the TV moves on (which disposes this controller) or a few attempts have been made.
  void _moveOnFromFinishedGame([int attempt = 1]) {
    if (!ref.mounted) return;
    unawaited(
      ref
          .read(tvControllerProvider(params.source).notifier)
          .resolveCurrentGame()
          .catchError((_) {})
          .whenComplete(() {
            if (!ref.mounted || attempt >= 5) return;
            _moveOnTimer?.cancel();
            _moveOnTimer = Timer(
              const Duration(seconds: 3),
              () => _moveOnFromFinishedGame(attempt + 1),
            );
          }),
    );
  }

  @protected
  @override
  void handleSocketEvent(SocketEvent event) {
    super.handleSocketEvent(event);

    if (event.topic == 'resync' || event.topic == 'rematchTaken') {
      unawaited(
        _onResyncOrRematchTaken().catchError((_) {
          _onReload?.call();
        }),
      );
      return;
    }

    if (!state.hasValue) {
      return;
    }

    switch (event.topic) {
      // Sent again each time the socket reconnects, with the game as it is now: whatever happened
      // while the socket was down only reaches the board through it.
      // While loading, [build] or [onFocusRegained] builds the state from the full event itself.
      case 'full' when !state.isLoading:
        final fullEvent = GameFullEvent.fromJson(event.data as Map<String, dynamic>);
        final curState = state.requireValue;
        final newGame = fullEvent.game;
        state = AsyncData(
          curState.copyWith(
            game: newGame,
            chatState: _chatEnabled ? refreshedChat(fullEvent.game.chat) : curState.chatState,
            stepCursor: curState.isReplaying
                ? curState.stepCursor.clamp(0, newGame.steps.length - 1)
                : newGame.steps.length - 1,
          ),
        );
        // The game ended while the socket was down, and with it went the `tvSelect` that moved the
        // channel, or the user, on to the next game.
        if (newGame.finished &&
            !curState.game.finished &&
            (params.source.channel != null || params.source.userId != null)) {
          _moveOnFromFinishedGame();
        }
      case 'reload':
        if (event.data is Map<String, dynamic>) {
          final data = event.data as Map<String, dynamic>;
          if (data['t'] == null) {
            _onReload?.call();
            return;
          }
          final reloadEvent = SocketEvent(topic: data['t'] as String, data: data['d']);
          handleSocketEvent(reloadEvent);
        } else {
          _onReload?.call();
        }
      case 'crowd':
        final data = event.data as Map<String, dynamic>;
        final watcherData = data['watchers'];
        if (watcherData != null && watcherData is Map<String, dynamic>) {
          final nb = watcherData['nb'] as int? ?? 0;
          final users =
              (watcherData['users'] as List<dynamic>?)?.map((e) => e.toString()).toIList() ??
              const IList.empty();
          state = AsyncData(state.requireValue.copyWith(nbWatchers: nb, watcherNames: users));
        }
      case 'move' || 'drop':
        final curState = state.requireValue;
        final data = MoveEvent.fromJson(event.data as Map<String, dynamic>);
        final lastPos = curState.game.lastPosition;
        final move = Move.parse(data.uci)!;
        final sanMove = SanMove(data.san, move);
        final newPos = lastPos.playUnchecked(move);
        final newStep = GameStep(
          sanMove: sanMove,
          position: newPos,
          diff: MaterialDiff.fromPosition(newPos),
        );

        TvGameState newState = curState.copyWith(
          game: curState.game.copyWith(steps: curState.game.steps.add(newStep)),
        );

        if (newState.game.clock != null && data.clock != null) {
          newState = newState.copyWith.game.clock!(
            white: data.clock!.white,
            black: data.clock!.black,
            lag: data.clock!.lag,
            at: data.clock!.at,
          );
        }
        if (!curState.isReplaying) {
          newState = newState.copyWith(stepCursor: newState.stepCursor + 1);

          if (data.san.contains('x')) {
            _soundService.play(Sound.capture);
          } else {
            _soundService.play(Sound.move);
          }
        }

        state = AsyncData(newState);

      case 'endData':
        final endData = GameEndEvent.fromJson(event.data as Map<String, dynamic>);
        final curState = state.requireValue;

        TvGameState newState = curState.copyWith(
          game: curState.game.copyWith(
            status: endData.status,
            winner: endData.winner,
            boosted: endData.boosted,
            white: curState.game.white.copyWith(ratingDiff: endData.ratingDiff?.white),
            black: curState.game.black.copyWith(ratingDiff: endData.ratingDiff?.black),
          ),
        );

        if (endData.clock != null) {
          newState = newState.copyWith.game.clock!(
            white: endData.clock!.white,
            black: endData.clock!.black,
            at: DateTime.now(),
            lag: null,
          );
        }
        state = AsyncData(newState);

      case 'tvSelect':
        final json = event.data as Map<String, dynamic>;
        final eventChannel = pick(json, 'channel').asTvChannelOrNull();
        if (eventChannel != null && eventChannel == params.source.channel) {
          final data = TvSelectEvent.fromJson(json);
          ref.read(tvControllerProvider(params.source).notifier).moveToNextGame((
            data.id,
            data.orientation,
          ));
        }
    }
  }
}

@freezed
sealed class const TvGameState._() with _$TvGameState, ChatMixinState {
  const factory({
    required PlayableGame game,
    required int stepCursor,
    required Side orientation,
    ChatState? chatState,
    @Default(0) int nbWatchers,
    @Default(IList<String>.empty()) IList<String> watcherNames,
  }) = _TvGameState;

  bool get isReplaying => stepCursor < game.steps.length - 1;

  Side? get activeClockSide {
    if (game.clock == null) {
      return null;
    }

    if (game.status == GameStatus.started) {
      final pos = game.lastPosition;
      if (pos.fullmoves > 1) {
        return pos.turn;
      }
    }

    return null;
  }

  @override
  bool get chatEnabled => chatState != null;
}
