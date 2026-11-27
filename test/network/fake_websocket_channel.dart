import 'dart:async';
import 'dart:convert';
import 'dart:io' show WebSocketStatus;

import 'package:async/src/stream_sink_transformer.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:material_ui/material_ui.dart' show debugPrint;
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Default lag for the fake WebSocket connection.
const kFakeWebSocketConnectionLag = Duration(milliseconds: 5);

/// A [WebSocketChannelFactory] with default connection lag and no server handlers.
const defaultFakeWebSocketChannelFactory = FakeWebSocketChannelFactory(
  createDefaultFakeWebSocketChannel,
);

/// Creates a fake WebSocket channel with default connection lag with the given [socketRoute].
FakeWebSocketChannel createDefaultFakeWebSocketChannel(Uri socketRoute) {
  return FakeWebSocketChannel(socketRoute, connectionLag: kFakeWebSocketConnectionLag);
}

/// A [WebSocketChannelFactory] that creates fake WebSocket channels and exposes a stream of outgoing messages (except ping).
class ListenableFakeWebSocketChannelFactory(
  final FakeWebSocketChannel Function(Uri socketRoute) createFunction,
) implements WebSocketChannelFactory {
  Stream<dynamic> outgoingMessages(Uri socketRoute) {
    return _outcomingController.stream
        .where((message) => message.$1 == socketRoute)
        .map((message) => message.$2);
  }

  final Map<Uri, StreamSubscription<dynamic>> _subscriptions = {};
  final _outcomingController = StreamController<(Uri, dynamic)>.broadcast();

  void dispose() {
    for (final subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();
    _outcomingController.close();
  }

  @override
  Future<WebSocketChannel> create(
    String url, {
    Map<String, String> headers = const {},
    Duration timeout = const Duration(seconds: 1),
  }) {
    final route = Uri(path: Uri.parse(url).path);
    final channel = createFunction(route);

    _subscriptions[route]?.cancel();
    _subscriptions[route] = channel.sentMessagesExceptPing.listen((message) {
      _outcomingController.add((route, message));
    });

    return Future.value(channel);
  }
}

/// A [WebSocketChannelFactory] that creates fake WebSocket channels.
class const FakeWebSocketChannelFactory(
  final FakeWebSocketChannel Function(Uri socketRoute) createFunction,
) implements WebSocketChannelFactory {
  @override
  Future<WebSocketChannel> create(
    String url, {
    Map<String, String> headers = const {},
    Duration timeout = const Duration(seconds: 1),
  }) {
    return Future.value(createFunction(Uri.parse(url)));
  }
}

/// A [WebSocketChannelFactory] that resolves the channel creation after a delay.
///
/// Useful to simulate a connection attempt that is still in flight while the client state changes.
class const DelayedFakeWebSocketChannelFactory(
  final Duration delay,
  final FakeWebSocketChannel Function(Uri socketRoute) createFunction,
) implements WebSocketChannelFactory {
  @override
  Future<WebSocketChannel> create(
    String url, {
    Map<String, String> headers = const {},
    Duration timeout = const Duration(seconds: 1),
  }) {
    return Future.delayed(delay, () => createFunction(Uri.parse(url)));
  }
}

/// The controller for incoming (from server) messages.
final _incomingController = StreamController<(Uri, dynamic)>.broadcast();

/// Simulates incoming messages from the server.
void sendServerSocketMessages(Uri socketRoute, Iterable<dynamic> messages) {
  for (final message in messages) {
    _incomingController.add((socketRoute, message));
  }
}

/// Fake handlers to simulate server socket responses from client requests.
typedef FakeSocketServerHandlers =
    Map<String, Map<String, dynamic> Function(Map<String, dynamic> request)>;

/// A fake implementation of [WebSocketChannel]
///
/// This implementation allows to simulate incoming messages from the server
/// with the global [sendServerSocketMessages] function.
///
/// It also allows to simulate server responses to client requests by setting the
/// [serverHandlers] property.
///
/// By default the server sends a pong response to a ping request, but this
/// behavior can be changed by setting [shouldSendPong] to false.
///
/// It also allows to increase the lag of the connection by setting the
/// [connectionLag] property.
///
/// The [sentMessages] and [sentMessagesExceptPing] streams can be used to
/// verify that the client sends the expected messages.
class FakeWebSocketChannel(
  Uri socketRoute, {

  /// The lag of the connection (duration before pong response) in milliseconds.
  var Duration connectionLag = kFakeWebSocketConnectionLag,
  final FakeSocketServerHandlers serverHandlers = const {},
}) implements WebSocketChannel {
  this
    : assert(socketRoute.path.isNotEmpty, 'Route path must not be empty'),
      assert(connectionLag > Duration.zero, 'Connection lag must be greater than 0') {
    _sink = _FakeWebSocketSink(this, serverHandlers);
  }

  final Uri route = Uri(path: socketRoute.path);

  late final _FakeWebSocketSink _sink;

  Future<void> _close() {
    if (!_streamController.isClosed) {
      _streamController.close();
    }
    return _outcomingController.close();
  }

  /// The stream the client listens to, fed by the global incoming controller.
  ///
  /// It is per channel so that a single connection can be dropped, as [closeFromServer] does.
  late final StreamController<dynamic> _streamController = StreamController<dynamic>.broadcast(
    onListen: () {
      _incomingSubscription = _incomingController.stream
          .where((event) => event.$1 == route)
          .map((event) => event.$2)
          .listen(_streamController.add);
    },
    onCancel: () {
      _incomingSubscription?.cancel();
      _incomingSubscription = null;
    },
  );

  StreamSubscription<dynamic>? _incomingSubscription;

  /// Drops the connection the way a network going away under an open socket does.
  ///
  /// With [error], the stream errors out before it closes; without, it merely closes, as a peer
  /// hanging up would.
  void closeFromServer([Object? error]) {
    if (_streamController.isClosed) return;
    if (error != null) {
      _streamController.addError(error);
    }
    _streamController.close();
  }

  /// Breaks the connection the way dart:io reports it: not with an error, but with a close code,
  /// [WebSocketStatus.abnormalClosure] for a connection gone without a close frame, or
  /// [WebSocketStatus.protocolError] for a socket that failed.
  void breakFromServer([int closeCode = WebSocketStatus.abnormalClosure]) {
    if (_streamController.isClosed) return;
    _serverCloseCode = closeCode;
    _streamController.close();
  }

  int? _serverCloseCode;

  int _pongCount = 0;

  static bool isPing(dynamic data) {
    if (data is! String) {
      return false;
    }
    if (data == 'p') {
      return true;
    }
    final json = jsonDecode(data);
    if (json is Map<String, dynamic>) {
      return json['t'] == 'p';
    }
    return false;
  }

  /// The controller for outgoing (to server) messages.
  final _outcomingController = StreamController<dynamic>.broadcast();

  /// Whether the server should send a pong response to a ping request.
  ///
  /// Can be used to simulate a faulty connection.
  bool shouldSendPong = true;

  /// Makes a write to the sink throw whenever this returns true, as one whose peer is already
  /// gone does.
  ///
  /// The data written is passed in, so that a test can break on one particular message and let
  /// everything else through — including a write the client should not have made.
  bool Function(dynamic data)? failWriteWhen;

  /// How long the channel takes to finish closing.
  ///
  /// A real one is not closed the moment it is asked to be: the client can well be connected again
  /// by the time the old sink is done.
  Duration closeDelay = Duration.zero;

  /// Number of pong response received
  int get pongCount => _pongCount;

  /// The stream of all outgoing messages.
  Stream<dynamic> get sentMessages => _outcomingController.stream;

  /// The stream of all outgoing messages except ping requests.
  Stream<dynamic> get sentMessagesExceptPing =>
      _outcomingController.stream.where((message) => !isPing(message));

  @override
  int? get closeCode => _serverCloseCode ?? (_outcomingController.isClosed ? 1000 : null);

  @override
  String? get closeReason => _outcomingController.isClosed ? 'OK' : null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => Future<void>.value();

  @override
  WebSocketSink get sink => _sink;

  @override
  Stream<dynamic> get stream => _streamController.stream;

  @override
  void pipe(StreamChannel<dynamic> other) {}

  @override
  StreamChannel<S> transform<S>(StreamChannelTransformer<S, dynamic> transformer) {
    // TODO: implement transform
    throw UnimplementedError();
  }

  @override
  StreamChannel<dynamic> transformSink(StreamSinkTransformer<dynamic, dynamic> transformer) {
    // TODO: implement transformSink
    throw UnimplementedError();
  }

  @override
  StreamChannel<dynamic> transformStream(StreamTransformer<dynamic, dynamic> transformer) {
    // TODO: implement transformStream
    throw UnimplementedError();
  }

  @override
  StreamChannel<S> cast<S>() {
    // TODO: implement cast
    throw UnimplementedError();
  }

  @override
  StreamChannel<dynamic> changeSink(StreamSink<dynamic> Function(StreamSink<dynamic> p1) change) {
    // TODO: implement changeSink
    throw UnimplementedError();
  }

  @override
  StreamChannel<dynamic> changeStream(Stream<dynamic> Function(Stream<dynamic> p1) change) {
    // TODO: implement changeStream
    throw UnimplementedError();
  }
}

class _FakeWebSocketSink(
  final FakeWebSocketChannel _channel,
  final FakeSocketServerHandlers _serverHandlers,
) implements WebSocketSink {
  Timer? _pingTimer;
  final Map<String, Timer?> _serverHandlersTimers = {};

  @override
  void add(dynamic data) {
    if (_channel.failWriteWhen?.call(data) == true) {
      throw StateError('Cannot add to a closed sink');
    }
    _channel._outcomingController.add(data);

    // Simulates pong response if connection is not closed
    if (_channel.shouldSendPong && FakeWebSocketChannel.isPing(data)) {
      _pingTimer?.cancel();
      _pingTimer = Timer(_channel.connectionLag, () {
        _sendPong();
      });
    }

    if (!FakeWebSocketChannel.isPing(data) && data is String) {
      try {
        final json = jsonDecode(data);
        if (json is Map<String, dynamic>) {
          final t = json['t'] as String?;
          final serverHandler = _serverHandlers[t];
          if (t != null && serverHandler != null) {
            final response = serverHandler(json);
            _serverHandlersTimers[t]?.cancel();
            _serverHandlersTimers[t] = Timer(_channel.connectionLag, () {
              _incomingController.add((_channel.route, jsonEncode(response)));
            });
          }
        }
      } catch (e) {
        debugPrint('Fake socket server handler error: $e');
      }
    }
  }

  void _sendPong() {
    if (_incomingController.isClosed) {
      return;
    }
    _channel._pongCount++;
    _incomingController.add((_channel.route, '0'));
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<dynamic> addStream(Stream<dynamic> stream) {
    return stream.forEach(add);
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) {
    _pingTimer?.cancel();
    _serverHandlersTimers.forEach((_, timer) {
      timer?.cancel();
    });
    final delay = _channel.closeDelay;
    return delay > Duration.zero ? Future<void>.delayed(delay, _channel._close) : _channel._close();
  }

  @override
  Future<dynamic> get done => _channel._outcomingController.done;
}
