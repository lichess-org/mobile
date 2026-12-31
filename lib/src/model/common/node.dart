import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:logging/logging.dart';

part 'node.freezed.dart';

final _logger = Logger('Node');

/// A node in a game tree.
///
/// The tree is implemented with a linked list of nodes, using mutable [List] of
/// children.
///
/// It should not be directly used in a riverpod state, because it is mutable.
/// It can be converted into an immutable [ViewNode], using the [view] getter.
abstract class Node({required final Position position, ClientEval? eval, Opening? opening}) {
  final List<Branch> children = [];

  ClientEval? _eval = eval;
  Opening? _opening = opening;

  /// Parent link used to invalidate cached views up the tree.
  Node? _parent;

  /// Cached immutable view of this node; cleared by [_invalidateViewCache].
  ViewNode? _cachedView;

  /// The local evaluation of the position.
  ///
  /// Updating this invalidates the cached view of this node and its ancestors.
  ClientEval? get eval => _eval;
  set eval(ClientEval? value) {
    if (_eval == value) return;
    _eval = value;
    _invalidateViewCache();
  }

  /// The opening associated with this node.
  ///
  /// Updating this invalidates the cached view of this node and its ancestors.
  Opening? get opening => _opening;
  set opening(Opening? value) {
    if (_opening == value) return;
    _opening = value;
    _invalidateViewCache();
  }

  /// Immutable view of this node.
  ///
  /// The view is cached and rebuilt only when this node or one of its
  /// descendants is invalidated.
  ViewNode get view;

  /// Invalidates the cached immutable view of this node and its ancestors.
  void _invalidateViewCache() {
    // A cached ancestor implies the whole path below it was cached too, so
    // stopping at the first clean node still clears every stale ancestor.
    Node? node = this;
    while (node != null && node._cachedView != null) {
      node._cachedView = null;
      node = node._parent;
    }
  }

  void _setParent(Node? parent) {
    if (identical(_parent, parent)) return;
    final oldParent = _parent;
    _parent = parent;
    oldParent?._invalidateViewCache();
  }

  /// Adds a child to this node, ensuring its [id] is unique among siblings.
  void addChild(Branch node) {
    if (children.any((c) => c.id == node.id)) {
      final baseId = node.id.basePair;
      final count = children.where((c) => c.id.basePair == baseId).length;
      node.id = UciCharPair.disambiguated(baseId, count);
    }
    node._setParent(this);
    children.add(node);
    _invalidateViewCache();
  }

  /// Prepends a child to this node, ensuring its [id] is unique among siblings.
  void prependChild(Branch node) {
    final baseId = node.id.basePair;
    final matching = children.where((c) => c.id.basePair == baseId).toList();
    if (matching.isNotEmpty) {
      node.id = baseId;
      for (int i = 0; i < matching.length; i++) {
        matching[i].id = UciCharPair.disambiguated(baseId, i + 1);
      }
    }
    node._setParent(this);
    children.insert(0, node);
    _invalidateViewCache();
  }

  /// Finds the child node with that id.
  Branch? childById(UciCharPair id) {
    return children.firstWhereOrNull((node) => node.id == id);
  }

  /// An iterable of all nodes on the mainline.
  Iterable<Branch> get mainline sync* {
    Node current = this;
    while (current.children.isNotEmpty) {
      final child = current.children.first;
      yield child;
      current = child;
    }
  }

  bool isOnMainline(UciPath path) {
    if (path.isEmpty) return true;
    final pathId = path.head;
    final child = children.firstOrNull;
    if (child != null && child.id == pathId) {
      return child.isOnMainline(path.tail);
    } else {
      return false;
    }
  }

  /// Selects all nodes on that path.
  Iterable<Node> nodesOn(UciPath path) sync* {
    UciPath currentPath = path;

    Branch? pickChild(Node node) {
      final id = currentPath.head;
      if (id == null) {
        return null;
      }
      return node.childById(id);
    }

    Node current = this;
    Node? child;

    yield current;

    while ((child = pickChild(current)) != null) {
      yield child!;
      current = child;
      currentPath = currentPath.tail;
    }
  }

  /// Selects all branches on that path.
  Iterable<Branch> branchesOn(UciPath path) sync* {
    UciPath currentPath = path;

    Branch? pickChild(Node node) {
      final id = currentPath.head;
      if (id == null) {
        return null;
      }
      return node.childById(id);
    }

    Node current = this;
    Branch? child;

    while ((child = pickChild(current)) != null) {
      yield child!;
      current = child;
      currentPath = currentPath.tail;
    }
  }

  /// Gets the path of the mainline.
  UciPath get mainlinePath => UciPath.fromNodeList(mainline);

  /// Updates the node at the given path.
  ///
  /// Returns the updated node, or null if the node was not found.
  Node? updateAt(UciPath path, void Function(Node node) update) {
    final node = nodeAtOrNull(path);
    if (node != null) {
      update(node);
      return node;
    }
    return null;
  }

  /// Recursively applies [update] to all nodes of the tree.
  void updateAll(void Function(Node node) update) {
    update(this);
    for (final child in children) {
      child.updateAll(update);
    }
  }

  void merge(Node other) {
    if (other.eval != null) {
      eval = other.eval;
    }
    if (other.opening != null) {
      opening = other.opening;
    }
    for (final otherChild in other.children) {
      final child = childById(otherChild.id);
      if (child != null) {
        child.merge(otherChild);
      } else {
        addChild(otherChild);
      }
    }
  }

  /// Adds a new node at the given path and returns the new path.
  ///
  /// Returns a tuple of the new path and whether the node was added.
  /// Returns null if the node at path does not exist.
  ///
  /// If the node already exists, it is not added again.
  ///
  /// If [prepend] is true, the new node is added at the beginning of the children.
  /// If [replace] is true, the children of the existing node are replaced.
  (UciPath?, bool) addNodeAt(
    UciPath path,
    Branch newNode, {
    bool prepend = false,
    bool replace = false,
  }) {
    final node = nodeAtOrNull(path);
    if (node != null) {
      final existingChild = !prepend && !replace
          ? node.children.firstWhereOrNull((c) => c.id.basePair == newNode.id.basePair)
          : null;
      if (existingChild != null) {
        return (path + existingChild.id, false);
      }
      if (replace) {
        for (final child in node.children) {
          child._parent = null;
        }
        node.children.clear();
        node._invalidateViewCache();
      }
      if (prepend) {
        node.prependChild(newNode);
      } else {
        node.addChild(newNode);
      }
      return (path + newNode.id, true);
    } else {
      return (null, false);
    }
  }

  /// Adds a list of nodes at the given path and returns the new path.
  UciPath? addNodesAt(UciPath path, Iterable<Branch> newNodes, {bool prepend = false}) {
    final node = newNodes.elementAtOrNull(0);
    if (node == null) return path;
    final (newPath, _) = addNodeAt(path, node, prepend: prepend);
    return newPath != null ? addNodesAt(newPath, newNodes.skip(1), prepend: prepend) : null;
  }

  /// Adds a new node with that [Move] at the given path.
  ///
  /// Returns a tuple of the new path and whether the node was added.
  /// Returns null if the node at path does not exist.
  ///
  /// If the node already exists, it is not added again.
  ///
  /// If [prepend] is true, the new node is added at the beginning of the children.
  /// If [replace] is true, the children of the existing node are replaced.
  /// If [isUserAdded] is true and the new node will be on the mainline, it is
  /// marked as user-added, which causes it to be displayed in italic in the move list.
  (UciPath?, bool) addMoveAt(
    UciPath path,
    Move move, {
    bool prepend = false,
    bool replace = false,
    Duration? clock,
    bool isUserAdded = false,
  }) {
    final parentNode = nodeAt(path);
    final normalizedMove = parentNode.position.normalizeMove(move);

    final (newPos, newSan) = parentNode.position.makeSan(normalizedMove);
    final willBeMainline =
        (prepend || replace || parentNode.children.isEmpty) && isOnMainline(path);
    final newNode = Branch(
      sanMove: SanMove(newSan, normalizedMove),
      position: newPos,
      comments: (clock != null) ? [PgnComment(clock: clock)] : null,
      isUserAdded: isUserAdded && willBeMainline,
    );
    return addNodeAt(path, newNode, prepend: prepend, replace: replace);
  }

  /// Adds a list of moves at the given path and returns the new path or null if the node at the path does not exist.
  UciPath? addMovesAt(UciPath path, Iterable<Move> moves, {bool prepend = false}) {
    final move = moves.elementAtOrNull(0);
    if (move == null) return path;
    final (newPath, _) = addMoveAt(path, move, prepend: prepend);
    return newPath != null ? addMovesAt(newPath, moves.skip(1), prepend: prepend) : null;
  }

  /// Deletes the node at the given path.
  void deleteAt(UciPath path) {
    final parent = parentAt(path);
    final removed = parent.children.where((child) => child.id == path.last).toList();
    if (removed.isNotEmpty) {
      parent.children.removeWhere((child) => child.id == path.last);
      for (final child in removed) {
        child._setParent(null);
      }
      parent._invalidateViewCache();
    }
  }

  /// Promotes the node at the given path.
  void promoteAt(UciPath path, {required bool toMainline}) {
    final nodes = nodesOn(path).toList();
    for (int i = nodes.length - 2; i >= 0; i--) {
      final node = nodes[i + 1];
      final parent = nodes[i];
      if (node is Branch && parent.children[0].id != node.id) {
        parent.children.remove(node);
        parent.children.insert(0, node);
        parent._invalidateViewCache();
        if (!toMainline) break;
      }
    }
  }

  /// Gets the node at the given path.
  Node nodeAt(UciPath path) {
    if (path.isEmpty) return this;
    final child = childById(path.head!);
    if (child != null) {
      return child.nodeAt(path.tail);
    } else {
      return this;
    }
  }

  /// Gets the node at the given path, or null if it does not exist.
  Node? nodeAtOrNull(UciPath path) {
    if (path.isEmpty) return this;
    final child = childById(path.head!);
    if (child != null) {
      return child.nodeAtOrNull(path.tail);
    } else {
      return null;
    }
  }

  /// Gets the branch at the given path, or null if it does not exist.
  Branch? branchAt(UciPath path) {
    final node = nodeAtOrNull(path);
    if (node != null && node is Branch) {
      return node;
    } else {
      return null;
    }
  }

  /// Gets the parent node at the given path
  Node parentAt(UciPath path) {
    return nodeAt(path.penultimate);
  }

  /// Export the tree to a PGN string.
  ///
  /// Optionally, headers and initial game comments can be provided.
  String makePgn([IMap<String, String>? headers, IList<PgnComment>? rootComments]) {
    final pgnNode = PgnNode<PgnNodeData>();
    final List<({Node from, PgnNode<PgnNodeData> to})> stack = [(from: this, to: pgnNode)];

    while (stack.isNotEmpty) {
      final frame = stack.removeLast();
      for (int childIdx = 0; childIdx < frame.from.children.length; childIdx++) {
        final childFrom = frame.from.children[childIdx];
        final childTo = PgnChildNode(
          PgnNodeData(
            san: childFrom.sanMove.san,
            startingComments: childFrom.startingComments?.map((c) => c.makeComment()).toList(),
            comments: (childFrom.lichessAnalysisComments ?? childFrom.comments)?.map((c) {
              final eval = childFrom.eval;
              final pgnEval = eval?.cp != null
                  ? PgnEvaluation.pawns(pawns: cpToPawns(eval!.cp!), depth: eval.depth)
                  : eval?.mate != null
                  ? PgnEvaluation.mate(mate: eval!.mate, depth: eval.depth)
                  : c.eval;
              return PgnComment(
                text: c.text,
                shapes: c.shapes,
                clock: c.clock,
                emt: c.emt,
                eval: pgnEval,
              ).makeComment();
            }).toList(),
            nags: childFrom.nags,
          ),
        );
        frame.to.children.add(childTo);
        stack.add((from: childFrom, to: childTo));
      }
    }

    final pgnGame = PgnGame(
      headers: headers?.unlock ?? {},
      moves: pgnNode,
      comments: rootComments?.map((c) => c.makeComment()).toList() ?? [],
    );

    return pgnGame.makePgn();
  }

  /// Exports the line going through [path] as a PGN string.
  ///
  /// Mirrors the website's "Copy main line PGN" and "Copy variation PGN": the moves up to [path]
  /// are exported as a single line, dropping the sidelines branching off them, then the line
  /// follows the first child of each node to the end. Sidelines after [path] are kept only when
  /// [includeVariations] is true.
  ///
  /// Comments and annotations are dropped. A `Variant` or `FEN` tag is added when the line does not
  /// start from the standard initial position. Returns an empty string when the line has no move.
  String makeLinePgn(UciPath path, {required Variant variant, required bool includeVariations}) {
    final pgnRoot = PgnNode<PgnNodeData>();

    PgnNode<PgnNodeData> pgnNode = pgnRoot;
    Node node = this;
    for (final branch in branchesOn(path)) {
      final pgnChild = PgnChildNode(PgnNodeData(san: branch.sanMove.san));
      pgnNode.children.add(pgnChild);
      pgnNode = pgnChild;
      node = branch;
    }

    final List<({Node from, PgnNode<PgnNodeData> to})> stack = [(from: node, to: pgnNode)];
    while (stack.isNotEmpty) {
      final frame = stack.removeLast();
      final children = includeVariations ? frame.from.children : frame.from.children.take(1);
      for (final childFrom in children) {
        final childTo = PgnChildNode(PgnNodeData(san: childFrom.sanMove.san));
        frame.to.children.add(childTo);
        stack.add((from: childFrom, to: childTo));
      }
    }

    // A line without any move has nothing to export: don't return bare headers.
    if (pgnRoot.children.isEmpty) return '';

    // Compare against the variant's own initial position: the initial FEN of crazyhouse and
    // three-check carries extra fields and never equals the standard one.
    final fen = position.fen;
    return PgnGame(
      headers: {
        if (variant != Variant.standard) 'Variant': variant.pgnName,
        if (fen != Position.initialPosition(variant.rule).fen) 'FEN': fen,
      },
      moves: pgnRoot,
      comments: [],
    ).makePgn();
  }
}

/// A branch node of a game tree
///
/// It has an associated [SanMove] and an id to identify it using an [UciPath].
class Branch({
  required super.position,
  super.eval,
  super.opening,

  /// The associated move.
  required final SanMove sanMove,

  UciCharPair? id,

  /// Whether this branch is from a variation generated by lichess computer analysis.
  final bool isComputerVariation = false,

  bool isCollapsed = false,

  /// Whether this branch was added by the user during analysis (not from the original PGN).
  final bool isUserAdded = false,

  List<PgnComment>? lichessAnalysisComments,
  // below are fields from dartchess [PgnNodeData]
  List<PgnComment>? startingComments,
  List<PgnComment>? comments,
  List<int>? nags,
}) extends Node {
  UciCharPair? _id = id;
  bool _isCollapsed = isCollapsed;
  List<PgnComment>? _lichessAnalysisComments = lichessAnalysisComments;
  List<PgnComment>? _startingComments = startingComments;
  List<PgnComment>? _comments = comments;
  List<int>? _nags = nags;

  /// The id of the branch, using a concise notation of associated move.
  UciCharPair get id => _id ?? UciCharPair.fromMove(sanMove.move);

  set id(UciCharPair value) {
    if (_id == value) return;
    final changed = id != value;
    _id = value;
    if (changed) _invalidateViewCache();
  }

  /// Whether the branch should be hidden in the tree view.
  bool get isCollapsed => _isCollapsed;
  set isCollapsed(bool value) {
    if (_isCollapsed == value) return;
    _isCollapsed = value;
    _invalidateViewCache();
  }

  /// Lichess analysis comments.
  ///
  /// These are standard PGN comments, but get a special treatment.
  List<PgnComment>? get lichessAnalysisComments => _lichessAnalysisComments;
  set lichessAnalysisComments(List<PgnComment>? value) {
    if (identical(_lichessAnalysisComments, value)) return;
    _lichessAnalysisComments = value;
    _invalidateViewCache();
  }

  /// PGN comments before the move.
  List<PgnComment>? get startingComments => _startingComments;
  set startingComments(List<PgnComment>? value) {
    if (identical(_startingComments, value)) return;
    _startingComments = value;
    _invalidateViewCache();
  }

  /// PGN comments after the move.
  List<PgnComment>? get comments => _comments;
  set comments(List<PgnComment>? value) {
    if (identical(_comments, value)) return;
    _comments = value;
    _invalidateViewCache();
  }

  /// Numeric Annotation Glyphs for the move.
  List<int>? get nags => _nags;
  set nags(List<int>? value) {
    if (identical(_nags, value)) return;
    _nags = value;
    _invalidateViewCache();
  }

  @override
  ViewBranch get view {
    final cached = _cachedView;
    if (cached is ViewBranch) return cached;
    final computed = ViewBranch(
      id: id,
      position: position,
      sanMove: sanMove,
      eval: eval,
      opening: opening,
      children: IList(children.map((child) => child.view)),
      isComputerVariation: isComputerVariation,
      isCollapsed: isCollapsed,
      isUserAdded: isUserAdded,
      lichessAnalysisComments: lichessAnalysisComments?.lock,
      startingComments: startingComments?.lock,
      comments: comments?.lock,
      nags: nags?.lock,
    );
    _cachedView = computed;
    return computed;
  }

  /// Gets the branch at the given path
  @override
  Branch branchAt(UciPath path) => nodeAt(path) as Branch;

  @override
  void merge(Node other) {
    if (other is Branch) {
      if (other.lichessAnalysisComments != null) {
        final merged = [...?lichessAnalysisComments];
        for (final c in other.lichessAnalysisComments!) {
          if (!merged.any((e) => e.text == c.text)) merged.add(c);
        }
        lichessAnalysisComments = merged;
      }
      if (other.startingComments != null) {
        final merged = [...?startingComments];
        for (final c in other.startingComments!) {
          if (!merged.any((e) => e.text == c.text)) merged.add(c);
        }
        startingComments = merged;
      }
      if (other.comments != null) {
        final merged = [...?comments];
        for (final c in other.comments!) {
          if (!merged.any((e) => e.text == c.text)) merged.add(c);
        }
        comments = merged;
      }
      if (other.nags != null) {
        nags = other.nags;
      }
    }
    super.merge(other);
  }

  /// Gets the first available clock from the comments.
  Duration? get clock {
    final clockComment = (lichessAnalysisComments ?? comments)?.firstWhereOrNull(
      (c) => c.clock != null,
    );
    return clockComment?.clock;
  }

  /// Gets the first available external eval from the comments.
  ExternalEval? get externalEval {
    final comment = (lichessAnalysisComments ?? comments)?.firstWhereOrNull((c) => c.eval != null);
    return comment?.eval != null ? ExternalEval.fromPgnEval(comment!.eval!) : null;
  }

  @override
  String toString() {
    return 'Branch(id: $id, fen: ${position.fen}, sanMove: $sanMove, eval: $eval, children: $children)';
  }
}

/// The root node of a game tree.
///
/// Represents the initial position, where no move has been played yet.
class Root({required super.position, super.eval}) extends Node {
  @override
  ViewRoot get view {
    final cached = _cachedView;
    if (cached is ViewRoot) return cached;
    final computed = ViewRoot(
      position: position,
      eval: eval,
      children: IList(children.map((child) => child.view)),
    );
    _cachedView = computed;
    return computed;
  }

  /// Creates a flat game tree from a PGN string.
  ///
  /// Assumes that the PGN string is valid and that the moves are legal.
  factory fromPgnMoves(String pgn) {
    Position position = Chess.initial;
    final root = Root(position: position);
    Node current = root;
    final moves = pgn.split(' ');
    for (final san in moves) {
      final move = position.parseSan(san);
      position = position.playUnchecked(move!);
      final nextNode = Branch(sanMove: SanMove(san, move), position: position);
      current.addChild(nextNode);
      current = nextNode;
    }
    return root;
  }

  /// Creates a game tree from a PGN game.
  ///
  /// Any non legal move will be ignored.
  /// An optional callback can be provided to be called on each visited node.
  factory fromPgnGame(
    PgnGame game, {
    bool isLichessAnalysis = false,
    bool hideVariations = false,
    void Function(Root root, Branch branch, bool isMainline)? onVisitNode,
  }) {
    final root = Root(position: PgnGame.startingPosition(game.headers));

    final List<({PgnNode<PgnNodeData> from, Node to, int nesting})> stack = [
      (from: game.moves, to: root, nesting: 1),
    ];

    while (stack.isNotEmpty) {
      final frame = stack.removeLast();
      for (int childIdx = 0; childIdx < frame.from.children.length; childIdx++) {
        final childFrom = frame.from.children[childIdx];
        final move = frame.to.position.parseSan(childFrom.data.san);
        if (move != null) {
          final newPos = frame.to.position.playUnchecked(move);
          final isMainline = stack.isEmpty;
          final comments = childFrom.data.comments?.map(PgnComment.fromPgn).map((c) {
            if (c.eval == null && isLichessAnalysis && isMainline && newPos.isCheckmate) {
              return PgnComment(
                text: c.text,
                clock: c.clock,
                emt: c.emt,
                // lichess analysis does not provide eval for checkmate, and we want it to be displayed
                // in the eval bar
                eval: PgnEvaluation.mate(mate: newPos.turn == Side.white ? -1 : 1, depth: 1),
              );
            }
            return c;
          });

          final branch = Branch(
            sanMove: SanMove(childFrom.data.san, move),
            position: newPos,
            isCollapsed: frame.nesting > 2 || hideVariations && childIdx > 0,
            isComputerVariation: isLichessAnalysis && childIdx > 0,
            lichessAnalysisComments: isLichessAnalysis ? comments?.toList() : null,
            startingComments: isLichessAnalysis
                ? null
                : childFrom.data.startingComments?.map(PgnComment.fromPgn).toList(),
            comments: isLichessAnalysis ? null : comments?.toList(),
            nags: childFrom.data.nags,
          );

          frame.to.addChild(branch);
          stack.add((
            from: childFrom,
            to: branch,
            nesting:
                frame.from.children.length == 1 ||
                    // mainline continuation
                    (childIdx == 0 && frame.nesting == 1)
                ? frame.nesting
                : frame.nesting + 1,
          ));

          onVisitNode?.call(root, branch, isMainline);
        } else {
          _logger.warning('Invalid move: ${childFrom.data.san}, on position: ${frame.to.position}');
        }
      }
    }
    return root;
  }
}

/// An immutable view of a [Node].
abstract class const ViewNode() {
  UciCharPair? get id;
  SanMove? get sanMove;
  Position get position;
  IList<ViewBranch> get children;
  ClientEval? get eval;
  Opening? get opening;
  IList<PgnComment>? get startingComments;
  IList<PgnComment>? get comments;
  IList<PgnComment>? get lichessAnalysisComments;
  IList<int>? get nags;

  Iterable<ViewBranch> get mainline sync* {
    ViewNode current = this;
    while (current.children.isNotEmpty) {
      final child = current.children.first;
      yield child;
      current = child;
    }
  }

  /// Finds the child node with that id.
  ViewBranch? childById(UciCharPair id) {
    return children.firstWhereOrNull((node) => node.id == id);
  }

  /// Selects all branches on that path.
  Iterable<ViewBranch> branchesOn(UciPath path) sync* {
    UciPath currentPath = path;

    ViewBranch? pickChild(ViewNode node) {
      final id = currentPath.head;
      if (id == null) {
        return null;
      }
      return node.childById(id);
    }

    ViewNode current = this;
    ViewBranch? child;

    while ((child = pickChild(current)) != null) {
      yield child!;
      current = child;
      currentPath = currentPath.tail;
    }
  }
}

/// An immutable view of a [Root] node.
@freezed
sealed class const ViewRoot._() extends ViewNode with _$ViewRoot {
  const factory({
    required Position position,
    required IList<ViewBranch> children,
    ClientEval? eval,
  }) = _ViewRoot;

  @override
  UciCharPair? get id => null;

  @override
  SanMove? get sanMove => null;

  @override
  Opening? get opening => null;

  @override
  IList<PgnComment>? get startingComments => null;

  @override
  IList<PgnComment>? get comments => null;

  @override
  IList<PgnComment>? get lichessAnalysisComments => null;

  @override
  IList<int>? get nags => null;
}

/// An immutable view of a [Branch] node.
@freezed
sealed class const ViewBranch._() extends ViewNode with _$ViewBranch {
  const factory({
    required SanMove sanMove,
    required Position position,
    Opening? opening,
    required IList<ViewBranch> children,
    required UciCharPair id,
    @Default(false) bool isCollapsed,
    required bool isComputerVariation,
    @Default(false) bool isUserAdded,
    ClientEval? eval,
    IList<PgnComment>? lichessAnalysisComments,
    IList<PgnComment>? startingComments,
    IList<PgnComment>? comments,
    IList<int>? nags,
  }) = _ViewBranch;

  /// Converts back to a mutable [Branch].
  Branch get branch => Branch(
    id: id,
    sanMove: sanMove,
    position: position,
    opening: opening,
    isCollapsed: isCollapsed,
    isComputerVariation: isComputerVariation,
    eval: eval,
    lichessAnalysisComments: lichessAnalysisComments?.unlock,
    startingComments: startingComments?.unlock,
    comments: comments?.unlock,
    nags: nags?.unlock,
  );

  /// The text comments of this branch.
  Iterable<String> get textComments {
    return [
      ...lichessAnalysisComments ?? IList(const []),
      ...comments ?? IList(const []),
    ].where((t) => t.text?.isNotEmpty == true).map((c) => c.text!);
  }

  /// Has at least one non empty starting comment text.
  bool get hasStartingTextComment =>
      startingComments?.any((c) => c.text?.isNotEmpty == true) == true;

  /// Has at least one non empty comment text.
  bool get hasTextComment => textComments.isNotEmpty;

  Duration? get clock {
    final clockComment = (lichessAnalysisComments ?? comments)?.firstWhereOrNull(
      (c) => c.clock != null,
    );
    return clockComment?.clock;
  }

  Duration? get elapsedMoveTime {
    final clockComment = (lichessAnalysisComments ?? comments)?.firstWhereOrNull(
      (c) => c.emt != null,
    );
    return clockComment?.emt;
  }

  /// The evaluation from the PGN comments.
  ///
  /// For now we only trust the eval coming from lichess analysis.
  ExternalEval? get serverEval {
    final pgnEval = lichessAnalysisComments?.firstWhereOrNull((c) => c.eval != null)?.eval;
    return pgnEval != null ? ExternalEval.fromPgnEval(pgnEval) : null;
  }
}

/// Callbacks for interaction with `DebouncedPgnTreeView`.
abstract class PgnTreeNotifier() {
  void expandVariations(UciPath path);
  void collapseVariations(UciPath path);
  void promoteVariation(UciPath path, bool toMainLine);
  void deleteFromHere(UciPath path);
  void userJump(UciPath path);

  /// Exports the line going through [path] as a PGN string, see [Node.makeLinePgn].
  String makeLinePgn(UciPath path, {required bool includeVariations});
}
