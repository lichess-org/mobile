import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/chat/chat_mixin.dart';
import 'package:lichess_mobile/src/model/clock/chess_clock.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_preferences.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/game_storage.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/account_service.dart';
import 'package:lichess_mobile/src/service/correspondence_service.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:logging/logging.dart';

part 'game_controller.freezed.dart';

/// A provider for [GameController].
final gameControllerProvider = AsyncNotifierProvider.autoDispose
    .family<GameController, GameState, GameFullId>(
      GameController.new,
      name: 'GameControllerProvider',
    );

/// Returns the [PlayableGame] with the local account preferences applied if the server didn't send any preferences.
PlayableGame _withLocalAccountPrefsFallback(PlayableGame game, AccountPrefState prefs) {
  if (game.prefs != null) {
    return game;
  }

  return game.copyWith(
    prefs: ServerGamePrefs(
      showRatings: prefs.showRatings == ShowRatings.yes,
      enablePremove: prefs.premove.value,
      autoQueen: prefs.autoQueen,
      confirmResign: prefs.confirmResign.value,
      submitMove: _submitMoveEnabledForSpeed(prefs.submitMove, game.meta.speed),
      zenMode: prefs.zenMode,
    ),
  );
}

bool _submitMoveEnabledForSpeed(SubmitMove submitMove, Speed speed) {
  return switch (speed) {
    Speed.correspondence => submitMove.choices.contains(SubmitMoveChoice.correspondence),
    Speed.classical => submitMove.choices.contains(SubmitMoveChoice.classical),
    Speed.rapid => submitMove.choices.contains(SubmitMoveChoice.rapid),
    Speed.blitz => submitMove.choices.contains(SubmitMoveChoice.blitz),
    Speed.ultraBullet || Speed.bullet => false,
  };
}

class GameController(final GameFullId gameFullId)
    extends AsyncNotifier<GameState>
    with ChatMixin<GameState> {
  final _logger = Logger('GameController');

  StreamSubscription<SocketEvent>? _socketSubscription;

  /// The zen preference as received from the server when the game was loaded.
  /// Used to restore the correct "on" state when toggling zen back on.
  Zen? _initialZenPref;

  /// Tracks moves that were played on the board, sent to the server, possibly
  /// acked, but without a move response from the server yet.
  /// After a delay, it will trigger a reload. This might fix bugs where the
  /// board is in a transient, dirty state, where clocks don't tick, eventually
  /// causing the player to flag.
  /// It will also help with lila-ws restarts.
  Timer? _transientMoveTimer;

  /// The key of the pending move message in the socket client's retries, so that a move replaces
  /// the retries of the previous one and a resync can stop them.
  String get _moveRetryKey => gameFullId.gameId.value;

  /// Callback to be called when a full reload is needed.
  VoidCallback? _onFullReload;

  final _onFlagThrottler = Throttler(const Duration(milliseconds: 500));

  /// Whether the app was put in background since the previous move was sent.
  bool _wasInBackground = false;

  /// Whether the local clock measures the think time since the server clock switched sides, so that
  /// it can be sent as the move time.
  ///
  /// Like lila's `shouldSendMoveTime`, it is only set once a clock update arrives with a move
  /// event: a clock started when the game is loaded misses the time the server clock ran before,
  /// and sending its think time would have the server count that time as lag, using up the lag
  /// compensation quota. Until then a move is sent with the average lag instead.
  bool _shouldSendMoveTime = false;

  static Uri socketUri(GameFullId gameFullId) => Uri(path: '/play/$gameFullId/v6');

  SocketPool get _socketPool => ref.read(socketPoolProvider);

  ChessClock? _clock;

  late SocketClient _socketClient;

  GameRepository get _gameRepository => ref.read(gameRepositoryProvider);

  @protected
  @override
  StringId get chatId => gameFullId.gameId;

  @protected
  @override
  String get chatReportResource => 'game/${gameFullId.gameId}';

  @protected
  @override
  bool get chatIsPublic => false;

  @protected
  @override
  Side? get chatPlayerSide => state.value?.game.youAre;

  @override
  Future<GameState> build() async {
    // [ref] is the notifier's current one: after a rebuild it belongs to the build that replaced
    // this one.
    final buildRef = ref;
    _shouldSendMoveTime = false;
    _socketClient = _openSocket();

    _onFullReload = () {
      _logger.warning('full reload triggered');
      ref.invalidateSelf();
    };

    ref.onDispose(() {
      _socketSubscription?.cancel();
      _transientMoveTimer?.cancel();
      _clock?.dispose();
      _clock = null;
      _onFlagThrottler.cancel();
      _onFullReload = null;
    });

    // The initial 'full' event is awaited through the controller's own subscription, so that
    // cancelling it on dispose always releases the socket client. A `stream.firstWhere` would add a
    // second listener that outlives the controller when the event never arrives (socket unable to
    // connect), keeping the client alive and reconnecting in the background forever.
    final fullEventCompleter = Completer<SocketEvent>();
    _socketSubscription?.cancel();
    _socketSubscription = _socketClient.stream.listen((event) {
      handleSocketEvent(event);
      if (event.topic == 'full' && !fullEventCompleter.isCompleted) {
        fullEventCompleter.complete(event);
      }
    });

    final rawFullEvent = await fullEventCompleter.future;
    final fullEvent = GameFullEvent.fromJson(rawFullEvent.data as Map<String, dynamic>);

    final game = fullEvent.game.prefs != null
        ? fullEvent.game
        : _withLocalAccountPrefsFallback(
            fullEvent.game,
            await ref.read(accountPreferencesProvider.future),
          );

    // Play "dong" sound when this is a new game and we're playing it (not spectating)
    final isMyGame = game.youAre != null;
    final noMovePlayed = game.steps.length == 1;
    if (isMyGame && noMovePlayed && game.status == GameStatus.started) {
      ref.read(soundServiceProvider).play(Sound.dong);
    }

    if (game.clock != null) {
      _clock = ChessClock(
        whiteTime: game.clock!.white,
        blackTime: game.clock!.black,
        emergencyThreshold: game.meta.clock?.emergency,
        onEmergency: onClockEmergency,
        onFlag: onFlag,
      );
      if (game.activeClockSide case final side?) {
        _clock!.startSide(side);
      }
    }

    if (game.finished) {
      _onFinishedGameLoad(fullEvent.game);
    }

    _initialZenPref = game.prefs?.zenMode;

    final chatState = await initChat(game.chat);

    // The socket takes the version of the `full` event as soon as it gets it, and the events right
    // behind it went by while there was no state to apply them to. On reconnecting, the server
    // sends the game as it is now, which [handleSocketEvent] applies to the state.
    // A build that was replaced has its result ignored, and [_socketClient] is the new build's.
    if (buildRef.mounted &&
        !_socketClient.isDisposed &&
        _socketClient.version != fullEvent.socketEventVersion) {
      _logger.fine('Events went by while the game was loading, reconnecting');
      _socketClient.connect();
    }

    return GameState(
      gameFullId: gameFullId,
      game: game,
      stepCursor: game.steps.length - 1,
      liveClock: _clock != null ? (white: _clock!.whiteTime, black: _clock!.blackTime) : null,
      chatState: chatState,
      chatDisabledViaPrefs: ref.read(gamePreferencesProvider).enableChat == false,
    );
  }

  @override
  void onForegroundLost() {
    if (_socketClient.isDisposed) {
      assert(false, 'socket client should not be disposed here');
      return;
    }
    if (!state.hasValue || !state.requireValue.game.playable) {
      return;
    }

    _wasInBackground = true;

    // real time games need the socket to stay connected otherwise lichess will think the player left
    // correspondence games can and should close the socket when the app is in background (because lichess won't send the push notification update when the player is still connected to the socket)
    if (state.requireValue.game.meta.speed == Speed.correspondence) {
      _socketClient.close();
    }
  }

  @override
  void onFocusRegained() {
    if (_socketClient.isDisposed) {
      assert(false, 'socket client should not be disposed here');
      return;
    }

    if (!state.hasValue) {
      return;
    }

    final currentClient = ref.read(socketPoolProvider).currentClient;
    if (currentClient.route != _socketClient.route) {
      _socketClient = _openSocket();
    } else if (!_socketClient.isConnected) {
      _socketClient.connect();
    }
  }

  void userMove(Move move, {bool? viaDragAndDrop, bool? isPremove}) {
    final curState = state.requireValue;

    final (Position, String) sanResult;
    try {
      sanResult = curState.game.lastPosition.makeSan(move);
    } on PlayException catch (e, st) {
      LichessBinding.instance.firebaseCrashlytics.recordError(
        'Invalid user move: $e',
        st,
        reason: 'PlayException thrown when making SAN of user move',
        information: ['move: $move', 'position: ${curState.game.lastPosition}'],
      );
      _logger.warning('Invalid user move:', e, st);
      return;
    }
    final (newPos, newSan) = sanResult;
    final sanMove = SanMove(newSan, move);

    if (curState.shouldConfirmMove && isPremove != true) {
      state = AsyncValue.data(curState.copyWith(moveToConfirm: move));
      _playMoveFeedback(sanMove, skipAnimationDelay: viaDragAndDrop ?? false);
      return;
    }

    final newStep = GameStep(
      position: newPos,
      sanMove: sanMove,
      diff: MaterialDiff.fromPosition(newPos),
    );

    state = AsyncValue.data(
      curState.copyWith(
        game: curState.game.copyWith(steps: curState.game.steps.add(newStep)),
        stepCursor: curState.stepCursor + 1,
      ),
    );

    _playMoveFeedback(sanMove, skipAnimationDelay: viaDragAndDrop ?? false);

    _sendMoveToSocket(move, isPremove: isPremove ?? false);
  }

  /// Called if the player cancels the move when confirm move preference is enabled
  void cancelMove() {
    final curState = state.requireValue;
    if (curState.game.steps.isEmpty) {
      assert(false, 'game steps cannot be empty on cancel move');
      return;
    }
    final (GameState newState, bool _) = _tryCancelMoveConfirmation(curState);
    state = AsyncValue.data(newState);
  }

  (GameState, bool) _tryCancelMoveConfirmation(GameState curState) {
    if (curState.moveToConfirm == null) {
      return (curState, false);
    }
    return (curState.copyWith(moveToConfirm: null), true);
  }

  /// Called if the player confirms the move when confirm move preference is enabled
  void confirmMove() {
    final curState = state.requireValue;
    final moveToConfirm = curState.moveToConfirm;
    if (moveToConfirm == null) {
      assert(false, 'moveToConfirm must not be null on confirm move');
      return;
    }

    final (Position, String) sanResult;
    try {
      sanResult = curState.game.lastPosition.makeSan(moveToConfirm);
    } on PlayException catch (e, st) {
      LichessBinding.instance.firebaseCrashlytics.recordError(
        'Invalid confirm move: $e',
        st,
        reason: 'PlayException thrown when making SAN of confirm move',
        information: ['move: $moveToConfirm', 'position: ${curState.game.lastPosition}'],
      );
      _logger.warning('Invalid confirm move:', e, st);
      state = AsyncValue.data(curState.copyWith(moveToConfirm: null));
      return;
    }
    final (newPos, newSan) = sanResult;
    final sanMove = SanMove(newSan, moveToConfirm);
    final newStep = GameStep(
      position: newPos,
      sanMove: sanMove,
      diff: MaterialDiff.fromPosition(newPos),
    );

    state = AsyncValue.data(
      curState.copyWith(
        game: curState.game.copyWith(steps: curState.game.steps.add(newStep)),
        stepCursor: curState.stepCursor + 1,
        moveToConfirm: null,
      ),
    );

    ref.read(soundServiceProvider).play(.confirmation);

    _sendMoveToSocket(moveToConfirm, isPremove: false);
  }

  void cursorAt(int cursor) {
    if (state.hasValue) {
      final currentCursor = state.requireValue.stepCursor;
      if (currentCursor == cursor) {
        return;
      }
      final (newState, _) = _tryCancelMoveConfirmation(state.requireValue);
      state = AsyncValue.data(newState.copyWith(stepCursor: cursor));
      final san = state.requireValue.game.stepAt(cursor).sanMove?.san;
      if (san != null) {
        _playReplayMoveSound(san);
        HapticFeedback.lightImpact();
      }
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
        final (newState, didCancel) = _tryCancelMoveConfirmation(curState);
        state = AsyncValue.data(
          newState.copyWith(stepCursor: didCancel ? newState.stepCursor : newState.stepCursor - 1),
        );
        final san = state.requireValue.game.stepAt(state.requireValue.stepCursor).sanMove?.san;
        if (san != null) {
          _playReplayMoveSound(san);
        }
      }
    }
  }

  Future<void> toggleBookmark() async {
    if (state.hasValue) {
      final toggledBookmark = !(state.requireValue.game.bookmarked ?? false);
      await ref
          .read(accountServiceProvider)
          .setGameBookmark(gameFullId.gameId, bookmark: toggledBookmark);

      if (!ref.mounted) return;

      state = AsyncValue.data(
        state.requireValue.copyWith(
          game: state.requireValue.game.copyWith(bookmarked: toggledBookmark),
        ),
      );
    }
  }

  void toggleMoveConfirmation() {
    final curState = state.requireValue;
    state = AsyncValue.data(
      curState.copyWith(moveConfirmSettingOverride: !(curState.moveConfirmSettingOverride ?? true)),
    );
  }

  void toggleZenMode() {
    final curState = state.requireValue;
    final curZen = curState.game.prefs?.zenMode ?? Zen.no;
    final initial = _initialZenPref;
    final newZen = curZen == Zen.no
        ? (initial != null && initial != Zen.no ? initial : Zen.gameAuto)
        : Zen.no;
    state = AsyncValue.data(
      curState.copyWith.game(prefs: curState.game.prefs?.copyWith(zenMode: newZen)),
    );
    ref.read(accountPreferencesProvider.notifier).setZen(newZen);
  }

  void toggleAutoQueen() {
    final curState = state.requireValue;
    state = AsyncValue.data(
      curState.copyWith(autoQueenSettingOverride: !(curState.autoQueenSettingOverride ?? true)),
    );
  }

  void onToggleChat(bool isChatEnabled) {
    state = AsyncValue.data(state.requireValue.copyWith(chatDisabledViaPrefs: !isChatEnabled));
    if (isChatEnabled) {
      // if chat is enabled, we need to resync the game data to get the chat messages
      _reloadGame();
    }
  }

  /// Play a sound when the clock is about to run out
  Future<void> onClockEmergency(Side activeSide) async {
    if (activeSide != state.value?.game.youAre) return;
    final shouldPlay = await ref.read(clockSoundProvider.future);
    if (shouldPlay) {
      ref.read(soundServiceProvider).play(Sound.lowTime);
    }
  }

  void onFlag() {
    _onFlagThrottler(() {
      if (state.hasValue) {
        _socketClient.send('flag', state.requireValue.game.sideToMove.name);
      }
    });
  }

  void moreTime() {
    _socketClient.send('moretime', null);
  }

  void berserk() {
    if (state.value?.canBerserk == true && state.value?.hasBerserked == false) {
      _socketClient.send('berserk', null);
    }
  }

  void abortGame() {
    _socketClient.send('abort', null);
  }

  void resignGame() {
    _socketClient.send('resign', null);
  }

  void forceResign() {
    _socketClient.send('resign-force', null);
  }

  void forceDraw() {
    _socketClient.send('draw-force', null);
  }

  void claimDraw() {
    _socketClient.send('draw-claim', null);
  }

  void offerOrAcceptDraw() {
    _socketClient.send('draw-yes', null);
  }

  void cancelOrDeclineDraw() {
    _socketClient.send('draw-no', null);
  }

  void offerTakeback() {
    _socketClient.send('takeback-yes', null);
  }

  void acceptTakeback() {
    _socketClient.send('takeback-yes', null);
  }

  void cancelOrDeclineTakeback() {
    _socketClient.send('takeback-no', null);
  }

  void proposeOrAcceptRematch() {
    _socketClient.send('rematch-yes', null);
  }

  Future<void> challengeRematch() async {
    final repository = ref.read(challengeRepositoryProvider);
    await repository.rematchOfGame(gameFullId.gameId);
    // The server doesn't return the created challenge, so fetch the outgoing
    // challenges to find it, which allows the user to cancel it later.
    final challenges = await repository.list();
    if (!ref.mounted) return;
    final challenge = challenges.outward.firstWhereOrNull((c) => c.rematchOf == gameFullId.gameId);
    final curState = state.requireValue;
    state = AsyncValue.data(curState.copyWith(correspondenceRematchId: challenge?.id));
  }

  /// Cancels the rematch challenge previously created by [challengeRematch].
  Future<void> cancelRematchChallenge() async {
    final challengeId = state.requireValue.correspondenceRematchId;
    if (challengeId == null) return;
    await ref.read(challengeRepositoryProvider).cancel(challengeId);
    if (!ref.mounted) return;
    state = AsyncValue.data(state.requireValue.copyWith(correspondenceRematchId: null));
  }

  void declineRematch() {
    _socketClient.send('rematch-no', null);
  }

  SocketClient _openSocket() {
    return _socketPool.open(
      socketUri(gameFullId),
      forceReconnect: true,
      onEventGapFailure: () {
        _onFullReload?.call();
      },
    );
  }

  /// Update the internal clock on clock server event
  void _updateClock({
    required Duration white,
    required Duration black,
    required Side? activeSide,
    Duration? lag,
  }) {
    _clock?.setTimes(whiteTime: white, blackTime: black);
    if (activeSide != null) {
      _clock?.startSide(activeSide, delay: lag);
    } else {
      _clock?.stop();
    }
  }

  /// Sends [move] to the server, with the move time when it is known, as the web client does.
  ///
  /// A premove is sent with a zero move time, so that the server counts all the time it took to
  /// reach it as lag. A move made while the local clock is not ticking (before both players have
  /// moved), or before [_shouldSendMoveTime] is set, is sent without a move time but with the
  /// average lag, which the server uses instead.
  void _sendMoveToSocket(Move move, {required bool isPremove}) {
    final clock = _clock;
    final wasRunning = clock?.isRunning ?? false;
    final thinkTime = clock?.stop();
    final Duration? moveTime = clock == null || !_shouldSendMoveTime
        ? null
        : isPremove
        ? Duration.zero
        : wasRunning
        ? thinkTime
        : null;
    final withLag = clock != null && (!_shouldSendMoveTime || !wasRunning);

    final (topic, data) = switch (move) {
      NormalMove() => ('move', {'u': move.uci}),
      DropMove(:final role, :final to) => ('drop', {'role': role.name, 'pos': to.name}),
    };

    final withBlur = _wasInBackground;
    _wasInBackground = false;
    final payload = {
      ...data,
      if (moveTime != null) 's': (moveTime.inMilliseconds * 0.1).round().toRadixString(36),
      if (withBlur) 'b': 1,
    };
    _logger.fine(
      'Sending $topic $payload (move time: ${moveTime?.inMilliseconds} ms, think time: '
      '${thinkTime?.inMilliseconds} ms, premove: $isPremove, clock was running: $wasRunning, '
      'with lag: $withLag)',
    );
    _socketClient.send(topic, payload, ackable: true, retryKey: _moveRetryKey, withLag: withLag);

    // A move sent before the event of the previous one came back replaces its timer: left running,
    // that one would reload the game 10 s later for nothing.
    _transientMoveTimer?.cancel();
    _transientMoveTimer = Timer(const Duration(seconds: 10), () {
      _logger.fine('No move event 10 s after sending $topic $payload, reloading the game');
      _reloadGame();
    });
  }

  /// Move feedback while playing
  void _playMoveFeedback(SanMove sanMove, {bool skipAnimationDelay = false}) {
    final pieceAnimationDuration = state.value?.hasPieceAnimation == true
        ? ref.read(boardPreferencesProvider).pieceAnimationDuration
        : Duration.zero;
    final delay = pieceAnimationDuration ~/ 2;

    if (skipAnimationDelay || delay <= Duration.zero) {
      _moveFeedback(sanMove);
    } else {
      Timer(delay, () {
        _moveFeedback(sanMove);
      });
    }
  }

  void _moveFeedback(SanMove sanMove) {
    final isCheck = sanMove.san.contains('+');
    if (sanMove.san.contains('x')) {
      ref
          .read(moveFeedbackServiceProvider)
          .captureFeedback(state.requireValue.game.meta.variant, check: isCheck);
    } else {
      ref.read(moveFeedbackServiceProvider).moveFeedback(check: isCheck);
    }
  }

  /// Play the sound when replaying moves
  void _playReplayMoveSound(String san) {
    final soundService = ref.read(soundServiceProvider);
    if (san.contains('x')) {
      soundService.play(Sound.capture);
    } else {
      soundService.play(Sound.move);
    }
  }

  /// Whether the move on the board at [ply] is [uci], or there is no move at [ply] to compare it
  /// with. Castling compares equal whether it is written king to rook or king two squares.
  bool _hasMoveAt(PlayableGame game, {required int ply, required String uci}) {
    final index = game.steps.indexWhere((step) => step.position.ply == ply);
    final localMove = index > 0 ? game.steps[index].sanMove?.move : null;
    final serverMove = Move.parse(uci);
    if (localMove == null || serverMove == null) return true;
    final before = game.steps[index - 1].position;
    return before.normalizeMove(localMove) == before.normalizeMove(serverMove);
  }

  /// Reload game
  void _reloadGame() {
    _logger.info('Reloading game data');
    _socketClient.connect();
  }

  @protected
  @override
  void updateChatState(ChatState newState) {
    state = AsyncValue.data(state.requireValue.copyWith(chatState: newState));
  }

  @override
  void handleSocketEvent(SocketEvent event, [bool hasRetried = false]) {
    super.handleSocketEvent(event);
    // If we are unmounting ignore incoming socket traffic
    if (!ref.mounted) return;

    if (!state.hasValue) {
      if (event.version != null) {
        _logger.warning('received $event while game state not yet available');
        // not sure whether this can happen so log it
        LichessBinding.instance.firebaseCrashlytics.recordError(
          'received $event while game state not yet available',
          null,
          reason: 'versioned socket event received before game state available',
          information: ['event.type: ${event.topic}'],
        );
      }
      return;
    }

    switch (event.topic) {
      // First message sent when the socket is reconnected
      case 'full':
        final fullEvent = GameFullEvent.fromJson(event.data as Map<String, dynamic>);

        // The resync replaces our steps with the server's authoritative ones, so any
        // optimistically-applied move is now either confirmed or gone: clear the pending-move
        // marker, and stop the periodic retries of the move, or one could play it after the board
        // has shown it undone. A copy already sent when the socket opened, before this event, may
        // still be played: the move event handler reloads the game if the board has moved on since.
        _transientMoveTimer?.cancel();
        _socketClient.cancelAck(_moveRetryKey);

        final curState = state.requireValue;

        final newGame = _withLocalAccountPrefsFallback(
          fullEvent.game,
          ref.read(accountPreferencesProvider).value ?? defaultAccountPreferences,
        );
        final isOpponentOnGame =
            newGame.playerOf(newGame.youAre?.opposite ?? Side.white).onGame ?? false;

        // A pending (unconfirmed) move was selected for the previous live
        // position. If the server resync changed that position (e.g. a takeback),
        // the move could be applied to a different position and render an illegal
        // one, so it must be dropped.
        final positionChanged = newGame.lastPosition.fen != curState.game.lastPosition.fen;

        state = AsyncValue.data(
          state.requireValue.copyWith(
            game: newGame,
            // Clamp in case a takeback happened to prevent problems with cursorForward()
            stepCursor: curState.isReplaying
                ? curState.stepCursor.clamp(0, newGame.steps.length - 1)
                : newGame.steps.length - 1,
            moveToConfirm: curState.isReplaying || positionChanged ? null : curState.moveToConfirm,
            opponentLeftCountdown: isOpponentOnGame ? null : curState.opponentLeftCountdown,
          ),
        );

        if (newGame.clock != null) {
          final activeSide = state.requireValue.activeClockSide;
          // The think time stays valid only if the clock keeps ticking for the same side: a clock
          // (re)started now would miss the time the server clock already ran.
          if (_clock?.isRunning != true || _clock?.activeSide != activeSide) {
            _shouldSendMoveTime = false;
          }
          _updateClock(
            white: newGame.clock!.white,
            black: newGame.clock!.black,
            activeSide: activeSide,
          );
        }

      // Server asking for a resync
      case 'resync':
        _onFullReload?.call();

      // Server asking for a reload, or in some cases the reload itself contains
      // another topic message
      case 'reload':
        if (event.data is Map<String, dynamic>) {
          final data = event.data as Map<String, dynamic>;
          if (data['t'] == null) {
            _reloadGame();
            return;
          }
          final reloadEvent = SocketEvent(topic: data['t'] as String, data: data['d']);
          handleSocketEvent(reloadEvent);
        } else {
          _reloadGame();
        }

      // Move event, received after sending a move or receiving a move from the
      // opponent
      case 'move' || 'drop':
        final curState = state.requireValue;
        final data = MoveEvent.fromJson(event.data as Map<String, dynamic>);
        final playedSide = data.ply.isOdd ? Side.white : Side.black;
        final lastPly = curState.game.lastPly;
        final outcome = data.ply == lastPly + 1
            ? 'adding it to the board'
            : data.ply <= lastPly
            ? 'already on the board'
            : 'skipped, a ply is missing';
        _logger.fine(
          'Received ${event.topic} v${event.version} ${event.data} '
          '(${playedSide == curState.game.youAre ? 'own' : 'opponent'} move, '
          'local last ply: $lastPly, $outcome)',
        );

        // A move at a ply the board already has must be the one on the board. Otherwise the board
        // went its own way, e.g. a move sent when the socket opened was played after the resync
        // had undone it, and another move was made on the board in between. The server rejected
        // that one, and only a reload brings the board back in line with it. The pending move was
        // made in a position the server never had: its retries stop now, as the reconnect would
        // resend it before the resync, and it could be legal and get played by then.
        if (data.ply <= lastPly && !_hasMoveAt(curState.game, ply: data.ply, uci: data.uci)) {
          _logger.warning(
            'Received ${event.topic} ${data.uci} at ply ${data.ply}, which is not the move on the '
            'board, reloading the game',
          );
          _socketClient.cancelAck(_moveRetryKey);
          _reloadGame();
          return;
        }

        GameState newState = curState.copyWith(
          game: curState.game.copyWith(
            isThreefoldRepetition: data.threefold,
            winner: data.winner,
            status: data.status ?? curState.game.status,
            // Update forecast: keep only the lines with the move that was just played and remove the first move
            correspondenceForecast: curState.game.correspondenceForecast
                ?.where((line) => line.firstOrNull?.move.uci == data.uci)
                .map((line) => line.removeAt(0))
                .where((line) => line.isNotEmpty)
                .toIList(),
          ),
        );

        if (playedSide == curState.game.youAre) {
          _transientMoveTimer?.cancel();
        }

        // add opponent move
        if (data.ply == curState.game.lastPly + 1) {
          final lastPos = curState.game.lastPosition;
          final move = Move.parse(data.uci)!;
          final sanMove = SanMove(data.san, move);
          final newPos = lastPos.playUnchecked(move);
          final newStep = GameStep(
            sanMove: sanMove,
            position: newPos,
            diff: MaterialDiff.fromPosition(newPos),
          );

          newState = newState.copyWith(
            game: newState.game.copyWith(steps: newState.game.steps.add(newStep)),
            // Clear any pending move confirmation since the position has changed.
            moveToConfirm: null,
          );

          if (!curState.isReplaying) {
            newState = newState.copyWith(stepCursor: newState.stepCursor + 1);

            _playMoveFeedback(sanMove);
          }
        }

        if (data.clock != null) {
          final lag = newState.game.playable && newState.game.isMyTurn
              // my own clock doesn't need to be compensated for
              ? Duration.zero
              // server will send the lag only if it's more than 10ms
              // default lag of 10ms is also used by web client
              : data.clock?.lag ?? const Duration(milliseconds: 10);

          _shouldSendMoveTime = true;
          _updateClock(
            white: data.clock!.white,
            black: data.clock!.black,
            lag: lag,
            activeSide: newState.activeClockSide,
          );

          if (newState.game.clock != null) {
            // we don't rely on these values to display the clock, but let's keep
            // the game object in sync
            newState = newState.copyWith.game.clock!(
              white: data.clock!.white,
              black: data.clock!.black,
            );
          } else if (newState.game.correspondenceClock != null) {
            newState = newState.copyWith.game.correspondenceClock!(
              white: data.clock!.white,
              black: data.clock!.black,
              resetId: DateTime.now().millisecondsSinceEpoch,
            );
          }
        }

        if (newState.game.expiration != null) {
          if (newState.game.steps.length > 2) {
            newState = newState.copyWith.game(expiration: null);
          } else {
            newState = newState.copyWith.game(
              expiration: (
                idle: newState.game.expiration!.idle,
                timeToMove: curState.game.expiration!.timeToMove,
                movedAt: DateTime.now(),
              ),
            );
          }
        }

        if (curState.game.meta.speed == Speed.correspondence) {
          ref.read(correspondenceServiceProvider).updateStoredGame(gameFullId, newState.game);
          ref.read(ongoingGamesProvider.notifier).updateGame(gameFullId, newState.game);
        }

        state = AsyncValue.data(newState);

      // End game event
      case 'endData':
        final endData = GameEndEvent.fromJson(event.data as Map<String, dynamic>);

        // A move (typically an auto-fired premove) may have been applied
        // optimistically to the board but never confirmed by the server because
        // the game ended first — e.g. the player flagged, so the premove was
        // rejected. The transient move timer is still active in that case. Roll
        // the unconfirmed move back so the final position (and the result text
        // derived from it) matches the server.
        // See https://github.com/lichess-org/mobile/issues/2130.
        GameState curState = state.requireValue;
        if (_transientMoveTimer?.isActive == true && curState.game.steps.length > 1) {
          final confirmedSteps = curState.game.steps.removeLast();
          curState = curState.copyWith(
            game: curState.game.copyWith(steps: confirmedSteps),
            stepCursor: curState.stepCursor.clamp(0, confirmedSteps.length - 1),
            moveToConfirm: null,
          );
          state = AsyncValue.data(curState);
        }
        _transientMoveTimer?.cancel();

        GameState newState = curState.copyWith(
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
          );
          _updateClock(
            white: endData.clock!.white,
            black: endData.clock!.black,
            activeSide: newState.activeClockSide,
          );
        }

        if (curState.game.lastPosition.fullmoves > 1) {
          Timer(const Duration(milliseconds: 500), () {
            if (!ref.mounted) return;
            ref.read(soundServiceProvider).play(Sound.dong);
          });
        }

        if (curState.game.meta.speed == Speed.correspondence) {
          ref.read(correspondenceServiceProvider).updateStoredGame(gameFullId, newState.game);
          ref.read(ongoingGamesProvider.notifier).updateGame(gameFullId, newState.game);
        }

        state = AsyncValue.data(newState);

        if (!newState.game.aborted) {
          _getPostGameData()
              .then((data) {
                if (!ref.mounted) return;
                final game = _mergePostGameData(state.requireValue.game, data);
                state = AsyncValue.data(state.requireValue.copyWith(game: game));
                _storeGame(game);
              })
              .catchError((Object e, StackTrace s) {
                _logger.warning('Could not get post game data', e, s);
              });
        }

      case 'clockInc':
        final data = event.data as Map<String, dynamic>;
        final side = pick(data['color']).asSideOrNull();
        final newClock = pick(data['total'])
            .letOrNull((it) => Duration(milliseconds: it.asIntOrThrow() * 10));
        final curState = state.requireValue;

        if (side != null && newClock != null) {
          _clock?.setTime(side, newClock);

          // sync game clock object even if it's not used to display the clock
          final newState = side == Side.white
              ? curState.copyWith.game.clock!(white: newClock)
              : curState.copyWith.game.clock!(black: newClock);
          state = AsyncValue.data(newState);
        }

      // Crowd event, sent when a player quits or joins the game
      case 'crowd':
        final data = event.data as Map<String, dynamic>;
        final whiteOnGame = data['white'] as bool?;
        final blackOnGame = data['black'] as bool?;
        final curState = state.requireValue;
        final opponent = curState.game.youAre?.opposite;
        GameState newState = curState;
        if (whiteOnGame != null) {
          newState = newState.copyWith.game(white: newState.game.white.setOnGame(whiteOnGame));
          if (opponent == Side.white && whiteOnGame == true) {
            newState = newState.copyWith(opponentLeftCountdown: null);
          }
        }
        if (blackOnGame != null) {
          newState = newState.copyWith.game(black: newState.game.black.setOnGame(blackOnGame));
          if (opponent == Side.black && blackOnGame == true) {
            newState = newState.copyWith(opponentLeftCountdown: null);
          }
        }
        final watcherData = data['watchers'];
        if (watcherData != null && watcherData is Map<String, dynamic>) {
          final nb = watcherData['nb'] as int? ?? 0;
          final users =
              (watcherData['users'] as List<dynamic>?)?.map((e) => e.toString()).toIList() ??
              const IList.empty();
          newState = newState.copyWith(nbWatchers: nb, watcherNames: users);
        }

        state = AsyncValue.data(newState);

      // Gone event, sent when the opponent has quit the game for long enough
      // than we can claim victory
      case 'gone':
        final isGone = event.data as bool;
        GameState newState = state.requireValue;
        final youAre = newState.game.youAre;
        newState = newState.copyWith.game(
          white: youAre == Side.white ? newState.game.white : newState.game.white.setGone(isGone),
          black: youAre == Side.black ? newState.game.black : newState.game.black.setGone(isGone),
        );
        state = AsyncValue.data(newState);

      // Event sent when the opponent has quit the game, to display a countdown
      // before claiming victory is possible
      case 'goneIn':
        final timeLeft = Duration(seconds: event.data as int);
        state = AsyncValue.data(
          state.requireValue.copyWith(opponentLeftCountdown: (timeLeft, DateTime.now())),
        );

      // Event sent when a player adds or cancels a draw offer
      case 'drawOffer':
        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith(
            lastDrawOfferAtPly: side != null && side == curState.game.youAre
                ? curState.game.lastPly
                : curState.lastDrawOfferAtPly,
            game: curState.game.copyWith(
              white: curState.game.white.copyWith(
                offeringDraw: side == null ? null : side == Side.white,
              ),
              black: curState.game.black.copyWith(
                offeringDraw: side == null ? null : side == Side.black,
              ),
            ),
          ),
        );

      // Event sent when a player adds or cancels a takeback offer
      case 'takebackOffers':
        final data = event.data as Map<String, dynamic>;
        final white = pick(data['white']).asBoolOrNull();
        final black = pick(data['black']).asBoolOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith(
            game: curState.game.copyWith(
              white: curState.game.white.copyWith(proposingTakeback: white ?? false),
              black: curState.game.black.copyWith(proposingTakeback: black ?? false),
            ),
          ),
        );

      // Event sent when a player adds or cancels a rematch offer
      case 'rematchOffer':
        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith(
            game: curState.game.copyWith(
              white: curState.game.white.copyWith(
                offeringRematch: side == null ? null : side == Side.white,
              ),
              black: curState.game.black.copyWith(
                offeringRematch: side == null ? null : side == Side.black,
              ),
            ),
          ),
        );

      // Event sent when a rematch is taken. Not used for now, except to prevent
      // sending another rematch offer, which should not happen
      case 'rematchTaken':
        final nextId = pick(event.data).asGameIdOrThrow();
        state = AsyncValue.data(state.requireValue.copyWith.game(rematch: nextId));

      // Event sent after a rematch is taken, to redirect to the new game
      case 'redirect':
        final data = event.data as Map<String, dynamic>;
        final fullId = pick(data['id']).asGameFullIdOrThrow();
        state = AsyncValue.data(state.requireValue.copyWith(redirectGameId: fullId));

      case 'analysisProgress':
        final data = ServerEvalEvent.fromJson(event.data as Map<String, dynamic>);
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith.game(
            white: curState.game.white.copyWith(analysis: data.analysis?.white),
            black: curState.game.black.copyWith(analysis: data.analysis?.black),
            evals: data.evals,
          ),
        );

      case 'berserk':
        ref.read(soundServiceProvider).play(Sound.berserk);

        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;

        state = AsyncValue.data(
          curState.copyWith.game(
            white: curState.game.white.copyWith(
              berserk: side == Side.white || curState.game.white.berserk == true,
            ),
            black: curState.game.black.copyWith(
              berserk: side == Side.black || curState.game.black.berserk == true,
            ),
          ),
        );
    }
  }

  Future<void> _storeGame(PlayableGame game) async {
    if (game.finished) {
      final gameStorage = await ref.read(gameStorageProvider.future);
      final existing = await gameStorage.fetch(gameId: gameFullId.gameId);
      final finishedAt = existing?.data.lastMoveAt ?? DateTime.now();
      await gameStorage.save(game.toExportedGame(finishedAt: finishedAt));
    }
  }

  Future<ExportedGame> _getPostGameData() {
    return _gameRepository.getGame(gameFullId.gameId);
  }

  Future<void> _onFinishedGameLoad(PlayableGame game) async {
    if (game.meta.speed == Speed.correspondence) {
      ref.read(correspondenceServiceProvider).updateStoredGame(gameFullId, game);
    }

    PlayableGame gameWithPostData = game;
    try {
      final result = await _getPostGameData();
      gameWithPostData = _mergePostGameData(game, result, rewriteSteps: true);
    } catch (e, st) {
      _logger.warning('Could not get post game data', e, st);
    }

    await _storeGame(gameWithPostData);

    if (!ref.mounted) return;

    state = AsyncValue.data(state.requireValue.copyWith(game: gameWithPostData));
  }

  PlayableGame _mergePostGameData(
    PlayableGame game,
    ExportedGame data, {

    /// Whether to rewrite the steps with the clock data from the archived game
    ///
    /// This should not be done when the game has just finished, because we
    /// don't want to confuse the user with a changing clock.
    bool rewriteSteps = false,
  }) {
    IList<GameStep> newSteps = game.steps;
    if (rewriteSteps && game.meta.clock != null && data.clocks != null) {
      final initialTime = game.meta.clock!.initial;
      newSteps = game.steps.mapIndexed((index, element) {
        if (index == 0) {
          return element.copyWith(archivedWhiteClock: initialTime, archivedBlackClock: initialTime);
        }
        final prevClock = index > 1 ? data.clocks![index - 2] : initialTime;
        final stepClock = data.clocks![index - 1];
        return element.copyWith(
          archivedWhiteClock: index.isOdd ? stepClock : prevClock,
          archivedBlackClock: index.isEven ? stepClock : prevClock,
        );
      }).toIList();
    }

    return game.copyWith(
      steps: newSteps,
      clocks: data.clocks,
      meta: game.meta.copyWith(opening: data.meta.opening, division: data.meta.division),
      white: game.white.copyWith(analysis: data.white.analysis),
      black: game.black.copyWith(analysis: data.black.analysis),
      evals: data.evals,
    );
  }
}

typedef LiveGameClock = ({ValueListenable<Duration> white, ValueListenable<Duration> black});

@freezed
sealed class const GameState._() with _$GameState, ChatMixinState {
  const factory({
    @Default(0) int nbWatchers,
    @Default(IList<String>.empty()) IList<String> watcherNames,
    required GameFullId gameFullId,
    required PlayableGame game,
    required int stepCursor,
    required LiveGameClock? liveClock,
    int? lastDrawOfferAtPly,
    (Duration, DateTime)? opponentLeftCountdown,

    /// Game only setting to override the account preference
    bool? moveConfirmSettingOverride,

    /// Game only setting to override the account preference
    bool? autoQueenSettingOverride,

    /// Set if confirm move preference is enabled and player played a move
    Move? moveToConfirm,

    /// Game full id used to redirect to the new game of the rematch
    GameFullId? redirectGameId,

    /// Id of the rematch challenge created when the opponent is offline in a
    /// clockless game (see [GameController.challengeRematch]).
    ChallengeId? correspondenceRematchId,

    ChatState? chatState,

    required bool chatDisabledViaPrefs,
  }) = _GameState;

  /// The [Position] at the current cursor.
  Position get currentPosition {
    if (moveToConfirm != null) {
      final lastPos = game.lastPosition;
      return lastPos.playUnchecked(moveToConfirm!);
    }
    return game.positionAt(stepCursor);
  }

  /// Whether the zen mode is active.
  ///
  /// For finished games, only [Zen.yes] keeps zen mode active.
  /// For playable games, zen is active when account pref is [Zen.yes] or [Zen.gameAuto].
  bool get isZenModeActive => game.playable ? isZenModeEnabled : game.prefs?.zenMode == Zen.yes;

  /// Whether zen mode is enabled by account preference
  bool get isZenModeEnabled {
    final prefs = game.prefs;
    if (prefs == null) return false;
    return switch (prefs.zenMode) {
      Zen.no => false,
      Zen.yes => true,
      Zen.gameAuto => true,
    };
  }

  /// Whether piece animations are enabled for this game. Animations are disabled for bullet and ultrabullet games.
  bool get hasPieceAnimation => game.meta.speed != .bullet && game.meta.speed != .ultraBullet;

  bool get canPremove => game.meta.speed != Speed.correspondence;
  bool get canAutoQueen => autoQueenSettingOverride ?? (game.prefs?.autoQueen == AutoQueen.always);
  bool get canAutoQueenOnPremove =>
      autoQueenSettingOverride ??
      (game.prefs?.autoQueen == AutoQueen.always || game.prefs?.autoQueen == AutoQueen.premove);
  bool get shouldConfirmMove => moveConfirmSettingOverride ?? game.prefs?.submitMove ?? false;

  bool get isReplaying => stepCursor < game.steps.length - 1;
  bool get canGoForward => stepCursor < game.steps.length - 1;
  bool get canGoBackward => stepCursor > 0;

  bool get canBerserk =>
      game.meta.tournament?.berserkable == true &&
      game.playable &&
      game.steps.length <= 2 &&
      game.youAre != null;
  bool get hasBerserked => game.youAre != null && game.playerOf(game.youAre!).berserk == true;

  // Only if this game is part of a tournament
  TournamentMeta? get tournament => game.meta.tournament;

  bool get canGetNewOpponent =>
      !game.playable &&
      game.meta.speed != Speed.correspondence &&
      (game.source == GameSource.lobby || game.source == GameSource.pool);

  bool get canOfferDraw => game.drawable && (lastDrawOfferAtPly ?? -99) < game.lastPly - 20;

  bool get canShowClaimWinCountdown =>
      !game.isMyTurn &&
      game.resignable &&
      (game.meta.rules == null || !game.meta.rules!.contains(GameRule.noClaimWin));

  bool get canOfferRematch => game.rematch == null && game.rematchable;

  /// Time left to move for the active player if an expiration is set
  Duration? get timeToMove {
    if (!game.playable || game.expiration == null) {
      return null;
    }
    final timeLeft =
        game.expiration!.movedAt.difference(DateTime.now()) + game.expiration!.timeToMove;

    if (timeLeft.isNegative) {
      return Duration.zero;
    }
    return timeLeft;
  }

  /// The side whose clock is ticking, see [PlayableGame.activeClockSide].
  Side? get activeClockSide => game.activeClockSide;

  String get analysisPgn => game.makePgn();

  AnalysisOptions get analysisOptions => game.finished
      ? AnalysisOptions.archivedGame(
          orientation: game.youAre ?? Side.white,
          initialMoveCursor: stepCursor,
          gameId: gameFullId.gameId,
        )
      : game.playable && game.meta.speed == Speed.correspondence && game.youAre != null
      ? AnalysisOptions.activeCorrespondenceGame(
          orientation: game.youAre ?? Side.white,
          initialMoveCursor: stepCursor,
          gameFullId: gameFullId,
        )
      : AnalysisOptions.pgn(
          id: gameFullId.gameId,
          orientation: game.youAre ?? Side.white,
          initialMoveCursor: stepCursor,
          pgn: game.makePgn(),
          variant: game.meta.variant,
          isComputerAnalysisAllowed: false,
        );

  GameChatOptions? get chatOptions =>
      chatDisabledViaPrefs || isZenModeActive || game.meta.tournament != null
      ? null
      : GameChatOptions(
          id: gameFullId,
          opponent: game.youAre != null ? game.playerOf(game.youAre!.opposite).user : null,
        );

  @override
  bool get chatEnabled => chatOptions != null;
}
