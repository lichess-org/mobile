import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_name_tree.dart';

const _familyOpening = FullOpening(
  eco: 'A00',
  name: "Queen's Gambit",
  fen: 'fen-family',
  pgnMoves: '1. d4 d5 2. c4',
  uciMoves: 'd2d4 d7d5 c2c4',
);

const _declinedOpening = FullOpening(
  eco: 'D30',
  name: "Queen's Gambit: Declined",
  fen: 'fen-declined',
  pgnMoves: '1. d4 d5 2. c4 e6',
  uciMoves: 'd2d4 d7d5 c2c4 e7e6',
);

void main() {
  group('OpeningNameTree.fromOpenings', () {
    test('creates an empty tree when there are no openings', () {
      final tree = OpeningNameTree.fromOpenings(const IListConst([]));

      expect(tree.children, isEmpty);
    });

    test('creates family and variation sections with their matching openings', () {
      final tree = OpeningNameTree.fromOpenings(
        const IListConst([_familyOpening, _declinedOpening]),
      );

      expect(tree.children, hasLength(1));
      final family = tree.children.single;
      expect(family.name, "Queen's Gambit");
      expect(family.opening, _familyOpening);
      expect(family.children, hasLength(1));
      expect(family.children.single.name, 'Declined');
      expect(family.children.single.opening, _declinedOpening);
    });

    test('shares parents between openings and sorts sibling sections', () {
      const alpha = FullOpening(
        eco: 'A00',
        name: 'Family: Alpha',
        fen: 'fen-alpha',
        pgnMoves: '1. a3',
        uciMoves: 'a2a3',
      );
      const zulu = FullOpening(
        eco: 'A00',
        name: 'Family: Zulu',
        fen: 'fen-zulu',
        pgnMoves: '1. h3',
        uciMoves: 'h2h3',
      );

      final tree = OpeningNameTree.fromOpenings(const IListConst([zulu, alpha]));

      expect(tree.children, hasLength(1));
      expect(tree.children.single.name, 'Family');
      expect(tree.children.single.children.map((node) => node.name), ['Alpha', 'Zulu']);
    });

    test('keeps a node both selectable and expandable', () {
      final tree = OpeningNameTree.fromOpenings(
        const IListConst([_familyOpening, _declinedOpening]),
      );

      final family = tree.children.single;
      expect(family.opening, isNotNull);
      expect(family.children, isNotEmpty);
    });

    test('splits comma-separated subvariations into separate sections', () {
      const opening = FullOpening(
        eco: 'C00',
        name: 'French Defense: Advance Variation, Main Line',
        fen: 'fen-french',
        pgnMoves: '1. e4 e6 2. d4 d5 3. e5',
        uciMoves: 'e2e4 e7e6 d2d4 d7d5 e4e5',
      );

      final tree = OpeningNameTree.fromOpenings(const IListConst([opening]));

      final family = tree.children.single;
      expect(family.name, 'French Defense');
      expect(family.children.single.name, 'Advance Variation');
      expect(family.children.single.children.single.name, 'Main Line');
      expect(family.children.single.children.single.opening, opening);
    });

    test('keeps the shortest record per canonical key and uses the later equal-length row', () {
      const longer = FullOpening(
        eco: 'D30',
        name: "Queen's Gambit",
        fen: 'fen-long',
        pgnMoves: '1. d4 d5 2. c4 e6',
        uciMoves: 'd2d4 d7d5 c2c4 e7e6',
      );
      const shortest = FullOpening(
        eco: 'D31',
        name: "Queen's Gambit",
        fen: 'fen-short',
        pgnMoves: '1. d4 d5 2. c4',
        uciMoves: 'd2d4 d7d5 c2c4',
      );
      const equalLengthLater = FullOpening(
        eco: 'D32',
        name: "Queen's Gambit",
        fen: 'fen-equal-later',
        pgnMoves: '1. d4 d5 2. c4',
        uciMoves: 'c2c4 d7d5 d2d4',
      );

      final tree = OpeningNameTree.fromOpenings(
        const IListConst([longer, shortest, equalLengthLater]),
      );

      expect(tree.children.single.opening, equalLengthLater);
    });

    test('accepts empty and unusual names without throwing', () {
      const emptyName = FullOpening(
        eco: 'A00',
        name: '',
        fen: 'fen-empty',
        pgnMoves: '1. a3',
        uciMoves: 'a2a3',
      );
      const unusual = FullOpening(
        eco: 'A00',
        name: 'Family:: Variation,, Subvariation,',
        fen: 'fen-unusual',
        pgnMoves: '1. h3',
        uciMoves: 'h2h3',
      );

      final tree = OpeningNameTree.fromOpenings(const IListConst([emptyName, unusual]));

      expect(tree.children, hasLength(2));
      expect(tree.children.any((node) => node.name.isEmpty && node.opening == emptyName), isTrue);
    });
  });
}
