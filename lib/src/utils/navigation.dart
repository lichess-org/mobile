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

/// Tells the screens of a nested navigator (e.g. of a tab) when a route covers the whole navigator.
///
/// A route in a nested navigator stays current when a route is pushed on the root navigator, e.g.
/// from a notification: [ModalRoute.isCurrentOf] alone doesn't tell that it is covered.
class const NavigatorCoverage({
  /// The nested navigator, or an ancestor of it.
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  /// Whether a route covers the navigator of [context]. The [context] is notified when it changes.
  static bool isCoveredOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NavigatorCoverageScope>()?.isCovered ?? false;

  @override
  Widget build(BuildContext context) =>
      _NavigatorCoverageScope(isCovered: ModalRoute.isCurrentOf(context) == false, child: child);
}

class const _NavigatorCoverageScope({required final bool isCovered, required super.child})
    extends InheritedWidget {
  @override
  bool updateShouldNotify(_NavigatorCoverageScope oldWidget) => isCovered != oldWidget.isCovered;
}

/// Tells the state of a screen when its route is the top one of the app again.
///
/// This completes a `FocusDetector`: with a back gesture, or when a sheet is closed, the screen is
/// already visible when its route becomes the top one.
mixin TopRouteStateMixin<T extends StatefulWidget> on State<T> {
  bool _isUncovered = true;

  /// Whether the screen is in the active tab, with no route above it in any navigator.
  bool get isTopRoute =>
      mounted &&
      ModalRoute.isCurrentOf(context) == true &&
      !NavigatorCoverage.isCoveredOf(context) &&
      // Inactive tabs are wrapped in a disabled TickerMode. This lookup does not subscribe.
      TickerMode.getValuesNotifier(context).value.enabled;

  /// Called after the frame where the routes above the screen are gone.
  void onTopRouteRegained();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Other dependencies may change while the screen is hidden: only react to the routes.
    final wasUncovered = _isUncovered;
    _isUncovered =
        ModalRoute.isCurrentOf(context) != false && !NavigatorCoverage.isCoveredOf(context);
    if (_isUncovered && !wasUncovered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isTopRoute) onTopRouteRegained();
      });
    }
  }
}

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
