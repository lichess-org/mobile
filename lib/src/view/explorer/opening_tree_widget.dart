import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_name_tree.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';

/// Displays opening-name sections as a lazily expanded hierarchy.
class const OpeningTreeWidget({
  required final OpeningNameTree tree,
  required final void Function(FullOpening) onOpeningSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (tree.children.isEmpty) {
      return Center(child: Text(context.l10n.mobileOpeningNameTreeEmpty));
    }

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
          child: Text(context.l10n.mobileOpeningNameTree),
        ),
        for (final node in tree.children)
          _OpeningTreeNodeTile(node: node, depth: 0, onOpeningSelected: onOpeningSelected),
      ],
    );
  }
}

class const _OpeningTreeNodeTile({
  required final OpeningNameTreeNode node,
  required final int depth,
  required final void Function(FullOpening) onOpeningSelected,
  super.key,
}) extends StatefulWidget {
  @override
  State<_OpeningTreeNodeTile> createState() => _OpeningTreeNodeTileState();
}

class _OpeningTreeNodeTileState() extends State<_OpeningTreeNodeTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasChildren = widget.node.children.isNotEmpty;
    final opening = widget.node.opening;
    return Column(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: widget.depth * 16.0),
          child: ListTile(
            title: Text(widget.node.name),
            subtitle: opening == null ? null : Text(opening.eco),
            onTap: opening != null
                ? () => widget.onOpeningSelected(opening)
                : hasChildren
                ? () => setState(() => _isExpanded = !_isExpanded)
                : null,
            trailing: hasChildren
                ? IconButton(
                    tooltip: _isExpanded
                        ? context.l10n.mobileOpeningNameTreeCollapse
                        : context.l10n.mobileOpeningNameTreeExpand,
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                    icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                  )
                : null,
          ),
        ),
        if (_isExpanded)
          for (final child in widget.node.children)
            _OpeningTreeNodeTile(
              key: ValueKey('${widget.node.name}/${child.name}'),
              node: child,
              depth: widget.depth + 1,
              onOpeningSelected: widget.onOpeningSelected,
            ),
      ],
    );
  }
}
