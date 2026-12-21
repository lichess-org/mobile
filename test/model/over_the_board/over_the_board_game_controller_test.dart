import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/time_increment.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';

import '../../test_container.dart';

void main() {
  /// Starts a game from [fen] (or the initial position) and plays [sans] in order.
  Future<OverTheBoardGameController> playGame(
    List<String> sans, {
    Variant variant = Variant.standard,
    String? fen,
  }) async {
    final container = await makeContainer();
    final controller = container.read(overTheBoardGameControllerProvider.notifier);
    controller.startNewGame(variant, const TimeIncrement.infinite(), initialFen: fen);
    for (final san in sans) {
      final move = controller.state.currentPosition.parseSan(san);
      expect(move, isNotNull, reason: 'illegal move $san');
      controller.makeMove(move!);
    }
    return controller;
  }

  group('Threefold repetition', () {
    test('the same position three times is a repetition', () async {
      final controller = await playGame(['Nf3', 'Nf6', 'Ng1', 'Ng8', 'Nf3', 'Nf6']);
      expect(controller.state.game.isThreefoldRepetition, isFalse);

      controller.makeMove(controller.state.currentPosition.parseSan('Ng1')!);
      expect(controller.state.game.isThreefoldRepetition, isFalse);
      controller.makeMove(controller.state.currentPosition.parseSan('Ng8')!);
      expect(controller.state.game.isThreefoldRepetition, isTrue);
    });

    test('positions with different castling rights are not the same', () async {
      // The initial board comes back three times, but the third time without castling rights.
      final controller = await playGame([
        'Nf3', 'Nf6', 'Ng1', 'Ng8', // initial position, 2nd time
        'Nf3', 'Nf6', 'Rg1', 'Rg8', 'Rh1', 'Rh8', 'Ng1', 'Ng8', // same board, no castling
      ]);
      expect(controller.state.game.isThreefoldRepetition, isFalse);

      // The position after Rh8 (knights on f3 and f6, no castling rights) comes back for the third
      // time.
      controller.makeMove(controller.state.currentPosition.parseSan('Nf3')!);
      expect(controller.state.game.isThreefoldRepetition, isFalse);
      controller.makeMove(controller.state.currentPosition.parseSan('Nf6')!);
      expect(controller.state.game.isThreefoldRepetition, isFalse);
      controller.makeMove(controller.state.currentPosition.parseSan('Ng1')!);
      expect(controller.state.game.isThreefoldRepetition, isFalse);
      controller.makeMove(controller.state.currentPosition.parseSan('Ng8')!);
      expect(controller.state.game.isThreefoldRepetition, isFalse);
      controller.makeMove(controller.state.currentPosition.parseSan('Nf3')!);
      expect(controller.state.game.isThreefoldRepetition, isFalse);
      controller.makeMove(controller.state.currentPosition.parseSan('Nf6')!);
      expect(controller.state.game.isThreefoldRepetition, isTrue);
    });

    test('positions with a different side to move are not the same', () async {
      // The rook loses a tempo with a triangle: the start board comes back with black to move.
      final controller = await playGame([
        'Ra2', 'Kd8', 'Ra3', 'Ke8', 'Ra1', // start board, black to move
        'Kd8', 'Ra2', 'Ke8', 'Ra1', // start board, black to move, 2nd time
      ], fen: '4k3/8/8/8/8/8/8/R3K3 w - - 0 1');
      expect(controller.state.game.isThreefoldRepetition, isFalse);

      for (final san in ['Kd8', 'Ra2', 'Ke8']) {
        controller.makeMove(controller.state.currentPosition.parseSan(san)!);
        expect(controller.state.game.isThreefoldRepetition, isFalse);
      }
      controller.makeMove(controller.state.currentPosition.parseSan('Ra1')!);
      expect(controller.state.game.isThreefoldRepetition, isTrue);
    });

    test('a legal en passant capture makes the position different', () async {
      // After a4, bxa3 en passant is possible: the same board later on, without it, is another
      // position.
      final controller = await playGame([
        'a4', 'Kd8', 'Kd1', 'Ke8', 'Ke1', // 1st time without en passant
        'Kd8', 'Kd1', 'Ke8', 'Ke1', // 2nd time
      ], fen: '4k3/8/8/8/1p6/8/P7/4K3 w - - 0 1');
      expect(controller.state.game.isThreefoldRepetition, isFalse);
    });

    test('an en passant square without a legal capture is ignored', () async {
      // No black pawn can take on a3: the position after a4 counts as the same as the later ones.
      final controller = await playGame([
        'a4', 'Kd8', 'Kd1', 'Ke8', 'Ke1', // 2nd time
        'Kd8', 'Kd1', 'Ke8',
      ], fen: '4k3/8/8/8/8/8/P7/4K3 w - - 0 1');
      expect(controller.state.game.isThreefoldRepetition, isFalse);

      controller.makeMove(controller.state.currentPosition.parseSan('Ke1')!);
      expect(controller.state.game.isThreefoldRepetition, isTrue);
    });
  });

  test('Antichess stalemate is a win for the stalemated side', () async {
    final controller = await playGame(
      ['a6'],
      variant: Variant.antichess,
      fen: '8/p7/8/P7/8/8/8/8 w - - 0 1',
    );
    expect(controller.state.game.status, GameStatus.variantEnd);
    expect(controller.state.game.winner, Side.black);
  });
}
