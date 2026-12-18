import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

/// A provider for [MoveFeedbackService].
final moveFeedbackServiceProvider = Provider<MoveFeedbackService>((ref) {
  return MoveFeedbackService(ref.watch(soundServiceProvider), ref);
}, name: 'MoveFeedbackServiceProvider');

/// Plays move sounds and gives haptic feedback for played and selected moves.
class MoveFeedbackService(final SoundService _sound, final Ref _ref) {
  void playedMove(SanMove move, {Variant variant = .standard}) {
    _moveSound(move, variant);
    if (!_ref.read(boardPreferencesProvider).hapticFeedback) return;
    if (move.isCheck || move.isCheckmate) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  /// Replaying or watching moves gives sound only. The initial position has no move.
  void replayedMove(SanMove? move, {Variant variant = .standard}) {
    if (move != null) _moveSound(move, variant);
  }

  /// Selecting a move gives a light impact when haptic feedback is enabled.
  void selectedMove(SanMove? move, {required Variant variant}) {
    if (move == null) return;
    _moveSound(move, variant);
    if (!_ref.read(boardPreferencesProvider).hapticFeedback) return;
    HapticFeedback.lightImpact();
  }

  void _moveSound(SanMove move, Variant variant) {
    if (move.isCapture) {
      _sound.playCaptureSound(variant);
    } else {
      _sound.play(.move);
    }
  }
}
