import 'dart:io';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';

part 'picture_in_picture.freezed.dart';

/// A player shown in the Picture in Picture window.
@freezed
sealed class const PictureInPicturePlayer._() with _$PictureInPicturePlayer {
  const factory({
    required String name,
    String? title,

    /// Remaining time as of [PictureInPictureBoard.clockAt].
    Duration? clock,

    /// The player's score once the game is over: "1", "0" or "½".
    String? score,
  }) = _PictureInPicturePlayer;

  Map<String, Object?> toJson() => {
    'name': name,
    'title': title,
    'clock': clock?.inMilliseconds,
    'score': score,
  };
}

/// The board shown in the Picture in Picture window.
///
/// Must match `PictureInPictureBoard` in `ios/Runner/PictureInPictureBoardView.swift`.
@freezed
sealed class const PictureInPictureBoard._() with _$PictureInPictureBoard {
  const factory({
    /// The board part of the FEN.
    required String fen,

    /// The last move, in UCI notation.
    String? lastMove,
    required Side orientation,
    required PictureInPicturePlayer white,
    required PictureInPicturePlayer black,

    /// The side whose clock is running, if any.
    Side? activeClock,

    /// When the clocks were read.
    required DateTime clockAt,
  }) = _PictureInPictureBoard;

  /// The scores of a finished game, by side, from its [winner]: null for a draw.
  static ({String white, String black}) scoresOf(Side? winner) => switch (winner) {
    Side.white => (white: '1', black: '0'),
    Side.black => (white: '0', black: '1'),
    null => (white: '½', black: '½'),
  };

  Map<String, Object?> toJson() => {
    'fen': fen,
    'lastMove': lastMove,
    'orientation': orientation.name,
    'white': white.toJson(),
    'black': black.toJson(),
    'activeClock': activeClock?.name,
    'clockAt': clockAt.millisecondsSinceEpoch.toDouble(),
  };
}

/// A provider for [PictureInPicture].
final pictureInPictureProvider = Provider<PictureInPicture>((Ref ref) {
  final pip = PictureInPicture(ref.read(socketPoolProvider));
  ref.onDispose(pip.dispose);
  return pip;
}, name: 'PictureInPictureProvider');

/// Shows the board of a live game in a Picture in Picture window while the app is in the
/// background, through the `mobile.lichess.org/picture_in_picture` channel. iOS only for now: a
/// no-op on other platforms.
///
/// The screen showing a live game (game, TV, broadcast) sets its board with [sync]: the window
/// then opens by itself when the app goes to the background. While it is shown, the app keeps
/// running and the socket stays open, so the window follows the game. If the user closes the
/// window, the app goes back to the usual background behaviour: iOS suspends it.
class PictureInPicture(final SocketPool _socketPool) {
  this {
    if (_isIOS) _channel.setMethodCallHandler(_handleCall);
  }

  static const _channel = MethodChannel('mobile.lichess.org/picture_in_picture');

  static final _log = Logger('PictureInPicture');

  static bool get _isIOS => Platform.isIOS;

  /// Whether the device supports Picture in Picture: not every iPhone, nor the iPhone simulator.
  late final Future<bool> _isSupported = _isIOS ? _querySupport() : Future.value(false);

  /// The source of the board last set, the last screen to call [sync] with a board.
  Object? _owner;

  /// The board last set.
  PictureInPictureBoard? _board;

  /// Called when the user closes the window while the app is in the background, see [sync].
  VoidCallback? _onDismissed;

  /// Whether a board is set, so that the window opens when the app goes to the background.
  bool get hasBoard => _owner != null;

  /// Sets the board of [owner], or clears it if [board] is null.
  ///
  /// The last owner to set a board takes the window. Clearing is a no-op unless [owner] holds it.
  ///
  /// [onDismissed] is called when the user closes the window while the app is in the background:
  /// the owner should then stop following the game, as it does when the app goes to the background
  /// without the window.
  Future<void> sync(Object owner, PictureInPictureBoard? board, {VoidCallback? onDismissed}) async {
    if (!await _isSupported) return;
    if (board == null) {
      if (_owner != owner) return;
      _owner = null;
      _board = null;
      _onDismissed = null;
      _socketPool.keepAliveInBackground = false;
      await _invoke('clear');
    } else {
      if (_owner == owner && _board == board) return;
      _owner = owner;
      _board = board;
      _onDismissed = onDismissed;
      await _invoke('setBoard', {'board': board.toJson()});
    }
  }

  void dispose() {
    if (_isIOS) _channel.setMethodCallHandler(null);
  }

  Future<bool> _querySupport() async {
    try {
      return await _channel.invokeMethod<bool>('isSupported') ?? false;
    } on PlatformException catch (e, st) {
      _log.severe('isSupported failed', e, st);
      return false;
    }
  }

  Future<void> _invoke(String method, [Object? arguments]) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on PlatformException catch (e, st) {
      _log.severe('$method failed', e, st);
    }
  }

  Future<void> _handleCall(MethodCall call) async {
    if (call.method != 'onActiveChanged') return;
    final args = (call.arguments as Map<Object?, Object?>).cast<String, Object?>();
    final active = args['active'] == true;
    final dismissed = args['dismissed'] == true;
    _log.info('Picture in Picture ${active ? 'started' : 'stopped'}, dismissed: $dismissed');
    _socketPool.keepAliveInBackground = active && hasBoard;
    if (dismissed) _onDismissed?.call();
  }
}
