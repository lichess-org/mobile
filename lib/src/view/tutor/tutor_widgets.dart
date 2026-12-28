import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:material_ui/material_ui.dart';

/// Compact KPI tile used across Overview, Phases, and Time tabs.
class const TutorKpiCard({
  required final String label,
  required final String value,
  final String? subtitle,
  final Color? valueColor,
  final IconData? icon,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: textShade(context, Styles.subtitleOpacity)),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: textShade(context, Styles.subtitleOpacity),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: .ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: .w700,
                color: valueColor ?? scheme.onSurface,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: .ellipsis,
                style: TextStyle(fontSize: 11, color: textShade(context, Styles.subtitleOpacity)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Horizontal Win / Draw / Loss stacked bar.
class const TutorWdlBar({
  required final int wins,
  required final int draws,
  required final int losses,
  final double height = 8,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final total = wins + draws + losses;
    if (total == 0) {
      return SizedBox(
        height: height,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            if (wins > 0)
              Expanded(
                flex: wins,
                child: const ColoredBox(color: LichessColors.green),
              ),
            if (draws > 0)
              Expanded(
                flex: draws,
                child: const ColoredBox(color: Colors.grey),
              ),
            if (losses > 0)
              Expanded(
                flex: losses,
                child: const ColoredBox(color: LichessColors.red),
              ),
          ],
        ),
      ),
    );
  }
}

/// Section header used consistently across all 7 Tutor & Insights tabs.
class const TutorSectionTitle({
  required final String title,
  final String? trailing,
  final Widget? trailingWidget,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Styles.sectionTitle)),
          if (trailingWidget != null)
            trailingWidget!
          else if (trailing != null)
            Text(
              trailing!,
              style: TextStyle(fontSize: 12, color: textShade(context, Styles.subtitleOpacity)),
            ),
        ],
      ),
    );
  }
}

/// Lightweight 8×8 chessboard heatmap widget painted with [CustomPaint].
class const TutorSquareHeatmap({
  required final IMap<int, int> counts,
  required final Color heatColor,
  final bool flip = false,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final maxCount = counts.values.fold<int>(0, (m, v) => v > m ? v : m);
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CustomPaint(
          painter: _HeatmapBoardPainter(
            counts: counts,
            maxCount: maxCount,
            heatColor: heatColor,
            flip: flip,
          ),
        ),
      ),
    );
  }
}

class _HeatmapBoardPainter({
  required final IMap<int, int> counts,
  required final int maxCount,
  required final Color heatColor,
  required final bool flip,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 8;
    const lightSq = Color(0xFFF0D9B5);
    const darkSq = Color(0xFFB58863);
    final paint = Paint();

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final rank = flip ? row : 7 - row;
        final file = flip ? 7 - col : col;
        final sqIndex = rank * 8 + file;
        final rect = Rect.fromLTWH(col * cell, row * cell, cell, cell);
        paint.color = (row + col).isEven ? lightSq : darkSq;
        canvas.drawRect(rect, paint);

        final count = counts[sqIndex] ?? 0;
        if (count > 0 && maxCount > 0) {
          final intensity = (count / maxCount).clamp(0.15, 1.0);
          paint.color = heatColor.withValues(alpha: 0.22 + intensity * 0.68);
          canvas.drawRect(rect, paint);

          final tp = TextPainter(
            text: TextSpan(
              text: '$count',
              style: TextStyle(
                fontSize: (cell * 0.30).clamp(8, 12),
                fontWeight: .w700,
                color: intensity > 0.45 ? Colors.white : Colors.black87,
              ),
            ),
            textDirection: .ltr,
          )..layout();
          tp.paint(canvas, Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapBoardPainter oldDelegate) =>
      oldDelegate.counts != counts ||
      oldDelegate.maxCount != maxCount ||
      oldDelegate.heatColor != heatColor ||
      oldDelegate.flip != flip;
}
