import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/explorer/opening_line.dart';
import 'package:lichess_mobile/src/model/explorer/opening_name_search.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/explorer/opening_tree_widget.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:material_ui/material_ui.dart';

const _searchDebounceDuration = Duration(milliseconds: 250);
const _maxSearchLength = 200;

/// Search and browse the local opening catalogue.
class const OpeningSearchScreen({required final AnalysisOptions analysisOptions})
    extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({required AnalysisOptions analysisOptions}) {
    return buildScreenRoute(screen: OpeningSearchScreen(analysisOptions: analysisOptions));
  }

  @override
  ConsumerState<OpeningSearchScreen> createState() => _OpeningSearchScreenState();
}

class _OpeningSearchScreenState() extends ConsumerState<OpeningSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final query = value.length > _maxSearchLength ? value.substring(0, _maxSearchLength) : value;
    if (query != value) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }

    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() => _query = '');
    } else {
      _debounce = Timer(_searchDebounceDuration, () {
        if (mounted) setState(() => _query = query.trim());
      });
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  void _onOpeningSelected(FullOpening opening) {
    late final OpeningLine line;
    try {
      line = .fromOpening(opening);
    } on FormatException {
      showSnackBar(context, context.l10n.mobileOpeningNameSearchInvalidOpening);
      return;
    }

    final analysisOptions = AnalysisOptions.pgn(
      id: StringId('opening-${opening.eco}-${DateTime.now().microsecondsSinceEpoch}'),
      orientation: widget.analysisOptions.orientation,
      pgn: line.pgn,
      isComputerAnalysisAllowed: true,
      variant: Variant.standard,
    );
    final analysisRoute = AnalysisScreen.buildRoute(analysisOptions);
    showAdaptiveActionSheet<void>(
      context: context,
      title: Text(opening.name),
      actions: [
        if (widget.analysisOptions is! ActiveCorrespondenceGame)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.mobileReplaceCurrentAnalysis),
            onPressed: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              navigator.pushReplacementHidingTabBar(analysisRoute);
            },
          ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.mobileOpenNewAnalysis),
          onPressed: () => Navigator.of(context).push(analysisRoute),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: PlatformSearchBar(
          controller: _searchController,
          hintText: context.l10n.mobileOpeningNameSearchHint,
          onChanged: _onSearchChanged,
          onClear: _clearSearch,
          inAppBar: true,
          autoFocus: true,
        ),
        centerTitle: false,
      ),
      body: _query.isEmpty
          ? _OpeningTreeBody(onOpeningSelected: _onOpeningSelected)
          : _OpeningSearchResults(query: _query, onOpeningSelected: _onOpeningSelected),
    );
  }
}

class const _OpeningTreeBody({required final void Function(FullOpening) onOpeningSelected})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(openingNameTreeProvider)) {
      AsyncData(value: final tree) => OpeningTreeWidget(
        tree: tree,
        onOpeningSelected: onOpeningSelected,
      ),
      AsyncError() => _OpeningLoadError(onRetry: () => ref.invalidate(openingNameTreeProvider)),
      _ => const Center(child: CenterLoadingIndicator()),
    };
  }
}

class const _OpeningSearchResults({
  required final String query,
  required final void Function(FullOpening) onOpeningSelected,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(openingNameSearchProvider(query))) {
      AsyncData(value: final openings) when openings.isNotEmpty => ListView.builder(
        itemCount: openings.length,
        itemBuilder: (context, index) {
          final opening = openings.get(index);
          return ListTile(
            title: Text(opening.name),
            subtitle: Text(context.l10n.mobileOpeningNameSearchEco(opening.eco)),
            onTap: () => onOpeningSelected(opening),
          );
        },
      ),
      AsyncData() => Center(child: Text(context.l10n.mobileNoSearchResults)),
      AsyncError() => _OpeningLoadError(
        onRetry: () => ref.invalidate(openingNameSearchProvider(query)),
      ),
      _ => const Center(child: CenterLoadingIndicator()),
    };
  }
}

class const _OpeningLoadError({required final VoidCallback onRetry}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.mobileSomethingWentWrong),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}
