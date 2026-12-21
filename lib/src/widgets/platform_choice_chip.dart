import 'package:lichess_mobile/src/widgets/platform.dart' show useLiquidGlass;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassToggle;
import 'package:material_ui/material_ui.dart';

/// A chip that can be selected: a Material [ChoiceChip] (or [FilterChip] when [multiple]) on
/// Android, a pill on iOS.
///
/// The iOS pill is a [GlassToggle], liquid glass in an app bar ([inAppBar]), as a control floating
/// on its own layer. Anywhere else, and always before iOS 26 ([useLiquidGlass]), it is the same
/// pill, flat, on the control fill, like the iOS controls in content. Its selected state is a light
/// primary tint with a primary label (the package default, a filled primary pill, is too loud).
class const PlatformChoiceChip({
  required final Widget label,
  required final bool selected,

  /// Called with the new selection state when the chip is tapped; the chip is disabled when null.
  required final ValueChanged<bool>? onSelected,

  /// Whether several chips of a group can be selected at once (a [FilterChip] on Android).
  final bool multiple = false,

  /// Whether the Material chip shows a checkmark when selected. The glass chip never does.
  final bool showCheckmark = true,
  final String? tooltip,

  /// Whether the chip is a control of an app bar, which makes it glass on iOS.
  final bool inAppBar = false,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform != TargetPlatform.iOS) {
      return multiple
          ? FilterChip(
              label: label,
              selected: selected,
              onSelected: onSelected,
              showCheckmark: showCheckmark,
              tooltip: tooltip,
            )
          : ChoiceChip(
              label: label,
              selected: selected,
              onSelected: onSelected,
              showCheckmark: showCheckmark,
              tooltip: tooltip,
            );
    }

    final colorScheme = ColorScheme.of(context);
    final glass = useLiquidGlass(context) && inAppBar;
    final chip = GlassToggle.button(
      value: selected,
      onChanged: onSelected,
      // A choice chip is one option of a set, read as a radio button; a filter chip as a switch.
      semanticsInMutuallyExclusiveGroup: !multiple,
      surfaceStyle: glass ? .glass : .solid,
      // In an app bar there is no parent glass layer to share.
      useOwnLayer: glass,
      quality: glass ? .standard : null,
      activeColor: colorScheme.primary.withValues(alpha: 0.18),
      activeForegroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onSurface,
      // The toggle gives the child its foreground color, and its own text style to a label only.
      child: DefaultTextStyle.merge(
        style: TextStyle(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
        child: label,
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip, child: chip) : chip;
  }
}
