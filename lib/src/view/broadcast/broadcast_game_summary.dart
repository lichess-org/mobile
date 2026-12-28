import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/analysis/local_chart_scan_controller.dart';
import 'package:lichess_mobile/src/model/analysis/summary_review_controller.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_analysis_controller.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_preferences.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/view/analysis/server_analysis.dart';
import 'package:lichess_mobile/src/widgets/acpl_chart.dart';
import 'package:lichess_mobile/src/widgets/game_summary_table.dart';
import 'package:lichess_mobile/src/widgets/recommended_opening_training.dart';
import 'package:lichess_mobile/src/widgets/recommended_puzzle_training.dart';
import 'package:material_ui/material_ui.dart';

class const BroadcastGameSummary({
  required final BroadcastRoundId roundId,
  required final BroadcastGameId gameId,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<BroadcastGameSummary> createState() => _BroadcastGameSummaryState();
}

class _BroadcastGameSummaryState() extends ConsumerState<BroadcastGameSummary> {
  LocalChartScanController? _scanController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureLocalScan());
  }

  @override
  void didUpdateWidget(covariant BroadcastGameSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roundId != widget.roundId || oldWidget.gameId != widget.gameId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureLocalScan());
    }
  }

  @override
  void dispose() {
    _scanController?.pauseForHiddenSummary();
    _scanController = null;
    super.dispose();
  }

  void _ensureLocalScan() {
    if (!mounted) return;
    final ctrlProvider = broadcastAnalysisControllerProvider((
      roundId: widget.roundId,
      gameId: widget.gameId,
    ));
    final state = ref.read(ctrlProvider).value;
    if (state == null) {
      _scanController?.pauseForHiddenSummary();
      _scanController = null;
      return;
    }
    final next = ref.read(localChartScanControllerProvider(state.evaluationContext).notifier);
    if (!identical(_scanController, next)) {
      _scanController?.pauseForHiddenSummary();
      _scanController = next;
    }
    next.ensureScanning(state.root);
  }

  @override
  Widget build(BuildContext context) {
    final broadcastPrefs = ref.watch(broadcastPreferencesProvider);
    final ctrlProvider = broadcastAnalysisControllerProvider((
      roundId: widget.roundId,
      gameId: widget.gameId,
    ));
    final analysisState = ref.watch(ctrlProvider).requireValue;

    if (!broadcastPrefs.enableServerAnalysis) {
      return const Center(child: Text('No server analysis available'));
    }

    final ctx = analysisState.evaluationContext;
    final localScan = ref.watch(localChartScanControllerProvider(ctx));
    final reviewState = ref.watch(summaryReviewControllerProvider(ctx));
    final division = analysisState.analysisSummary?.division;
    final metrics = computeAnalysisChartMetrics(
      root: analysisState.root,
      acplChartData: analysisState.acplChartData,
      localEvals: localScan.evalsByMoveIndex,
      division: division,
    );

    void jumpToNode(int index) {
      ref.read(ctrlProvider.notifier).jumpToNthNodeOnMainline(index);
    }

    return ListView(
      children: [
        AcplChart(
          params: (
            acplChartData: analysisState.acplChartData ?? const IListConst([]),
            division: division,
            rootPly: analysisState.root.position.ply,
            currentNodePly: analysisState.currentNode.position.ply,
            isOnMainline: analysisState.isOnMainline,
            onJumpToNode: jumpToNode,
          ),
          metrics: metrics,
          isLocalScanning: localScan.isScanning,
          scannedCount: localScan.scannedCount,
          totalCount: localScan.totalCount,
          estimatedRemaining: localScan.estimatedRemaining,
        ),
        LocalScanProgressBar(evaluationContext: ctx, localScan: localScan),
        if (localScan.errorMessage case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Text(
              error,
              style: TextStyle(fontSize: 12, color: ColorScheme.of(context).error),
              textAlign: .center,
            ),
          ),
        if (!localScan.isManualScan)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              child: FilledButton.icon(
                icon: const Icon(Icons.memory_rounded, size: 18),
                onPressed: () {
                  showLocalScanConfigSheet(
                    context: context,
                    ref: ref,
                    evaluationContext: ctx,
                    root: analysisState.root,
                  );
                },
                label: const Text('Analyze on device'),
              ),
            ),
          ),
        if (analysisState.playersAnalysis != null || !metrics.isEmpty)
          GameSummaryTable(
            pgnHeaders: analysisState.pgnHeaders,
            playersAnalysis: analysisState.playersAnalysis,
            metrics: metrics,
            reviewState: reviewState,
            onTapSummaryCategory: (side, category, moves) {
              final selected = ref
                  .read(summaryReviewControllerProvider(ctx).notifier)
                  .tapCategory(side: side, category: category, moves: moves);
              if (selected != null) {
                jumpToNode(selected.beforeNodeIndex);
                final path = ref.read(ctrlProvider).requireValue.currentPath;
                ref.read(summaryReviewControllerProvider(ctx).notifier).pinPath(path);
              }
            },
          ),
        RecommendedPuzzleTraining(
          openingName:
              analysisState.currentBranchOpening?.name ?? analysisState.pgnHeaders.get('Opening'),
        ),
        RecommendedOpeningTraining(
          openingName:
              analysisState.currentBranchOpening?.name ?? analysisState.pgnHeaders.get('Opening'),
        ),
      ],
    );
  }
}
