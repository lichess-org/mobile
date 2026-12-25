import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/server_status.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:logging/logging.dart';

final _logger = Logger('Connectivity');

const kConnectivityThrottleDelay = Duration(seconds: 5);

/// A provider that exposes a [Connectivity] instance.
final connectivityPluginProvider = Provider<Connectivity>((Ref _) => Connectivity());

/// Whether the device has a network connection.
///
/// This is the synchronous, optimistic view of [connectivityChangesProvider]: while the check is
/// still running the device is assumed to be online, as the check makes network requests and is
/// therefore not instant.
///
/// Use this to gate anything that merely needs a connection. Watch [connectivityChangesProvider]
/// directly in the rare places that must not be optimistic, and [lichessConnectionStatusProvider]
/// where a lichess outage has to be shown.
final isDeviceOnlineProvider = Provider.autoDispose<bool>((ref) {
  return ref.watch(connectivityChangesProvider.select(isDeviceOnlineIn));
}, name: 'IsDeviceOnlineProvider');

/// [isDeviceOnlineProvider]'s view of a connectivity status.
///
/// Exposed so that the few places reading [connectivityChangesProvider] directly can tell online
/// from offline the same way, error states included.
bool isDeviceOnlineIn(AsyncValue<ConnectivityStatus> status) => switch (status) {
  // A check that failed does mean we could not reach anything.
  AsyncValue(hasError: true) => false,
  // The last known answer, whether it comes from a settled check or from a re-run that has not
  // completed yet.
  AsyncValue(:final value?) => value.isOnline,
  _ => true,
};

/// Represents the connection state of the app with respect to the lichess server.
enum LichessConnectionStatus() {
  /// The device is online and the lichess server is reachable.
  online,

  /// The device has no network connection.
  networkDown,

  /// The device is online but the lichess server is undergoing planned maintenance.
  serverMaintenance,

  /// The device is online but the lichess server is unreachable.
  serverDown;

  /// Whether the lichess server is unavailable, be it for maintenance or an outage.
  ///
  /// The device itself is online in both cases, so offline features keep working.
  bool get isServerUnavailable => this == .serverMaintenance || this == .serverDown;
}

/// A provider that exposes the current [LichessConnectionStatus].
///
/// Reserve this for the tabs that show a [ServerOutageDisplay]: it is the only place where a
/// lichess outage should change the UI. Elsewhere, gate on [isDeviceOnlineProvider] instead — a
/// disabled link does not explain itself, so it is better to let the user follow it and see the
/// error than to grey it out because the server happens to be down.
///
/// Beware too that other lichess services, such as the opening explorer or the tablebase, run on
/// their own servers and may well be reachable while the main server is down.
final lichessConnectionStatusProvider = Provider.autoDispose<LichessConnectionStatus>((ref) {
  if (!ref.watch(isDeviceOnlineProvider)) return LichessConnectionStatus.networkDown;
  return switch (ref.watch(serverStatusProvider)) {
    ServerStatus.up => LichessConnectionStatus.online,
    ServerStatus.maintenance => LichessConnectionStatus.serverMaintenance,
    ServerStatus.down => LichessConnectionStatus.serverDown,
  };
}, name: 'LichessConnectionStatusProvider');

/// This provider is used to check the device's connectivity status, reacting to changes in
/// connectivity and app lifecycle events.
///
/// **Note**: to simply check whether the device is online, use [isDeviceOnlineProvider] instead.
/// Watch this one only when the status being unknown has to be handled explicitly, rather than
/// assumed to be online.
///
/// - Uses the [Connectivity] plugin to listen to connectivity changes
/// - Uses [AppLifecycleListener] to check connectivity on app resume
final connectivityChangesProvider =
    AsyncNotifierProvider<ConnectivityChangesNotifier, ConnectivityStatus>(
      ConnectivityChangesNotifier.new,
      name: 'ConnectivityChangesProvider',
    );

class ConnectivityChangesNotifier() extends AsyncNotifier<ConnectivityStatus> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  AppLifecycleListener? _appLifecycleListener;

  // Trailing: the plugin reports each change once, so a call dropped here is a signal lost for
  // good — nothing would ask for the check again, and the status would stay as it was until the
  // next change.
  final _connectivityChangesThrottler = Throttler(kConnectivityThrottleDelay, trailing: true);

  final _httpResponseThrottler = Throttler(kConnectivityThrottleDelay);

  /// Claimed by every check that starts and every write that decides whether the device is online.
  int _onlineStatusRevision = 0;

  Client get _sessionlessClient => ref.read(sessionlessClientProvider);
  Connectivity get _connectivity => ref.read(connectivityPluginProvider);

  /// The status the app is showing, or null while the first check has yet to settle anything.
  ///
  /// A check that failed settles the question too: [isDeviceOnlineProvider] reads an error as
  /// offline — nothing could be reached — so a later check has an offline status to compare with,
  /// like any other.
  ConnectivityStatus? get _settledStatus => switch (state) {
    AsyncValue(hasError: true) => (isOnline: false, appState: state.value?.appState),
    AsyncValue(:final value?) => value,
    _ => null,
  };

  /// Claims the newest revision, outdating everything that is already running.
  int _claimRevision() => ++_onlineStatusRevision;

  /// Writes a status, and marks every check that is already running as outdated.
  void _setOnlineStatus(bool isOnline) {
    _claimRevision();
    state = AsyncValue.data((isOnline: isOnline, appState: state.value?.appState));
  }

  /// Whether a check that started at [revision] may still commit its result.
  bool _isCurrent(int revision) {
    if (!ref.mounted) return false;
    if (revision != _onlineStatusRevision) {
      return false;
    }
    return true;
  }

  @override
  Future<ConnectivityStatus> build() async {
    ref.onDispose(() {
      _connectivitySubscription?.cancel();
      _appLifecycleListener?.dispose();
      _connectivityChangesThrottler.cancel();
      _httpResponseThrottler.cancel();
    });

    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((result) {
      _connectivityChangesThrottler(() => _onConnectivityChange(result));
    });

    final AppLifecycleState? appState = WidgetsBinding.instance.lifecycleState;

    _appLifecycleListener = AppLifecycleListener(onStateChange: _onAppLifecycleChange);

    return await _getConnectivityStatus(await _connectivity.checkConnectivity(), appState);
  }

  Future<void> _onAppLifecycleChange(AppLifecycleState appState) async {
    if (appState == AppLifecycleState.resumed) {
      // Give the lichess server the benefit of the doubt again whenever the user comes back to
      // the app: see [ServerStatusNotifier.onAppResumed].
      ref.read(serverStatusProvider.notifier).onAppResumed();
    }

    final settled = _settledStatus;
    if (settled == null) {
      return;
    }

    // The lifecycle state is known right away, whatever the check that follows finds. It says
    // nothing about connectivity, so it does not outdate a check that is already running.
    state = AsyncValue.data((isOnline: settled.isOnline, appState: appState));

    if (appState != AppLifecycleState.resumed) {
      return;
    }

    final List<ConnectivityResult> result;
    try {
      result = await _connectivity.checkConnectivity();
    } catch (e, s) {
      // A check that could not run says nothing about the network, and here — unlike in [build] —
      // there is already a settled status to fall back on: it is left as it is, rather than turned
      // into an error something else would have to undo.
      _logger.warning('Connectivity check on app resume failed', e, s);
      return;
    }

    // Claimed only now that there is a check to run: one that never got off the ground would
    // otherwise outdate a probe already in flight, whose answer would then be dropped with nothing
    // written in its place.
    final revision = _claimRevision();
    final newConn = await _getConnectivityStatus(result, appState);

    if (!_isCurrent(revision)) return;

    // The app may have been backgrounded again while the check ran, so the lifecycle state is read
    // again rather than taken from the check.
    _setOnlineStatus(newConn.isOnline);
  }

  /// Runs the online check on a connectivity change, and updates the status if it disagrees.
  Future<void> _onConnectivityChange(List<ConnectivityResult> result) async {
    final settled = _settledStatus;
    if (settled == null) {
      return;
    }

    final revision = _claimRevision();
    final wasOnline = settled.isOnline;
    final newIsOnline = await isOnline(_sessionlessClient);

    if (!_isCurrent(revision)) return;

    // A check that confirms the status has nothing to write: the checks it overtook were already
    // outdated by the revision it claimed on its way in.
    if (newIsOnline != wasOnline) {
      _logger.info('Connectivity status: connectivity changed: $result, isOnline: $newIsOnline');
      _setOnlineStatus(newIsOnline);
    }
  }

  /// Called by the http clients for every response they receive, [url] being the request's.
  void onHttpResponse(Uri? url) {
    if (internetCheckUris.contains(url)) return;
    if (_settledStatus?.isOnline != false) return;
    _httpResponseThrottler(_onHttpResponse);
  }

  Future<void> _onHttpResponse() async {
    final revision = _onlineStatusRevision;
    // A response is a strong hint that the network is back, but not a proof: it may come from the
    // http cache.
    final newIsOnline = await isOnline(_sessionlessClient);

    if (!_isCurrent(revision)) return;

    if (newIsOnline) {
      _logger.info('Connectivity status: http response received, isOnline: true');
      _setOnlineStatus(true);
    }
  }

  Future<ConnectivityStatus> _getConnectivityStatus(
    List<ConnectivityResult> result,
    AppLifecycleState? appState,
  ) async {
    final status = (isOnline: await isOnline(_sessionlessClient), appState: appState);
    _logger.info('Connectivity status: $result, isOnline: ${status.isOnline}');
    return status;
  }
}

typedef ConnectivityStatus = ({bool isOnline, AppLifecycleState? appState});

/// The URIs [isOnline] probes.
@visibleForTesting
final internetCheckUris = List<Uri>.unmodifiable([
  if (!kIsFdroidBuild) Uri.parse('https://www.gstatic.com/generate_204'),
  Uri.parse('$kLichessCDNHost/assets/logo/lichess-favicon-32.png'),
]);

/// Checks if the device is online by making a HEAD request to a list of URIs.
///
/// The requests are marked with [kQuietRequestHeader]: they are expected to fail whenever the
/// device is offline, which is exactly when this check matters, so their failures are not worth a
/// warning in the logs.
///
/// The [timeout] is the window in which the device gets to prove it is online: the URIs are hit in
/// parallel and the first answer wins, so a timeout is only ever reached when every one of them
/// hangs — an interface that is up but leads nowhere. A device with no interface at all fails
/// immediately, so the timeout is never reached.
/// Five seconds is generous for a HEAD request to a CDN: Android's own captive portal detection
/// decides on its parallel probes after three (`PROBE_TIMEOUT_MS` in `NetworkMonitor`).
Future<bool> isOnline(Client client, {Duration timeout = const Duration(seconds: 5)}) {
  final completer = Completer<bool>();
  try {
    int remaining = internetCheckUris.length;
    final futures = internetCheckUris.map(
      (uri) => client
          .head(uri, headers: const {kQuietRequestHeader: '1'})
          .timeout(timeout)
          .then((response) => true, onError: (_) => false),
    );
    for (final future in futures) {
      future.then((value) {
        remaining--;
        if (!completer.isCompleted) {
          if (value == true) {
            completer.complete(true);
          } else if (remaining == 0) {
            completer.complete(false);
          }
        }
      });
    }
  } catch (_) {
    completer.complete(false);
  }
  return completer.future;
}
