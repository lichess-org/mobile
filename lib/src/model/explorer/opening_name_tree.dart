import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_name_key.dart';

/// An immutable hierarchy of opening-name sections.
class const OpeningNameTree({required final IList<OpeningNameTreeNode> children}) {
  /// Builds a tree from opening records using Lila's name-section and shortest-key rules.
  factory fromOpenings(IList<FullOpening> openings) {
    final shortestLines = <String, FullOpening>{};
    for (final opening in openings) {
      final key = openingNameKey(opening.name);
      final previous = shortestLines[key];
      if (previous == null || previous.uciMoves.length >= opening.uciMoves.length) {
        shortestLines[key] = opening;
      }
    }

    final root = _MutableOpeningNameTreeNode(name: '', opening: null);
    for (final opening in shortestLines.values) {
      final sections = _openingNameSections(opening.name);
      var cumulativeSections = <String>[];
      var parent = root;
      for (final section in sections) {
        cumulativeSections = [...cumulativeSections, section];
        final openingAtSection = shortestLines[openingNameKey(cumulativeSections.join('_'))];
        final childKey = (
          name: section,
          openingKey: openingAtSection != null ? openingNameKey(openingAtSection.name) : null,
        );
        parent = parent.children.putIfAbsent(
          childKey,
          () => _MutableOpeningNameTreeNode(name: section, opening: openingAtSection),
        );
      }
    }

    return OpeningNameTree(children: _freezeChildren(root));
  }
}

/// A section can be a category, an opening, or both an opening and a parent.
class const OpeningNameTreeNode({
  required final String name,
  required final IList<OpeningNameTreeNode> children,
  required final FullOpening? opening,
});

class _MutableOpeningNameTreeNode({
  required final String name,
  required final FullOpening? opening,
}) {
  final Map<({String name, String? openingKey}), _MutableOpeningNameTreeNode> children = {};
}

IList<OpeningNameTreeNode> _freezeChildren(_MutableOpeningNameTreeNode parent) {
  final children = parent.children.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  return children
      .map(
        (child) => OpeningNameTreeNode(
          name: child.name,
          children: _freezeChildren(child),
          opening: child.opening,
        ),
      )
      .toIList();
}

List<String> _openingNameSections(String openingName) {
  final colonIndex = openingName.indexOf(':');
  if (colonIndex == -1) return [openingName];

  final family = openingName.substring(0, colonIndex);
  final variations = openingName.substring(colonIndex + 1).split(',').map((s) => s.trim()).toList();
  while (variations.length > 1 && variations.last.isEmpty) {
    variations.removeLast();
  }
  return [family, ...variations];
}
