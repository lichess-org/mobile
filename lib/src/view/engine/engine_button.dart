import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/external_engine_repository.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/settings/engine_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/popover.dart';
import 'package:material_ui/material_ui.dart';

/// A button to toggle engine evaluation and show engine depth.
///
/// The chip is in the accent color when the engine is enabled, and filled while it is computing.
class const EngineButton({
  required final EngineEvaluationFilters filters,
  final VoidCallback? onTap,
  final ClientEval? savedEval,
  final VoidCallback? goDeeper,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(engineEvaluationPreferencesProvider);
    final (:engine, :engineSpec, eval: localEval, :isComputing, currentWork: _) = ref.watch(
      engineEvaluationProvider(filters),
    );
    final chosenExternalEngine = ref.watch(chosenExternalEngineProvider(filters.context));
    final eval = pickBestClientEval(localEval: localEval, savedEval: savedEval);

    final colorScheme = ColorScheme.of(context);
    final textColor = prefs.isEnabled
        ? colorScheme.primary
        : IconTheme.of(context).color ?? TextTheme.of(context).bodyMedium!.color!;
    final isFilled = prefs.isEnabled && isComputing;
    final chipContentColor = isFilled ? colorScheme.onPrimary : textColor;

    final loadingIndicator = SpinKitFadingFour(color: chipContentColor, size: 10);

    const microChipSize = 28.0;
    final iconTextStyle = TextStyle(
      color: chipContentColor,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: FontWeight.w600,
      fontSize: 11,
    );

    final badge = !prefs.isEnabled
        ? null
        : engineSpec is ExternalEngineSpec
        ? 'EXT'
        : eval is CloudEval
        ? 'CLOUD'
        : null;

    final chip = Badge(
      offset: const Offset(4, -7),
      backgroundColor: ColorScheme.of(context).tertiaryContainer,
      textColor: ColorScheme.of(context).onTertiaryContainer,
      label: badge != null ? Text(badge) : null,
      textStyle: const TextStyle(fontSize: 8),
      isLabelVisible: badge != null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<Color?>(
            curve: Curves.easeInOut,
            tween: ColorTween(end: textColor),
            duration: const Duration(milliseconds: 300),
            builder: (BuildContext context, Color? color, Widget? _) {
              return TweenAnimationBuilder<double>(
                curve: Curves.easeInOut,
                tween: Tween(end: isFilled ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 300),
                builder: (BuildContext context, double fill, Widget? _) {
                  return CustomPaint(
                    size: const Size(microChipSize, microChipSize),
                    painter: MicroChipPainter(color ?? textColor, fill: fill),
                  );
                },
              );
            },
          ),
          SizedBox(
            width: microChipSize,
            height: microChipSize,
            child: RepaintBoundary(
              child: Center(
                child: prefs.isEnabled
                    ? eval is CloudEval
                          ? Text('${math.min(99, eval.depth)}', style: iconTextStyle)
                          : switch (engine) {
                              // No engine has been asked for yet.
                              null => Text('-', style: iconTextStyle),
                              AsyncError() => Text('!', style: iconTextStyle),
                              AsyncValue(isLoading: true) => loadingIndicator,
                              _ =>
                                eval?.depth != null
                                    ? Text('${math.min(99, eval!.depth)}', style: iconTextStyle)
                                    : loadingIndicator,
                            }
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );

    final engineLabel =
        engineShortLabel(engine?.value, spec: engineSpec) ??
        chosenExternalEngine?.shortName ??
        prefs.enginePref.shortLabel;
    final engineLabelStyle = TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: textColor);

    return PlatformPopover(
      width: 250,
      direction: PopoverDirection.top,
      // The engine details are content, hard to read on glass over the board.
      opaque: true,
      closableBodyBuilder: (_, close) => _EnginePopup(
        goDeeper: goDeeper,
        filters: filters,
        savedEval: savedEval,
        onOpenEngineSettings: () {
          close();
          Navigator.of(context).push(EngineSettingsScreen.buildRoute());
        },
      ),
      triggerBuilder: (context, showPopover) => BottomBar.isGlass(context)
          // A capsule is too short for the label below the chip.
          ? BottomBarGlassButton(
              semanticsLabel: context.l10n.toggleLocalEvaluation,
              onTap: onTap,
              onLongPress: showPopover,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6.0,
                children: [
                  chip,
                  // The net size goes on its own line, to keep the capsule narrow.
                  Text(
                    engineLabel.replaceFirst(' $lightNetSizeMB', '\n$lightNetSizeMB'),
                    style: engineLabelStyle.copyWith(height: 1.1),
                  ),
                ],
              ),
            )
          : Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                SemanticIconButton(
                  semanticsLabel: context.l10n.toggleLocalEvaluation,
                  onPressed: onTap,
                  onLongPress: showPopover,
                  icon: chip,
                ),
                Positioned(bottom: -6, child: Text(engineLabel, style: engineLabelStyle)),
              ],
            ),
    );
  }
}

/// Toggle button for engine evaluation with a guard against concurrent toggles.
///
/// Encapsulates the [Builder]+[FutureBuilder] pattern that disables the button while a
/// toggle request is in flight. Callers differ only in how they compute [filters],
/// [savedEval], [isEnabled], [onToggle] and [onGoDeeper].
class const EngineToggleButton({
  required final EngineEvaluationFilters filters,
  final ClientEval? savedEval,
  final bool isEnabled = true,
  required final Future<void> Function() onToggle,
  required final VoidCallback onGoDeeper,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        Future<void>? toggleFuture;
        return FutureBuilder(
          future: toggleFuture,
          builder: (context, snapshot) {
            return EngineButton(
              filters: filters,
              savedEval: savedEval,
              onTap: isEnabled && snapshot.connectionState != ConnectionState.waiting
                  ? () async {
                      toggleFuture = onToggle();
                      try {
                        await toggleFuture;
                      } finally {
                        toggleFuture = null;
                      }
                    }
                  : null,
              goDeeper: onGoDeeper,
            );
          },
        );
      },
    );
  }
}

/// Paints a micro chip, whose core is filled with [color] in proportion to [fill], from 0 (outlined)
/// to 1 (filled).
class const MicroChipPainter(final Color color, {final double fill = 0.0}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pinLength = 3.5;
    const pinRadius = Radius.circular(1);
    const innerRimWidth = 1.0;
    const outerRimWidth = 1.5;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final outerStrokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerRimWidth;

    final innerStrokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerRimWidth;

    final innerSquareSize = size.width - pinLength - innerRimWidth - outerRimWidth;

    final innerSquarePath = Path()
      ..addRRect(
        RRect.fromLTRBR(
          pinLength + innerRimWidth + outerRimWidth,
          pinLength + innerRimWidth + outerRimWidth,
          innerSquareSize,
          innerSquareSize,
          const Radius.circular(2),
        ),
      );

    final outerRimPath = Path()
      ..addRRect(
        RRect.fromLTRBR(
          pinLength,
          pinLength,
          size.width - pinLength,
          size.height - pinLength,
          const Radius.circular(4),
        ),
      );

    final pinsPath = Path();
    final chipSide = size.width - pinLength * 2;
    final pinsMargin = (chipSide - chipSide * 0.6) / 2;
    final pinWidth = chipSide / 10;
    final pinSpacing = (chipSide - (pinsMargin * 2) - 3 * pinWidth) / 2;
    // draw left pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            0,
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            pinLength,
            pinWidth,
          ),
          topLeft: pinRadius,
          bottomLeft: pinRadius,
        ),
      );
    }
    // draw right pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            size.width - pinLength,
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            pinLength,
            pinWidth,
          ),
          topRight: pinRadius,
          bottomRight: pinRadius,
        ),
      );
    }
    // draw top pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            0,
            pinWidth,
            pinLength,
          ),
          topLeft: pinRadius,
          topRight: pinRadius,
        ),
      );
    }
    // draw bottom pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            size.height - pinLength,
            pinWidth,
            pinLength,
          ),
          bottomLeft: pinRadius,
          bottomRight: pinRadius,
        ),
      );
    }

    canvas.drawPath(outerRimPath, outerStrokePaint);
    canvas.drawPath(pinsPath, fillPaint);
    if (fill > 0) {
      canvas.drawPath(
        innerSquarePath,
        Paint()
          ..color = color.withValues(alpha: color.a * fill)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(innerSquarePath, innerStrokePaint);
  }

  @override
  bool shouldRepaint(covariant MicroChipPainter oldDelegate) =>
      color != oldDelegate.color || fill != oldDelegate.fill;
}

class const _EnginePopup({
  final VoidCallback? goDeeper,
  required final EngineEvaluationFilters filters,
  final ClientEval? savedEval,
  required final VoidCallback onOpenEngineSettings,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:engine, :engineSpec, currentWork: work, eval: localEval, :isComputing) = ref.watch(
      engineEvaluationProvider(filters),
    );
    final prefs = ref.watch(engineEvaluationPreferencesProvider);
    final bool canGoDeeper =
        goDeeper != null && !isComputing && (work == null || work.isDeeper != true);

    final currentEval = pickBestClientEval(localEval: localEval, savedEval: savedEval);

    final externalEngine = switch (engineSpec) {
      ExternalEngineSpec(:final engine) => engine,
      null => ref.watch(chosenExternalEngineProvider(filters.context)),
      _ => null,
    };

    final Widget mainTile;
    if (currentEval is CloudEval) {
      mainTile = ListTile(
        contentPadding: const EdgeInsets.only(left: 16.0),
        title: Text(context.l10n.cloudAnalysis),
        subtitle: Text(context.l10n.depthX('${currentEval.depth}')),
        trailing: canGoDeeper
            ? IconButton(
                icon: const Icon(Icons.add_circle_outlined),
                onPressed: goDeeper,
                tooltip: context.l10n.goDeeper,
              )
            : null,
      );
    } else {
      final knps = isComputing ? ', ${localEval?.knps.round()}kn/s' : '';
      final displayName =
          externalEngine?.name ?? engineDisplayName(engine?.value, spec: engineSpec);
      mainTile = ListTile(
        contentPadding: const EdgeInsets.only(left: 16.0),
        leading: externalEngine != null
            ? const Icon(Icons.computer, size: 44)
            : Image.asset('assets/images/stockfish/icon.webp', width: 44, height: 44),
        title: Text(displayName),
        subtitle: currentEval != null
            ? Text(context.l10n.depthX('${currentEval.depth}$knps'))
            : null,
        trailing: canGoDeeper
            ? IconButton(
                icon: const Icon(Icons.add_circle_outlined),
                onPressed: goDeeper,
                tooltip: context.l10n.goDeeper,
              )
            : null,
      );
    }

    final shortcutLabel = externalEngine == null && prefs.enginePref == .sfLight
        ? 'Switch / Download SF 19 ($latestNetSizeMB)'
        : 'Engine settings';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mainTile,
        const Divider(height: 1),
        ListTile(
          dense: true,
          leading: Icon(
            externalEngine == null && prefs.enginePref == .sfLight ? Icons.download : Icons.tune,
            size: 20,
          ),
          title: Text(shortcutLabel),
          onTap: onOpenEngineSettings,
        ),
      ],
    );
  }
}
