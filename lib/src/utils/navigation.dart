import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/widgets/background.dart';
import 'package:material_ui/material_ui.dart';

/// A page route that always builds the same screen widget.
///
/// This is useful to inspect new screens being pushed to the Navigator in tests.
abstract class ScreenRoute<T extends Object?>() extends PageRoute<T> {
  /// The widget that this page route always builds.
  Widget get screen;
}

/// A [MaterialPageRoute] that always builds the same screen widget.
///
/// This route wraps the [screen] with a [FullScreenBackground] to ensure that the background
/// is always filled with the configured app's background color or image, and with a
/// [TabRoutePage] to lay it out for the tab bar when it is pushed in a tab navigator.
class MaterialScreenRoute<T extends Object?>({
  @override required final Widget screen,
  super.settings,
  super.maintainState,
  super.fullscreenDialog,
  super.allowSnapshotting,
  final Duration? overrideTransitionDuration,
}) extends MaterialPageRoute<T> implements ScreenRoute<T> {
  this
    : super(
        builder: (_) => TabRoutePage(child: FullScreenBackground(child: screen)),
      );

  @override
  Duration get transitionDuration => overrideTransitionDuration ?? super.transitionDuration;

  // A route in a nested navigator stays current when its navigator is hidden: when a route is
  // pushed over the whole navigator (e.g. a dialog on the root navigator), or when the navigator is
  // in an inactive tab. Every current route claims the predictive back gesture and is popped when
  // it commits, so a hidden one must not claim it.
  @override
  bool get popGestureEnabled {
    if (!super.popGestureEnabled) return false;
    final navigatorContext = navigator?.context;
    if (navigatorContext == null) return true;
    // Inactive tabs are wrapped in a disabled TickerMode. This lookup does not subscribe.
    if (!TickerMode.getValuesNotifier(navigatorContext).value.enabled) return false;
    // This lookup subscribes the navigator, which rebuilds when the route above it gains or loses
    // its top spot: cheap, as its overlay keeps its entries.
    return ModalRoute.isCurrentOf(navigatorContext) ?? true;
  }
}

/// Whether another route covers the whole navigator of [context].
///
/// A route in a tab navigator stays current when a route is pushed on the root navigator, e.g. from
/// a notification: [ModalRoute.isCurrentOf] alone doesn't tell that it is covered.
bool isNavigatorCovered(BuildContext context) =>
    ModalRoute.isCurrentOf(Navigator.of(context).context) == false;

/// Builds a new route for the [screen].
///
/// This route wraps the [screen] with a [FullScreenBackground] to ensure that the background
/// is always filled with the configured app's background color or image.
Route<T> buildScreenRoute<T>({
  required Widget screen,
  bool fullscreenDialog = false,
  RouteSettings? settings,
  Duration? transitionDuration,
}) {
  return MaterialScreenRoute<T>(
    screen: screen,
    fullscreenDialog: fullscreenDialog,
    settings: settings,
    overrideTransitionDuration: transitionDuration,
  );
}
