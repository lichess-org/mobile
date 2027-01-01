import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/widgets/pgn.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

const _pgn = '1. e4 e5 2. Nf3 (2. Nc3 Nc6) 2... Nc6 3. Bb5 (3. Bc4 Bc5) 3... a6 4. Ba4';

final _e4Path = UciPath.fromUciMoves(['e2e4']);
final _e5Path = UciPath.fromUciMoves(['e2e4', 'e7e5']);
final _nf3Path = UciPath.fromUciMoves(['e2e4', 'e7e5', 'g1f3']);
final _nc6Path = UciPath.fromUciMoves(['e2e4', 'e7e5', 'g1f3', 'b8c6']);
final _a6Path = UciPath.fromUciMoves(['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1b5', 'a7a6']);
final _nc3Path = UciPath.fromUciMoves(['e2e4', 'e7e5', 'b1c3']);
final _bc4Path = UciPath.fromUciMoves(['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4']);

InlineMove _moveAt(WidgetTester tester, UciPath path) =>
    tester.widgetList<InlineMove>(find.byType(InlineMove)).singleWhere((move) => move.path == path);

LocalEval _evalAt(Position position) => LocalEval(
  position: position,
  depth: 10,
  nodes: 1000,
  pvs: IList<PvData>(),
  millis: 1000,
  searchTime: const Duration(seconds: 1),
  cp: 42,
  threatMode: false,
);

void main() {
  testWidgets('rebuilds only the affected mainline part and its sidelines', (tester) async {
    final tree = Root.fromPgnGame(PgnGame.parsePgn(_pgn));
    for (final path in [_e4Path, _e5Path, _nf3Path]) {
      tree.branchAt(path)!.comments = [const PgnComment(clock: Duration(minutes: 1))];
    }
    final root = ValueNotifier<ViewRoot>(tree.view);

    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ValueListenableBuilder<ViewRoot>(
            valueListenable: root,
            builder: (context, value, _) => DebouncedPgnTreeView(
              root: value,
              currentPath: UciPath.empty,
              pgnRootComments: null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final e4Before = _moveAt(tester, _e4Path);
    final nf3Before = _moveAt(tester, _nf3Path);
    final nc6Before = _moveAt(tester, _nc6Path);
    final a6Before = _moveAt(tester, _a6Path);
    final bc4Before = _moveAt(tester, _bc4Path);

    // Change an eval on a move in the second mainline part.
    final nc6 = tree.branchAt(_nc6Path)!;
    final nc6Eval = _evalAt(nc6.position);
    nc6.eval = nc6Eval;
    root.value = tree.view;
    await tester.pumpAndSettle();

    // The part containing Nc6 is rebuilt with the new eval.
    final nc6After = _moveAt(tester, _nc6Path);
    expect(identical(nc6After, nc6Before), isFalse);
    expect(nc6After.branch.eval, equals(nc6Eval));

    // Other parts and the sidelines of the changed part are reused.
    expect(identical(_moveAt(tester, _e4Path), e4Before), isTrue);
    expect(identical(_moveAt(tester, _nf3Path), nf3Before), isTrue);
    expect(identical(_moveAt(tester, _a6Path), a6Before), isTrue);
    expect(identical(_moveAt(tester, _bc4Path), bc4Before), isTrue);
  });

  testWidgets('rebuilds only the affected sidelines when a variation changes', (tester) async {
    final tree = Root.fromPgnGame(PgnGame.parsePgn(_pgn));
    for (final path in [_e4Path, _e5Path, _nf3Path]) {
      tree.branchAt(path)!.comments = [const PgnComment(clock: Duration(minutes: 1))];
    }
    final root = ValueNotifier<ViewRoot>(tree.view);

    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ValueListenableBuilder<ViewRoot>(
            valueListenable: root,
            builder: (context, value, _) => DebouncedPgnTreeView(
              root: value,
              currentPath: UciPath.empty,
              pgnRootComments: null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final e4Before = _moveAt(tester, _e4Path);
    final nc6Before = _moveAt(tester, _nc6Path);
    final a6Before = _moveAt(tester, _a6Path);
    final nc3Before = _moveAt(tester, _nc3Path);

    final nc3 = tree.branchAt(_nc3Path)!;
    nc3.comments = [const PgnComment(text: 'note')];
    root.value = tree.view;
    await tester.pumpAndSettle();

    expect(identical(_moveAt(tester, _nc3Path), nc3Before), isFalse);
    expect(_moveAt(tester, _nc3Path).branch.comments?.first.text, equals('note'));

    // Mainline parts are untouched, including the part owning the changed sideline.
    expect(identical(_moveAt(tester, _e4Path), e4Before), isTrue);
    expect(identical(_moveAt(tester, _nc6Path), nc6Before), isTrue);
    expect(identical(_moveAt(tester, _a6Path), a6Before), isTrue);
  });

  testWidgets('rebuilds inline sidelines in inline notation mode', (tester) async {
    const pgn =
        '1. e4 (1. d4) e5 2. Nf3 (2. Nc3 Nc6 3. Bc4 Bc5 4. Qe2 Nf6 5. d3 O-O) 2... Nc6 3. Bb5 a6 4. Ba4';
    final tree = Root.fromPgnGame(PgnGame.parsePgn(pgn));
    final root = ValueNotifier<ViewRoot>(tree.view);
    final d4Path = UciPath.fromUciMoves(['d2d4']);

    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ValueListenableBuilder<ViewRoot>(
            valueListenable: root,
            builder: (context, value, _) => DebouncedPgnTreeView(
              root: value,
              currentPath: UciPath.empty,
              pgnRootComments: null,
              displayMode: PgnTreeDisplayMode.inlineNotation,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final nc6Before = _moveAt(tester, _nc6Path);
    final d4Before = _moveAt(tester, d4Path);

    final d4 = tree.branchAt(d4Path)!;
    d4.comments = [const PgnComment(text: 'inline note')];
    root.value = tree.view;
    await tester.pumpAndSettle();

    final d4After = _moveAt(tester, d4Path);
    expect(identical(d4After, d4Before), isFalse);
    expect(d4After.branch.comments?.first.text, equals('inline note'));
    expect(identical(_moveAt(tester, _nc6Path), nc6Before), isTrue);
  });

  testWidgets('structural changes fall back to a full rebuild', (tester) async {
    final tree = Root.fromPgnMoves('e4 e5 Nf3');
    final root = ValueNotifier<ViewRoot>(tree.view);
    final e4Path = UciPath.fromUciMoves(['e2e4']);
    final d5Path = UciPath.fromUciMoves(['e2e4', 'd7d5']);

    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ValueListenableBuilder<ViewRoot>(
            valueListenable: root,
            builder: (context, value, _) => DebouncedPgnTreeView(
              root: value,
              currentPath: UciPath.empty,
              pgnRootComments: null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(
      tester.widgetList<InlineMove>(find.byType(InlineMove)).where((m) => m.path == d5Path),
      isEmpty,
    );

    tree.addMoveAt(e4Path, Move.parse('d7d5')!);
    root.value = tree.view;
    await tester.pumpAndSettle();

    final d5 = _moveAt(tester, d5Path);
    expect(d5.branch.sanMove.san, equals('d5'));
  });
}
