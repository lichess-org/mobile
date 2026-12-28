import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_coach.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_controller.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_coach_tab.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_explore_tab.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_openings_tab.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_overview_tab.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_pieces_tab.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_run_sheet.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_time_tactics_tab.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_variants_phases_tab.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Main 7-tab hub for local, cached Profile Insights & Tutor.
class const ProfileTutorScreen({
  required final UserId userId,
  required final String username,
  super.key,
}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({required UserId userId, required String username}) {
    return buildScreenRoute(
      screen: ProfileTutorScreen(userId: userId, username: username),
    );
  }

  @override
  ConsumerState<ProfileTutorScreen> createState() => _ProfileTutorScreenState();
}

class _ProfileTutorScreenState()
    extends ConsumerState<ProfileTutorScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 7, vsync: this);
  late final TutorArgs _args = TutorArgs(userId: widget.userId, username: widget.username);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tutorControllerProvider(_args));
    final controller = ref.read(tutorControllerProvider(_args).notifier);

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            Text(
              '${widget.username} · Tutor',
              maxLines: 1,
              overflow: .ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: .w700),
            ),
            if (state.hasData)
              Text(
                '${state.insights.totalGames}/${state.digests.length} games · '
                '${state.insights.analyzedGames} analyzed',
                style: TextStyle(fontSize: 11, color: textShade(context, Styles.subtitleOpacity)),
              ),
          ],
        ),
        actions: [
          if (state.hasData && !state.isFetching)
            IconButton(
              tooltip: 'Update with new games',
              icon: const Icon(Icons.sync_rounded),
              onPressed: controller.runUpdate,
            ),
          ContextMenuIconButton(
            consumeOutsideTap: true,
            icon: const Icon(Icons.more_horiz),
            semanticsLabel: 'Tutor menu',
            actions: [
              ContextMenuAction(
                icon: Icons.refresh_rounded,
                label: 'Full rerun / configure',
                onPressed: () => _openRunSheet(context, state, controller),
              ),
              if (state.insights.unanalyzedStandardGames > 0 && !state.isScanning)
                ContextMenuAction(
                  icon: Icons.memory_rounded,
                  label: 'Local Stockfish scan (${state.insights.unanalyzedStandardGames})',
                  onPressed: () => _openScanSheet(context, state, controller),
                ),
              if (state.hasData && state.coachReport != null) ...[
                ContextMenuAction(
                  icon: Icons.description_outlined,
                  label: 'Export Markdown report',
                  onPressed: () {
                    final md = exportTutorMarkdownReport(
                      username: widget.username,
                      insights: state.insights,
                      report: state.coachReport!,
                    );
                    launchShareDialog(context, ShareParams(text: md));
                  },
                ),
                ContextMenuAction(
                  icon: Icons.data_object_rounded,
                  label: 'Export JSON snapshot',
                  onPressed: () {
                    final json = exportTutorJsonReport(
                      username: widget.username,
                      insights: state.insights,
                      report: state.coachReport!,
                    );
                    launchShareDialog(context, ShareParams(text: json));
                  },
                ),
              ],
              if (state.hasData)
                ContextMenuAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'Clear cached data',
                  onPressed: controller.clearCache,
                ),
            ],
          ),
        ],
        bottom: state.hasData
            ? TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: .start,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Openings'),
                  Tab(text: 'Pieces'),
                  Tab(text: 'Variants & Phases'),
                  Tab(text: 'Time & Tactics'),
                  Tab(text: 'Tutor'),
                  Tab(text: 'Explore'),
                ],
              )
            : null,
      ),
      body: _buildBody(context, state, controller),
    );
  }

  Widget _buildBody(BuildContext context, TutorState state, TutorController controller) {
    if (state.isLoadingCache) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (!state.hasData && !state.isFetching) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: .min,
            children: [
              const Icon(Icons.psychology_rounded, size: 56, color: LichessColors.primary),
              const SizedBox(height: 12),
              Text(
                'Create Tutor & Insights for ${widget.username}',
                textAlign: .center,
                style: const TextStyle(fontSize: 18, fontWeight: .w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Analyzes openings, piece usage & heatmaps, variant/phase accuracy, clocks, '
                'tactics, mistake drills, and opponent prep — 100% locally and cached on device.',
                textAlign: .center,
                style: TextStyle(fontSize: 13),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  state.errorMessage!,
                  textAlign: .center,
                  style: const TextStyle(color: LichessColors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: const Icon(Icons.auto_graph_rounded),
                label: const Text('Analyze games (200 · 90d · Rated)'),
                onPressed: () => controller.runFull(state.config),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Configure count & filters'),
                onPressed: () => _openRunSheet(context, state, controller),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        if (state.isFetching)
          _ProgressBanner(
            label: state.fetchWorkers > 0
                ? 'Analyzing games: ${state.fetchAnalyzedCount}/${state.fetchTarget} '
                      '(${state.fetchCount} fetched · ${state.fetchWorkers} '
                      '${state.fetchWorkers == 1 ? 'worker' : 'workers'})'
                : 'Fetching games: ${state.fetchCount} / ${state.fetchTarget}',
            progress: state.fetchTarget > 0
                ? ((state.fetchWorkers > 0 ? state.fetchAnalyzedCount : state.fetchCount) /
                          state.fetchTarget)
                      .clamp(0, 1)
                : null,
            onCancel: controller.cancelFetch,
          ),
        if (state.isScanning)
          _ProgressBanner(
            label:
                'Stockfish scan: game ${state.scanGamesDone}/${state.scanGamesTotal}'
                '${state.scanEngines > 1 ? ' · ${state.scanEngines} engines' : ''}'
                ' · ${state.scanThreads}t · d${state.scanDepth} '
                '(${state.scanPliesDone}/${state.scanPliesTotal} plies)'
                '${state.scanEta != null ? ' · ~${formatTutorScanEta(state.scanEta!)} left' : ''}',
            progress: state.scanPliesTotal > 0
                ? (state.scanPliesDone / state.scanPliesTotal).clamp(0, 1)
                : null,
            onCancel: controller.cancelLocalStockfishScan,
          ),
        if (state.errorMessage != null)
          Container(
            width: double.infinity,
            color: LichessColors.red.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              state.errorMessage!,
              style: const TextStyle(color: LichessColors.red, fontSize: 12),
            ),
          ),
        if (state.hasData) ...[
          _GlobalFilterBar(
            state: state,
            onUpdateFilter: controller.updateFilter,
            onReset: controller.resetFilters,
            onClearAll: controller.clearFilters,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                TutorOverviewTab(
                  state: state,
                  onRunUpdate: controller.runUpdate,
                  onOpenConfig: () => _openRunSheet(context, state, controller),
                  onOpenScan: () => _openScanSheet(context, state, controller),
                ),
                TutorOpeningsTab(insights: state.insights),
                TutorPiecesTab(insights: state.insights),
                TutorVariantsPhasesTab(insights: state.insights),
                TutorTimeTacticsTab(insights: state.insights),
                TutorCoachTab(userId: widget.userId, username: widget.username, state: state),
                TutorExploreTab(state: state, onChangeQuery: controller.setMatrixQuery),
              ],
            ),
          ),
        ] else
          const Expanded(child: SizedBox.shrink()),
      ],
    );
  }

  void _openRunSheet(BuildContext context, TutorState state, TutorController controller) {
    showAdaptiveBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => TutorRunConfigSheet(
        initialConfig: state.config,
        username: widget.username,
        onStart: controller.runFull,
      ),
    );
  }

  void _openScanSheet(BuildContext context, TutorState state, TutorController controller) {
    showAdaptiveBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => TutorStockfishScanSheet(
        unanalyzedCount: state.insights.unanalyzedStandardGames,
        onStart:
            ({
              required maxGames,
              required depth,
              required maxTimePerPly,
              required threads,
              required engines,
            }) => controller.startLocalStockfishScan(
              maxGames: maxGames,
              depth: depth,
              maxTimePerPly: maxTimePerPly,
              threads: threads,
              engines: engines,
            ),
      ),
    );
  }
}

class const _ProgressBanner({
  required final String label,
  required final double? progress,
  required final VoidCallback onCancel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorScheme.of(context).secondaryContainer.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: .w600)),
                ),
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    visualDensity: .compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}

class const _GlobalFilterBar({
  required final TutorState state,
  required final void Function(TutorFilterState) onUpdateFilter,
  required final VoidCallback onReset,
  required final VoidCallback onClearAll,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final filter = state.filter;
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: .horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          if (!filter.isEmpty) ...[
            ActionChip(
              avatar: const Icon(Icons.clear_rounded, size: 15),
              label: Text('Clear all (${filter.activeCount})'),
              onPressed: onClearAll,
            ),
            const SizedBox(width: 6),
          ],
          if (!filter.isDefault) ...[
            ActionChip(
              avatar: const Icon(Icons.restart_alt_rounded, size: 15),
              label: const Text('Reset'),
              onPressed: onReset,
            ),
            const SizedBox(width: 6),
          ],
          ChoiceChip(
            label: const Text('White'),
            selected: filter.side == Side.white,
            onSelected: (sel) =>
                onUpdateFilter(filter.copyWith(side: () => sel ? Side.white : null)),
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: const Text('Black'),
            selected: filter.side == Side.black,
            onSelected: (sel) =>
                onUpdateFilter(filter.copyWith(side: () => sel ? Side.black : null)),
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: const Text('Rated'),
            selected: filter.rated == true,
            onSelected: (sel) => onUpdateFilter(filter.copyWith(rated: () => sel ? true : null)),
          ),
          const SizedBox(width: 6),
          for (final dr in TutorDateRange.values)
            if (dr != .all) ...[
              ChoiceChip(
                label: Text(dr.label),
                selected: filter.dateRange == dr,
                onSelected: (sel) => onUpdateFilter(filter.copyWith(dateRange: sel ? dr : .all)),
              ),
              const SizedBox(width: 6),
            ],
          for (final perf in state.insights.availablePerfs) ...[
            FilterChip(
              label: Text(perf.shortTitle),
              selected: filter.perfs.contains(perf),
              onSelected: (sel) => onUpdateFilter(
                filter.copyWith(perfs: sel ? filter.perfs.add(perf) : filter.perfs.remove(perf)),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}
