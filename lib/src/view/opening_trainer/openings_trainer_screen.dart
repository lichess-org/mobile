import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_progress.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';

enum _OpeningFilter() {
  all,
  favorites,
  due,
  volA,
  volB,
  volC,
  volD,
  volE;

  String get label => switch (this) {
    .all => 'All',
    .favorites => 'Favorites',
    .due => 'Due for review',
    .volA => 'A · Flank',
    .volB => 'B · Semi-Open',
    .volC => 'C · Open',
    .volD => 'D · Closed',
    .volE => 'E · Indian',
  };

  String? get ecoLetter => switch (this) {
    .volA => 'A',
    .volB => 'B',
    .volC => 'C',
    .volD => 'D',
    .volE => 'E',
    _ => null,
  };
}

/// Offline-first browser for selecting and drilling openings from `assets/chess_openings.db`.
class const OpeningsTrainerScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const OpeningsTrainerScreen());
  }

  @override
  ConsumerState<OpeningsTrainerScreen> createState() => _OpeningsTrainerScreenState();
}

class _OpeningsTrainerScreenState() extends ConsumerState<OpeningsTrainerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _OpeningFilter _filter = .all;
  OpeningTrainerSideChoice _defaultSide = .auto;
  OpeningExplorerSource _defaultExplorerSource = .off;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final familiesAsync = ref.watch(openingFamiliesProvider);
    final progress = ref.watch(openingTrainerProgressProvider);
    final progressNotifier = ref.read(openingTrainerProgressProvider.notifier);
    final favorites = ref.watch(openingTrainerFavoritesProvider);
    final favoritesNotifier = ref.read(openingTrainerFavoritesProvider.notifier);
    final now = DateTime.now();

    final (dueCount, favoritesCount) = switch (familiesAsync) {
      AsyncData(:final value) => (
        value.fold<int>(
          0,
          (sum, family) =>
              sum + family.lines.where((line) => progressNotifier.isLineDue(line, now)).length,
        ),
        value.fold<int>(
          0,
          (sum, family) => sum + family.lines.where((line) => favorites.contains(line.id)).length,
        ),
      ),
      _ => (0, 0),
    };

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: const Text('Opening trainer'),
        actions: [
          if (progress.isNotEmpty)
            ContextMenuIconButton(
              consumeOutsideTap: true,
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: 'Opening trainer menu',
              actions: [
                ContextMenuAction(
                  icon: Icons.restart_alt,
                  label: 'Reset opening progress',
                  onPressed: () => _confirmReset(context),
                ),
              ],
            ),
        ],
      ),
      body: switch (familiesAsync) {
        AsyncData(:final value) => _buildContent(
          context,
          families: value,
          progress: progress,
          progressNotifier: progressNotifier,
          favorites: favorites,
          favoritesNotifier: favoritesNotifier,
          dueCount: dueCount,
          favoritesCount: favoritesCount,
          now: now,
        ),
        AsyncError(:final error) => Center(child: Text('Could not load openings: $error')),
        _ => const Center(child: CircularProgressIndicator.adaptive()),
      },
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required IList<OpeningFamily> families,
    required IMap<String, OpeningLineProgress> progress,
    required OpeningTrainerProgressNotifier progressNotifier,
    required ISet<String> favorites,
    required OpeningTrainerFavoritesNotifier favoritesNotifier,
    required int dueCount,
    required int favoritesCount,
    required DateTime now,
  }) {
    final trimmedQuery = _query.trim().toLowerCase();
    final filteredFamilies = <OpeningFamily>[];
    for (final family in families) {
      final matchingLines = [
        for (final line in family.lines)
          if (_matchesFilters(line, trimmedQuery, progressNotifier, favorites, now)) line,
      ];
      if (matchingLines.isNotEmpty) {
        filteredFamilies.add(
          OpeningFamily(name: family.name, ecoRange: family.ecoRange, lines: matchingLines.lock),
        );
      }
    }

    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
          child: CupertinoSearchTextField(
            controller: _searchController,
            placeholder: 'Search openings or ECO (e.g. Sicilian, B90)',
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 48.0,
          child: ListView(
            scrollDirection: .horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            children: [
              for (final f in _OpeningFilter.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    selected: _filter == f,
                    label: Text(switch (f) {
                      .due when dueCount > 0 => '${f.label} ($dueCount)',
                      .favorites when favoritesCount > 0 => '${f.label} ($favoritesCount)',
                      _ => f.label,
                    }),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4.0),
        Expanded(
          child: filteredFamilies.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      switch (_filter) {
                        .favorites =>
                          'No favorite openings yet.\nTap the star on any opening to save it here.',
                        .due => 'No openings due for review yet.\nTrain an opening to start your review schedule.',
                        _ => 'No matching openings found.',
                      },
                      textAlign: .center,
                      style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.only(bottom: bottomPadding + 16.0),
                  itemCount: filteredFamilies.length,
                  itemBuilder: (context, index) {
                    final family = filteredFamilies[index];
                    final familyDue = family.lines
                        .where((line) => progressNotifier.isLineDue(line, now))
                        .length;
                    return _FamilyExpansionTile(
                      family: family,
                      dueCount: familyDue,
                      progress: progress,
                      progressNotifier: progressNotifier,
                      favorites: favorites,
                      onToggleFavorite: favoritesNotifier.toggle,
                      now: now,
                      initiallyExpanded:
                          _filter == .favorites ||
                          (trimmedQuery.isNotEmpty && filteredFamilies.length <= 5),
                      onSelectLine: (line) => _openLaunchSheet(context, line),
                    );
                  },
                ),
        ),
      ],
    );
  }

  bool _matchesFilters(
    OpeningLine line,
    String queryLower,
    OpeningTrainerProgressNotifier progressNotifier,
    ISet<String> favorites,
    DateTime now,
  ) {
    if (_filter == .favorites && !favorites.contains(line.id)) {
      return false;
    }
    if (_filter == .due && !progressNotifier.isLineDue(line, now)) {
      return false;
    }
    final ecoLetter = _filter.ecoLetter;
    if (ecoLetter != null && !line.eco.startsWith(ecoLetter)) {
      return false;
    }
    if (queryLower.isEmpty) return true;
    return line.name.toLowerCase().contains(queryLower) ||
        line.eco.toLowerCase().contains(queryLower) ||
        line.pgnMoves.toLowerCase().contains(queryLower);
  }

  Future<void> _openLaunchSheet(BuildContext context, OpeningLine line) {
    return showAdaptiveBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (_) => _OpeningLaunchSheet(
        line: line,
        initialSideChoice: _defaultSide,
        initialExplorerSource: _defaultExplorerSource,
        onLaunch: (sideChoice, explorerSource, startInPreview) {
          setState(() {
            _defaultSide = sideChoice;
            _defaultExplorerSource = explorerSource;
          });
          Navigator.of(context).pushHidingTabBar(
            AnalysisScreen.buildOpeningTrainerRoute(
              OpeningTrainerArgs(
                line: line,
                side: line.resolveSide(sideChoice),
                sideChoice: sideChoice,
                explorerSource: explorerSource,
                startInPreview: startInPreview,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) {
    return showAdaptiveDialog<void>(
      context: context,
      builder: (context) => YesNoDialog(
        title: const Text('Reset opening progress'),
        content: const Text(
          'All saved opening accuracy, streaks, and review dates will be cleared.',
        ),
        onNo: () => Navigator.of(context).pop(),
        onYes: () {
          ref.read(openingTrainerProgressProvider.notifier).resetAll();
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

class const _FamilyExpansionTile({
  required final OpeningFamily family,
  required final int dueCount,
  required final IMap<String, OpeningLineProgress> progress,
  required final OpeningTrainerProgressNotifier progressNotifier,
  required final ISet<String> favorites,
  required final Future<void> Function(OpeningLine line) onToggleFavorite,
  required final DateTime now,
  required final bool initiallyExpanded,
  required final ValueChanged<OpeningLine> onSelectLine,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final practicedCount = family.lines
        .where((line) => progressNotifier.bestAccuracyForLine(line) != null)
        .length;

    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      title: Text(family.name, style: const TextStyle(fontWeight: .w600)),
      subtitle: Text(
        '${family.ecoRange} · ${family.lines.length} '
        '${family.lines.length == 1 ? 'line' : 'lines'}'
        '${practicedCount > 0 ? ' · $practicedCount trained' : ''}',
        style: TextStyle(fontSize: 12.5, color: textShade(context, Styles.subtitleOpacity)),
      ),
      trailing: dueCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
              decoration: BoxDecoration(
                color: LichessColors.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Text(
                '$dueCount due',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: .w600,
                  color: LichessColors.primary,
                ),
              ),
            )
          : null,
      children: [
        for (final line in family.lines)
          _VariationTile(
            line: line,
            bestAccuracy: progressNotifier.bestAccuracyForLine(line),
            isDue: progressNotifier.isLineDue(line, now),
            isFavorite: favorites.contains(line.id),
            onToggleFavorite: () => onToggleFavorite(line),
            onTap: () => onSelectLine(line),
          ),
      ],
    );
  }
}

class const _VariationTile({
  required final OpeningLine line,
  required final double? bestAccuracy,
  required final bool isDue,
  required final bool isFavorite,
  required final VoidCallback onToggleFavorite,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final title = line.variationName ?? line.familyName;
    final sideLabel = line.suggestedSide == Side.white ? 'W' : 'B';

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 24.0, right: 8.0),
      leading: SizedBox(
        width: 40.0,
        child: Text(
          line.eco,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: .w700,
            color: textShade(context, Styles.subtitleOpacity),
          ),
        ),
      ),
      title: Text(title, maxLines: 2, overflow: .ellipsis),
      subtitle: Text(
        '${line.pgnMoves}  (${line.plyCount} plies · $sideLabel)',
        maxLines: 1,
        overflow: .ellipsis,
        style: TextStyle(fontSize: 11.5, color: textShade(context, Styles.subtitleOpacity)),
      ),
      trailing: Row(
        mainAxisSize: .min,
        children: [
          if (bestAccuracy case final accuracy?)
            Text(
              '${accuracy.round()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: .w600,
                color: accuracy >= 90 ? LichessColors.green : LichessColors.primary,
              ),
            ),
          if (isDue) ...[
            const SizedBox(width: 6.0),
            const Icon(Icons.schedule, size: 15, color: LichessColors.primary),
          ],
          IconButton(
            visualDensity: .compact,
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 20,
              color: isFavorite ? Colors.amber : textShade(context, Styles.subtitleOpacity),
            ),
            onPressed: onToggleFavorite,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class const _OpeningLaunchSheet({
  required final OpeningLine line,
  required final OpeningTrainerSideChoice initialSideChoice,
  required final OpeningExplorerSource initialExplorerSource,
  required final void Function(
    OpeningTrainerSideChoice sideChoice,
    OpeningExplorerSource explorerSource,
    bool startInPreview,
  )
  onLaunch,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_OpeningLaunchSheet> createState() => _OpeningLaunchSheetState();
}

class _OpeningLaunchSheetState() extends ConsumerState<_OpeningLaunchSheet> {
  late OpeningTrainerSideChoice _sideChoice = widget.initialSideChoice;
  late OpeningExplorerSource _explorerSource = widget.initialExplorerSource;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.watch(isLoggedInProvider);
    final resolvedSide = widget.line.resolveSide(_sideChoice);
    final progress = ref.watch(openingTrainerProgressProvider);
    final lineProgress = progress[openingProgressKey(widget.line, resolvedSide)];
    final isFavorite = ref.watch(
      openingTrainerFavoritesProvider.select((favs) => favs.contains(widget.line.id)),
    );
    final effectiveExplorer = _explorerSource == .lichess && !isLoggedIn
        ? OpeningExplorerSource.masters
        : _explorerSource;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.0, 4.0, 20.0, MediaQuery.paddingOf(context).bottom + 20.0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Row(
            crossAxisAlignment: .start,
            children: [
              Expanded(
                child: Text(
                  '${widget.line.eco} ${widget.line.name}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: .w700),
                ),
              ),
              IconButton(
                visualDensity: .compact,
                tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFavorite ? Colors.amber : textShade(context, Styles.subtitleOpacity),
                ),
                onPressed: () =>
                    ref.read(openingTrainerFavoritesProvider.notifier).toggle(widget.line),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          Text(
            widget.line.pgnMoves,
            style: TextStyle(fontSize: 13, color: textShade(context, Styles.subtitleOpacity)),
          ),
          if (lineProgress != null) ...[
            const SizedBox(height: 12.0),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: ColorScheme.of(context).surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                '${resolvedSide == Side.white ? 'White' : 'Black'} stats: '
                '${lineProgress.attempts} ${lineProgress.attempts == 1 ? 'run' : 'runs'} · '
                'Best ${lineProgress.bestAccuracy.round()}% · '
                'Streak ${lineProgress.cleanStreak} · '
                'Interval ${lineProgress.intervalDays}d',
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ],
          const SizedBox(height: 16.0),
          Text('Train as', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 8.0,
            children: [
              for (final choice in OpeningTrainerSideChoice.values)
                ChoiceChip(
                  selected: _sideChoice == choice,
                  label: Text(
                    choice == .auto
                        ? 'Auto (${widget.line.suggestedSide == Side.white ? 'White' : 'Black'})'
                        : choice.label,
                  ),
                  onSelected: (_) => setState(() => _sideChoice = choice),
                ),
            ],
          ),
          const SizedBox(height: 14.0),
          Text('Opponent replies in book', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 8.0,
            children: [
              for (final source in OpeningExplorerSource.values)
                if (source != .lichess || isLoggedIn)
                  ChoiceChip(
                    selected: effectiveExplorer == source,
                    label: Text(source.label),
                    onSelected: (_) => setState(() => _explorerSource = source),
                  ),
            ],
          ),
          const SizedBox(height: 20.0),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Preview line'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onLaunch(_sideChoice, effectiveExplorer, true);
                  },
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start training'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onLaunch(_sideChoice, effectiveExplorer, false);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
