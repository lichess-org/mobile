import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/local_chart_scan_controller.dart';
import 'package:lichess_mobile/src/model/analysis/summary_review_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_run_sheet.dart';
import 'package:lichess_mobile/src/widgets/acpl_chart.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/game_summary_table.dart';
import 'package:lichess_mobile/src/widgets/recommended_opening_training.dart';
import 'package:lichess_mobile/src/widgets/recommended_puzzle_training.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the shared scan configuration sheet for a single game's on-device Stockfish analysis.
Future<void> showLocalScanConfigSheet({
  required BuildContext context,
  required WidgetRef ref,
  required EvaluationContext evaluationContext,
  required ViewRoot root,
}) {
  final plyCount = root.mainline.length;
  return showAdaptiveBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => TutorStockfishScanSheet(
      singleGame: true,
      plyCount: plyCount,
      onStart:
          ({
            required maxGames,
            required depth,
            required maxTimePerPly,
            required threads,
            required engines,
          }) {
            ref
                .read(localChartScanControllerProvider(evaluationContext).notifier)
                .startManualScan(
                  root,
                  depth: depth,
                  maxTimePerPly: maxTimePerPly,
                  threads: threads,
                  engines: engines,
                );
          },
    ),
  );
}

/// Shared progress bar, status text, and Cancel action for an active [LocalChartScanState].
class const LocalScanProgressBar({
  required final EvaluationContext evaluationContext,
  required final LocalChartScanState localScan,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!localScan.isScanning || localScan.totalCount <= 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 4.0),
      child: Column(
        mainAxisSize: .min,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  formatLocalScanStatus(localScan),
                  style: const TextStyle(fontSize: 13),
                  overflow: .ellipsis,
                ),
              ),
              TextButton(
                onPressed: () {
                  ref
                      .read(localChartScanControllerProvider(evaluationContext).notifier)
                      .cancelScan();
                },
                child: Text(context.l10n.cancel),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: localScan.scannedCount / localScan.totalCount,
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }
}

class const ServerAnalysisSummary({
  required final ServerAnalysisSource? serverAnalysisSource,
  required final PlayersAnalysis? playersAnalysis,
  required final IMap<String, String> pgnHeaders,
  required final AcplChartParams? acplChartParams,
  required final Future<void> Function() onRequestServerAnalysis,
  final ViewRoot? root,
  final EvaluationContext? evaluationContext,
  final Division? division,
  final String? openingName,
  final int? rootPly,
  final int? currentNodePly,
  final bool? isOnMainline,
  final void Function(int nodeIndex)? onJumpToNode,
  final UciPath Function()? getCurrentPath,
  final LightUser? whiteUser,
  final LightUser? blackUser,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<ServerAnalysisSummary> createState() => _ServerAnalysisSummaryState();
}

class _ServerAnalysisSummaryState() extends ConsumerState<ServerAnalysisSummary> {
  Future<void>? _pendingRequest;
  LocalChartScanController? _scanController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureLocalScan());
  }

  @override
  void didUpdateWidget(covariant ServerAnalysisSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.root, widget.root) ||
        oldWidget.evaluationContext != widget.evaluationContext) {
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
    final ctx = widget.evaluationContext;
    final root = widget.root;
    if (ctx == null || root == null) {
      _scanController?.pauseForHiddenSummary();
      _scanController = null;
      return;
    }
    final next = ref.read(localChartScanControllerProvider(ctx).notifier);
    if (!identical(_scanController, next)) {
      _scanController?.pauseForHiddenSummary();
      _scanController = next;
    }
    next.ensureScanning(root);
  }

  void _triggerServerAnalysisRequest(BuildContext context) {
    if (ref.read(authControllerProvider) == null) {
      showSnackBar(context, context.l10n.youNeedAnAccountToDoThat);
      return;
    }
    setState(() {
      _pendingRequest = widget.onRequestServerAnalysis().catchError((Object e) {
        if (mounted) {
          showSnackBar(this.context, e.toString(), type: SnackBarType.error);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final analysisPrefs = ref.watch(analysisPreferencesProvider);
    final currentGameAnalysis = ref.watch(currentAnalysisProvider);
    final serverAnalysisAllowed = widget.serverAnalysisSource != null;

    if (analysisPrefs.enableServerAnalysis == false || !serverAnalysisAllowed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: .max,
            children: [
              const Spacer(),
              Text(context.l10n.computerAnalysisDisabled),
              if (serverAnalysisAllowed)
                FilledButton.tonal(
                  onPressed: () {
                    ref.read(analysisPreferencesProvider.notifier).toggleServerAnalysis();
                  },
                  child: Text(context.l10n.enable),
                ),
              const Spacer(),
            ],
          ),
        ),
      );
    }

    final ctx = widget.evaluationContext;
    final localScan = ctx != null ? ref.watch(localChartScanControllerProvider(ctx)) : null;
    final reviewState = ctx != null ? ref.watch(summaryReviewControllerProvider(ctx)) : null;

    final effectiveDivision = widget.division ?? widget.acplChartParams?.division;
    final root = widget.root;
    final metrics = root != null
        ? computeAnalysisChartMetrics(
            root: root,
            acplChartData: widget.acplChartParams?.acplChartData,
            localEvals: localScan?.evalsByMoveIndex ?? const IMapConst({}),
            division: effectiveDivision,
          )
        : null;

    final jumpCallback = widget.onJumpToNode ?? widget.acplChartParams?.onJumpToNode;
    final chartParams =
        widget.acplChartParams ??
        (jumpCallback != null && widget.rootPly != null && widget.currentNodePly != null
            ? (
                acplChartData: const IListConst([]),
                division: effectiveDivision,
                rootPly: widget.rootPly!,
                currentNodePly: widget.currentNodePly!,
                isOnMainline: widget.isOnMainline ?? true,
                onJumpToNode: jumpCallback,
              )
            : null);

    void handleTapCategory(
      Side side,
      SummaryMoveCategory category,
      IList<SummaryReviewMove> moves,
    ) {
      if (ctx == null || jumpCallback == null) return;
      final selected = ref
          .read(summaryReviewControllerProvider(ctx).notifier)
          .tapCategory(side: side, category: category, moves: moves);
      if (selected != null) {
        jumpCallback(selected.beforeNodeIndex);
        final path = widget.getCurrentPath?.call();
        if (path != null) {
          ref.read(summaryReviewControllerProvider(ctx).notifier).pinPath(path);
        }
      }
    }

    final openingName = widget.openingName ?? widget.pgnHeaders.get('Opening');
    final canRequestServer =
        widget.playersAnalysis == null && widget.serverAnalysisSource != currentGameAnalysis;
    final canAnalyzeOnDevice = ctx != null && root != null && localScan?.isManualScan != true;

    return ListView(
      children: [
        if (widget.serverAnalysisSource == currentGameAnalysis)
          const Padding(padding: EdgeInsets.only(top: 16.0), child: WaitingForServerAnalysis()),

        // Show the enhanced graph immediately even without server analysis yet.
        if (chartParams != null)
          AcplChart(
            params: chartParams,
            metrics: metrics,
            isLocalScanning: localScan?.isScanning ?? false,
            scannedCount: localScan?.scannedCount ?? 0,
            totalCount: localScan?.totalCount ?? 0,
            estimatedRemaining: localScan?.estimatedRemaining,
          ),

        if (ctx != null && localScan != null)
          LocalScanProgressBar(evaluationContext: ctx, localScan: localScan),

        if (localScan?.errorMessage case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Text(
              error,
              style: TextStyle(fontSize: 12, color: ColorScheme.of(context).error),
              textAlign: .center,
            ),
          ),

        if (canRequestServer || canAnalyzeOnDevice)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                alignment: .center,
                children: [
                  if (canAnalyzeOnDevice)
                    FilledButton.icon(
                      icon: const Icon(Icons.memory_rounded, size: 18),
                      onPressed: () {
                        showLocalScanConfigSheet(
                          context: context,
                          ref: ref,
                          evaluationContext: ctx,
                          root: root,
                        );
                      },
                      label: const Text('Analyze on device'),
                    ),
                  if (canRequestServer)
                    FutureBuilder<void>(
                      future: _pendingRequest,
                      builder: (context, snapshot) {
                        return FilledButton.tonal(
                          onPressed: snapshot.connectionState == ConnectionState.waiting
                              ? null
                              : () => _triggerServerAnalysisRequest(context),
                          child: Text(context.l10n.requestAComputerAnalysis),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),

        if (widget.playersAnalysis != null || (metrics != null && !metrics.isEmpty))
          GameSummaryTable(
            pgnHeaders: widget.pgnHeaders,
            playersAnalysis: widget.playersAnalysis,
            metrics: metrics,
            reviewState: reviewState,
            onTapSummaryCategory: ctx != null && jumpCallback != null ? handleTapCategory : null,
            whiteUser: widget.whiteUser,
            blackUser: widget.blackUser,
          ),

        RecommendedPuzzleTraining(openingName: openingName),
        RecommendedOpeningTraining(openingName: openingName),
      ],
    );
  }
}

class const WaitingForServerAnalysis({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: [
        Image.asset('assets/images/stockfish/icon.webp', width: 30, height: 30),
        const SizedBox(width: 8.0),
        Text(context.l10n.waitingForAnalysis),
        const SizedBox(width: 8.0),
        const CircularProgressIndicator.adaptive(),
      ],
    );
  }
}
