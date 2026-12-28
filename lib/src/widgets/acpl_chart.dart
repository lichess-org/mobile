import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/local_chart_scan_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';

/// Visual specification for each series in the enhanced analysis graph.
typedef ChartSeriesStyle = ({Color color, List<int>? dashArray, bool isVerticalMarker, bool isBox});

ChartSeriesStyle _seriesStyle(AnalysisChartSeries series) => switch (series) {
  .accuracy => (
    color: const Color(0xFFE040FB),
    dashArray: const [2, 3],
    isVerticalMarker: false,
    isBox: false,
  ),
  .local => (
    color: const Color(0xFFD4AF37),
    dashArray: null,
    isVerticalMarker: false,
    isBox: false,
  ),
  .material => (
    color: const Color(0xFF4CAF50),
    dashArray: const [2, 3],
    isVerticalMarker: false,
    isBox: false,
  ),
  .principled => (
    color: const Color(0xFFD32F2F),
    dashArray: null,
    isVerticalMarker: false,
    isBox: false,
  ),
  .tension => (
    color: const Color(0xFFF44336),
    dashArray: const [6, 4],
    isVerticalMarker: false,
    isBox: false,
  ),
  .potential => (
    color: const Color(0xFF66BB6A),
    dashArray: const [2, 3],
    isVerticalMarker: false,
    isBox: false,
  ),
  .sharpness => (
    color: const Color(0xFFF48FB1),
    dashArray: const [2, 3],
    isVerticalMarker: false,
    isBox: false,
  ),
  .brilliance => (
    color: const Color(0xFF2E7D32),
    dashArray: const [2, 3],
    isVerticalMarker: false,
    isBox: false,
  ),
  .coordination => (
    color: const Color(0xFF26A69A),
    dashArray: const [2, 3],
    isVerticalMarker: false,
    isBox: false,
  ),
  .critical => (
    color: const Color(0xFFFF9800),
    dashArray: null,
    isVerticalMarker: true,
    isBox: false,
  ),
  .moves => (color: const Color(0xFFE040FB), dashArray: null, isVerticalMarker: false, isBox: true),
};

typedef AcplChartParams = ({
  /// The evaluation data points to display on the chart
  IList<ExternalEval> acplChartData,

  /// Game phase division information (opening/middlegame/endgame boundaries)
  Division? division,

  /// The ply number at the root of the analysis tree
  int rootPly,

  /// The ply number of the current position being viewed
  int currentNodePly,

  /// Whether the current node is on the main line
  bool isOnMainline,

  /// Callback when user taps/drags to jump to a specific node
  void Function(int nodeIndex) onJumpToNode,
});

/// Enhanced analysis graph displaying evaluation, accuracy, local Stockfish curve, positional
/// heuristics, critical turning points, move markers, and a fullscreen landscape viewer.
class const AcplChart({
  required final AcplChartParams params,
  final AnalysisChartMetrics? metrics,
  final bool isLocalScanning = false,
  final int scannedCount = 0,
  final int totalCount = 0,
  final Duration? estimatedRemaining,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabledSeries = ref.watch(
      analysisPreferencesProvider.select((p) => p.enabledChartSeries),
    );
    final effectiveMetrics = metrics;

    if (effectiveMetrics == null) {
      return _LegacyAcplChart(params: params);
    }

    return Column(
      mainAxisSize: .min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 0.0),
          child: Stack(
            children: [
              AspectRatio(
                aspectRatio: 3.3,
                child: _EnhancedChartCanvas(
                  metrics: effectiveMetrics,
                  enabledSeries: enabledSeries,
                  division: effectiveMetrics.division ?? params.division,
                  currentNodePly: params.currentNodePly,
                  rootPly: params.rootPly,
                  isOnMainline: params.isOnMainline,
                  onTapOrDragIndex: params.onJumpToNode,
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(6),
                  child: IconButton(
                    iconSize: 18,
                    visualDensity: .compact,
                    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                    padding: EdgeInsets.zero,
                    tooltip: 'Fullscreen chart',
                    icon: const Icon(Icons.fullscreen_rounded, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute<void>(
                          fullscreenDialog: true,
                          builder: (_) => AnalysisChartFullscreenScreen(
                            metrics: effectiveMetrics,
                            division: effectiveMetrics.division ?? params.division,
                            currentNodePly: params.currentNodePly,
                            rootPly: params.rootPly,
                            isOnMainline: params.isOnMainline,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (isLocalScanning && totalCount > 0)
                Positioned(
                  left: 6,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: .min,
                      children: [
                        const SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          switch (formatLocalScanEta(estimatedRemaining)) {
                            final eta? => '$scannedCount/$totalCount · $eta',
                            null => '$scannedCount/$totalCount',
                          },
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFFD4AF37),
                            fontWeight: .w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        AnalysisChartLegend(
          enabledSeries: enabledSeries,
          scrollable: true,
          onToggle: (series) {
            ref.read(analysisPreferencesProvider.notifier).toggleChartSeries(series);
          },
        ),
      ],
    );
  }
}

/// Interactive bottom legend displaying color swatches and toggleable series names.
class const AnalysisChartLegend({
  required final Set<AnalysisChartSeries> enabledSeries,
  required final void Function(AnalysisChartSeries series) onToggle,
  final bool scrollable = true,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      for (final series in AnalysisChartSeries.values)
        _LegendChip(
          series: series,
          enabled: enabledSeries.contains(series),
          onTap: () => onToggle(series),
        ),
    ];

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: .horizontal,
        padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 6.0),
        child: Row(mainAxisSize: .min, children: items),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: Wrap(alignment: .center, spacing: 2.0, runSpacing: 4.0, children: items),
    );
  }
}

class const _LegendChip({
  required final AnalysisChartSeries series,
  required final bool enabled,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = _seriesStyle(series);
    final baseTextColor = Theme.of(context).textTheme.labelMedium?.color ?? Colors.white;
    final fgColor = enabled ? baseTextColor : baseTextColor.withValues(alpha: 0.35);

    if (style.isBox) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: enabled ? style.color.withValues(alpha: 0.25) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: enabled ? style.color : baseTextColor.withValues(alpha: 0.25),
                width: enabled ? 1.4 : 0.8,
              ),
              boxShadow: enabled
                  ? [BoxShadow(color: style.color.withValues(alpha: 0.4), blurRadius: 6)]
                  : null,
            ),
            child: Text(
              series.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: enabled ? .w700 : .w500,
                color: enabled ? style.color : baseTextColor.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 2.0),
        child: Column(
          mainAxisSize: .min,
          children: [
            SizedBox(
              width: 34,
              height: 4,
              child: CustomPaint(
                painter: _SwatchLinePainter(
                  color: enabled ? style.color : style.color.withValues(alpha: 0.25),
                  dashArray: style.dashArray,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              series.label,
              style: TextStyle(fontSize: 11, fontWeight: enabled ? .w600 : .w400, color: fgColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchLinePainter({required final Color color, required final List<int>? dashArray})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = .round;
    final y = size.height / 2;

    final dashPattern = dashArray;
    if (dashPattern == null) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }

    final dash = dashPattern[0].toDouble() * 1.4;
    final gap = dashPattern[1].toDouble() * 1.4;
    var x = 0.0;
    while (x < size.width) {
      final end = math.min(x + dash, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _SwatchLinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashArray != dashArray;
}

class const _EnhancedChartCanvas({
  required final AnalysisChartMetrics metrics,
  required final Set<AnalysisChartSeries> enabledSeries,
  required final Division? division,
  required final int rootPly,
  required final int currentNodePly,
  required final bool isOnMainline,
  final int? inspectIndex,
  final void Function(int nodeIndex)? onTapOrDragIndex,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mainLineColor = Theme.of(context).colorScheme.secondary;
    final brightness = Theme.of(context).brightness;
    final whiteFill = brightness == .light
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : Theme.of(context).colorScheme.outline;
    final blackFill = brightness == .light
        ? Theme.of(context).colorScheme.outline
        : const Color(0xFF0B0B0B);

    // Base evaluation area curve (server preferred, falls back to local Stockfish evals).
    final areaSpots = <FlSpot>[];
    for (var i = 0; i < metrics.length; i++) {
      final val = metrics.serverEvalSpots[i] ?? metrics.localEvalSpots[i];
      if (val != null) {
        areaSpots.add(FlSpot(i.toDouble(), val));
      }
    }

    List<FlSpot> denseSpots(IList<double> values) => [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];

    List<FlSpot> sparseSpots(IList<double?> values) => [
      for (var i = 0; i < values.length; i++)
        if (values[i] != null) FlSpot(i.toDouble(), values[i]!),
    ];

    LineChartBarData overlayLine(
      AnalysisChartSeries series,
      List<FlSpot> spots, {
      double width = 1.6,
    }) {
      final style = _seriesStyle(series);
      return LineChartBarData(
        spots: spots,
        isCurved: false,
        barWidth: width,
        color: style.color,
        dashArray: style.dashArray,
        dotData: const FlDotData(show: false),
      );
    }

    final moveMarkerSpots = <FlSpot>[];
    final markerColorByIndex = <int, Color>{};
    if (enabledSeries.contains(AnalysisChartSeries.moves)) {
      for (final marker in metrics.moveMarkers) {
        moveMarkerSpots.add(FlSpot(marker.index.toDouble(), marker.y));
        markerColorByIndex[marker.index] = switch (marker.kind) {
          .good => LichessColors.green,
          .inaccuracy => LichessColors.inaccuracy,
          .mistake => LichessColors.mistake,
          .blunder => LichessColors.blunder,
        };
      }
    }

    final bars = <LineChartBarData>[
      if (areaSpots.isNotEmpty)
        LineChartBarData(
          spots: areaSpots,
          isCurved: false,
          barWidth: 1.0,
          color: mainLineColor.withValues(alpha: 0.7),
          aboveBarData: BarAreaData(
            show: true,
            color: blackFill.withValues(alpha: 0.78),
            applyCutOffY: true,
          ),
          belowBarData: BarAreaData(
            show: true,
            color: whiteFill.withValues(alpha: 0.65),
            applyCutOffY: true,
          ),
          dotData: const FlDotData(show: false),
        ),
      if (enabledSeries.contains(AnalysisChartSeries.accuracy))
        overlayLine(.accuracy, sparseSpots(metrics.accuracySpots), width: 1.8),
      if (enabledSeries.contains(AnalysisChartSeries.local))
        overlayLine(.local, sparseSpots(metrics.localEvalSpots), width: 1.8),
      if (enabledSeries.contains(AnalysisChartSeries.material))
        overlayLine(.material, denseSpots(metrics.materialSpots), width: 1.5),
      if (enabledSeries.contains(AnalysisChartSeries.principled))
        overlayLine(.principled, denseSpots(metrics.principledSpots), width: 1.4),
      if (enabledSeries.contains(AnalysisChartSeries.tension))
        overlayLine(.tension, denseSpots(metrics.tensionSpots), width: 1.3),
      if (enabledSeries.contains(AnalysisChartSeries.potential))
        overlayLine(.potential, denseSpots(metrics.potentialSpots), width: 1.3),
      if (enabledSeries.contains(AnalysisChartSeries.sharpness))
        overlayLine(.sharpness, denseSpots(metrics.sharpnessSpots), width: 1.3),
      if (enabledSeries.contains(AnalysisChartSeries.brilliance))
        overlayLine(.brilliance, denseSpots(metrics.brillianceSpots), width: 1.4),
      if (enabledSeries.contains(AnalysisChartSeries.coordination))
        overlayLine(.coordination, denseSpots(metrics.coordinationSpots), width: 1.3),
      if (enabledSeries.contains(AnalysisChartSeries.moves) && moveMarkerSpots.isNotEmpty)
        LineChartBarData(
          spots: moveMarkerSpots,
          barWidth: 0,
          color: Colors.transparent,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, _, _, _) {
              final idx = spot.x.round();
              final color = markerColorByIndex[idx] ?? const Color(0xFFE040FB);
              return FlDotCirclePainter(
                radius: 2.8,
                color: color,
                strokeWidth: 0.7,
                strokeColor: Colors.black.withValues(alpha: 0.6),
              );
            },
          ),
        ),
    ];

    final criticalStyle = _seriesStyle(.critical);
    final divisionLines = _buildDivisionLines(context, division);
    final maxX = math.max(1, metrics.length - 1).toDouble();

    final chart = LineChart(
      LineChartData(
        lineTouchData: const LineTouchData(enabled: false),
        minX: 0,
        maxX: maxX,
        minY: -1.0,
        maxY: 1.0,
        lineBarsData: bars,
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(y: 0, color: Colors.grey.withValues(alpha: 0.35), strokeWidth: 0.7),
          ],
          verticalLines: [
            if (enabledSeries.contains(AnalysisChartSeries.critical))
              for (final idx in metrics.criticalIndices)
                VerticalLine(
                  x: idx.toDouble(),
                  color: criticalStyle.color.withValues(alpha: 0.75),
                  strokeWidth: 1.0,
                ),
            if (isOnMainline && inspectIndex == null)
              VerticalLine(
                x: (currentNodePly - 1 - rootPly).toDouble(),
                color: mainLineColor,
                strokeWidth: 1.2,
              ),
            if (inspectIndex != null)
              VerticalLine(
                x: inspectIndex!.toDouble(),
                color: Colors.white.withValues(alpha: 0.9),
                strokeWidth: 1.4,
                dashArray: const [4, 3],
              ),
            ...divisionLines,
          ],
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.withValues(alpha: 0.25), width: 0.8),
        ),
        titlesData: const FlTitlesData(show: false),
      ),
      duration: Duration.zero,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        void handleOffset(Offset offset) {
          final cb = onTapOrDragIndex;
          if (cb == null || metrics.length < 2) return;
          final idx = (offset.dx / constraints.maxWidth * (metrics.length - 1)).round().clamp(
            0,
            metrics.length - 1,
          );
          cb(idx);
        }

        return Semantics(
          label: context.l10n.advantage,
          child: GestureDetector(
            behavior: .opaque,
            onTapUp: (details) => handleOffset(details.localPosition),
            onHorizontalDragStart: (details) => handleOffset(details.localPosition),
            onHorizontalDragUpdate: (details) => handleOffset(details.localPosition),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: brightness == .dark
                    ? const Color(0xFF1A1A1A)
                    : Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(borderRadius: BorderRadius.circular(6), child: chart),
            ),
          ),
        );
      },
    );
  }
}

/// Dedicated fullscreen landscape view of the enhanced analysis graph.
///
/// Tapping or dragging across the chart shows a read-only crosshair and floating tooltip with
/// the move label and values for all active series without changing the board position.
class const AnalysisChartFullscreenScreen({
  required final AnalysisChartMetrics metrics,
  required final Division? division,
  required final int rootPly,
  required final int currentNodePly,
  required final bool isOnMainline,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<AnalysisChartFullscreenScreen> createState() =>
      _AnalysisChartFullscreenScreenState();
}

class _AnalysisChartFullscreenScreenState() extends ConsumerState<AnalysisChartFullscreenScreen> {
  int? _inspectIndex;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabledSeries = ref.watch(
      analysisPreferencesProvider.select((p) => p.enabledChartSeries),
    );
    final idx = _inspectIndex;

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 4.0),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: _EnhancedChartCanvas(
                        metrics: widget.metrics,
                        enabledSeries: enabledSeries,
                        division: widget.division,
                        rootPly: widget.rootPly,
                        currentNodePly: widget.currentNodePly,
                        isOnMainline: widget.isOnMainline,
                        inspectIndex: idx,
                        // Read-only in fullscreen: inspect values without moving the board.
                        onTapOrDragIndex: (i) {
                          setState(() => _inspectIndex = i);
                        },
                      ),
                    ),
                    if (idx != null && idx < widget.metrics.length)
                      Positioned(
                        top: 8,
                        left: 10,
                        child: IgnorePointer(
                          child: _FullscreenTooltip(
                            metrics: widget.metrics,
                            index: idx,
                            enabledSeries: enabledSeries,
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        child: IconButton(
                          tooltip: 'Exit fullscreen',
                          icon: const Icon(Icons.fullscreen_exit_rounded, color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnalysisChartLegend(
              enabledSeries: enabledSeries,
              scrollable: false,
              onToggle: (series) {
                ref.read(analysisPreferencesProvider.notifier).toggleChartSeries(series);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class const _FullscreenTooltip({
  required final AnalysisChartMetrics metrics,
  required final int index,
  required final Set<AnalysisChartSeries> enabledSeries,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, Color)>[];

    String fmtSigned(double v) => v >= 0 ? '+${v.toStringAsFixed(2)}' : v.toStringAsFixed(2);
    String fmtPct(double? v) => v != null ? '${v.round()}%' : '—';

    if (enabledSeries.contains(AnalysisChartSeries.accuracy)) {
      rows.add((
        'Accuracy',
        fmtPct(metrics.accuracyPercents[index]),
        _seriesStyle(.accuracy).color,
      ));
    }
    if (enabledSeries.contains(AnalysisChartSeries.local)) {
      final v = metrics.localEvalSpots[index];
      rows.add(('Local', v != null ? fmtSigned(v) : '—', _seriesStyle(.local).color));
    }
    if (enabledSeries.contains(AnalysisChartSeries.material)) {
      final d = metrics.materialDiffs[index];
      rows.add(('Material', d > 0 ? '+$d' : '$d', _seriesStyle(.material).color));
    }
    if (enabledSeries.contains(AnalysisChartSeries.principled)) {
      rows.add((
        'Principled',
        fmtSigned(metrics.principledSpots[index]),
        _seriesStyle(.principled).color,
      ));
    }
    if (enabledSeries.contains(AnalysisChartSeries.tension)) {
      rows.add(('Tension', fmtSigned(metrics.tensionSpots[index]), _seriesStyle(.tension).color));
    }
    if (enabledSeries.contains(AnalysisChartSeries.potential)) {
      rows.add((
        'Potential',
        fmtSigned(metrics.potentialSpots[index]),
        _seriesStyle(.potential).color,
      ));
    }
    if (enabledSeries.contains(AnalysisChartSeries.sharpness)) {
      rows.add((
        'Sharpness',
        fmtSigned(metrics.sharpnessSpots[index]),
        _seriesStyle(.sharpness).color,
      ));
    }
    if (enabledSeries.contains(AnalysisChartSeries.brilliance)) {
      rows.add((
        'Brilliance',
        fmtSigned(metrics.brillianceSpots[index]),
        _seriesStyle(.brilliance).color,
      ));
    }
    if (enabledSeries.contains(AnalysisChartSeries.coordination)) {
      rows.add((
        'Coordination',
        fmtSigned(metrics.coordinationSpots[index]),
        _seriesStyle(.coordination).color,
      ));
    }
    if (enabledSeries.contains(AnalysisChartSeries.critical) &&
        metrics.criticalIndices.contains(index)) {
      rows.add(('Critical', 'Yes', _seriesStyle(.critical).color));
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Text(
            metrics.moveLabels[index],
            style: const TextStyle(fontWeight: .bold, fontSize: 13, color: Colors.white),
          ),
          if (rows.isNotEmpty) const SizedBox(height: 4),
          for (final (label, value, color) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 0.5),
              child: Row(
                mainAxisSize: .min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: color, shape: .circle),
                  ),
                  const SizedBox(width: 6),
                  Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
                  const SizedBox(width: 8),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 11, fontWeight: .w600, color: Colors.white),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class const _LegacyAcplChart({required final AcplChartParams params}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mainLineColor = Theme.of(context).colorScheme.secondary;
    final brightness = Theme.of(context).brightness;
    final white = Theme.of(context).colorScheme.surfaceContainerHighest;
    final black = Theme.of(context).colorScheme.outline;
    final belowLineColor = brightness == .light ? white : black;
    final aboveLineColor = brightness == .light ? black : white;

    final spots = params.acplChartData
        .mapIndexed((i, e) => FlSpot(i.toDouble(), e.winningChances(Side.white)))
        .toList(growable: false);

    final divisionLines = _buildDivisionLines(context, params.division);

    return Center(
      child: AspectRatio(
        aspectRatio: 3.9,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              void jumpToOffset(Offset offset) {
                if (spots.length < 2) return;
                final index = (offset.dx / constraints.maxWidth * (spots.length - 1)).round().clamp(
                  0,
                  spots.length - 1,
                );
                params.onJumpToNode(index);
              }

              return Semantics(
                label: context.l10n.advantage,
                child: GestureDetector(
                  behavior: .opaque,
                  onTapUp: (details) => jumpToOffset(details.localPosition),
                  onHorizontalDragUpdate: (details) => jumpToOffset(details.localPosition),
                  child: LineChart(
                    LineChartData(
                      lineTouchData: const LineTouchData(enabled: false),
                      minY: -1.0,
                      maxY: 1.0,
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: false,
                          barWidth: 1,
                          color: mainLineColor.withValues(alpha: 0.7),
                          aboveBarData: BarAreaData(
                            show: true,
                            color: aboveLineColor,
                            applyCutOffY: true,
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: belowLineColor,
                            applyCutOffY: true,
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          if (params.isOnMainline)
                            VerticalLine(
                              x: (params.currentNodePly - 1 - params.rootPly).toDouble(),
                              color: mainLineColor,
                              strokeWidth: 1.0,
                            ),
                          ...divisionLines,
                        ],
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(show: false),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

List<VerticalLine> _buildDivisionLines(BuildContext context, Division? division) {
  final divisionLines = <VerticalLine>[];

  VerticalLine phaseVerticalBar(int x, String label) => VerticalLine(
    x: x.toDouble(),
    color: const Color(0xFF707070),
    strokeWidth: 0.5,
    label: VerticalLineLabel(
      style: TextStyle(
        fontSize: 10,
        color: Theme.of(context).textTheme.labelMedium?.color?.withValues(alpha: 0.45),
      ),
      labelResolver: (line) => label,
      padding: const EdgeInsets.only(right: 1),
      alignment: .topRight,
      direction: .vertical,
      show: true,
    ),
  );

  if (division?.middlegame != null) {
    if (division!.middlegame! > 0) {
      divisionLines.add(phaseVerticalBar(0, context.l10n.opening));
      divisionLines.add(phaseVerticalBar(division.middlegame! - 1, context.l10n.middlegame));
    } else {
      divisionLines.add(phaseVerticalBar(0, context.l10n.middlegame));
    }
  }

  if (division?.endgame != null) {
    if (division!.endgame! > 0) {
      divisionLines.add(phaseVerticalBar(division.endgame! - 1, context.l10n.endgame));
    } else {
      divisionLines.add(phaseVerticalBar(0, context.l10n.endgame));
    }
  }

  return divisionLines;
}
