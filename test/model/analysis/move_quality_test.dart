import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/move_quality.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';

void main() {
  group('classifyMoveQuality', () {
    final e4 = Move.parse('e2e4')!;

    test('returns null without evals', () {
      expect(
        classifyMoveQuality(
          evalBefore: null,
          evalAfter: null,
          playedMove: e4,
          moverSide: Side.white,
        ),
        isNull,
      );
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: null, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        isNull,
      );
    });

    test('classifies blunder, mistake and inaccuracy by loss', () {
      // 0 -> -300cp is a loss of about 0.5 winning chances.
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: -300, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.blunder,
      );
      // 0 -> -100cp is a loss of about 0.18.
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: -100, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.mistake,
      );
      // 0 -> -50cp is a loss of about 0.09.
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: -50, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.inaccuracy,
      );
    });

    test('classifies good and excellent without principal variations', () {
      // 0 -> -20cp is a loss of about 0.036.
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: -20, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.good,
      );
      // 0 -> -5cp is a loss below 0.02.
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: -5, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.excellent,
      );
    });

    test('classifies a thrown-away win as missed win', () {
      // +400cp (winning) -> 0 (equal).
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 400, mate: null),
          evalAfter: const ExternalEval(cp: 0, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.missedWin,
      );
    });

    test('classifies a missed mate as missed win', () {
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: null, mate: 3),
          evalAfter: const ExternalEval(cp: 0, mate: null),
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.missedWin,
      );
    });

    test('prefers book over the good band', () {
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: 0, mate: null),
          playedMove: e4,
          moverSide: Side.white,
          isBookMove: true,
        ),
        MoveQuality.book,
      );
    });

    test('prefers server judgment and nags over evals', () {
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: 0, mate: null),
          playedMove: e4,
          moverSide: Side.white,
          serverJudgmentName: 'Blunder',
        ),
        MoveQuality.blunder,
      );
      expect(
        classifyMoveQuality(
          evalBefore: const ExternalEval(cp: 0, mate: null),
          evalAfter: const ExternalEval(cp: 0, mate: null),
          playedMove: e4,
          moverSide: Side.white,
          nags: const [6],
        ),
        MoveQuality.inaccuracy,
      );
    });

    test('classifies best and brilliant from principal variations', () {
      final before = Chess.initial;
      final after = before.play(e4);
      final best = CloudEval(
        position: before,
        depth: 20,
        nodes: 1000,
        pvs: const IListConst([
          PvData(moves: IListConst(['e2e4']), cp: 30),
          PvData(moves: IListConst(['d2d4']), cp: 20),
        ]),
      );
      final afterEval = CloudEval(
        position: after,
        depth: 20,
        nodes: 1000,
        pvs: const IListConst([PvData(moves: IListConst(['e7e5']), cp: 30)]),
      );

      expect(
        classifyMoveQuality(
          evalBefore: best,
          evalAfter: afterEval,
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.best,
      );

      // A large gap to the second best move makes the best move brilliant.
      final brilliantBefore = CloudEval(
        position: before,
        depth: 20,
        nodes: 1000,
        pvs: const IListConst([
          PvData(moves: IListConst(['e2e4']), cp: 200),
          PvData(moves: IListConst(['d2d4']), cp: -100),
        ]),
      );
      final brilliantAfter = CloudEval(
        position: after,
        depth: 20,
        nodes: 1000,
        pvs: const IListConst([PvData(moves: IListConst(['e7e5']), cp: 200)]),
      );

      expect(
        classifyMoveQuality(
          evalBefore: brilliantBefore,
          evalAfter: brilliantAfter,
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.brilliant,
      );
    });

    test('classifies strong for a near-best non-best move', () {
      final before = Chess.initial;
      final after = before.play(e4);
      final evalBefore = CloudEval(
        position: before,
        depth: 20,
        nodes: 1000,
        pvs: const IListConst([
          PvData(moves: IListConst(['d2d4']), cp: 30),
          PvData(moves: IListConst(['e2e4']), cp: 28),
        ]),
      );
      final evalAfter = CloudEval(
        position: after,
        depth: 20,
        nodes: 1000,
        pvs: const IListConst([PvData(moves: IListConst(['e7e5']), cp: 28)]),
      );

      expect(
        classifyMoveQuality(
          evalBefore: evalBefore,
          evalAfter: evalAfter,
          playedMove: e4,
          moverSide: Side.white,
        ),
        MoveQuality.strong,
      );
    });
  });

  group('MoveQuality.fromServerJudgmentName', () {
    test('maps known names', () {
      expect(MoveQuality.fromServerJudgmentName('Blunder'), MoveQuality.blunder);
      expect(MoveQuality.fromServerJudgmentName('Mistake'), MoveQuality.mistake);
      expect(MoveQuality.fromServerJudgmentName('Inaccuracy'), MoveQuality.inaccuracy);
      expect(MoveQuality.fromServerJudgmentName('Missed win'), MoveQuality.missedWin);
      expect(MoveQuality.fromServerJudgmentName('Brilliant'), MoveQuality.brilliant);
      expect(MoveQuality.fromServerJudgmentName('Unknown'), isNull);
      expect(MoveQuality.fromServerJudgmentName(null), isNull);
    });
  });
}
