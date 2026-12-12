import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:jni/jni.dart';
import 'package:lichess_mobile/src/network/ok_http_bindings.jni.dart' as bindings;
import 'package:web_socket/web_socket.dart';

/// A WebSocket connection that failed, with what OkHttp gave for it.
///
/// [description] is the exception OkHttp failed with, and [statusCode] the status of the response
/// to the upgrade request, or 0 if there was none.
class OkHttpWebSocketException(
  super.message,
  final int _kind,
  final String description,
  final int statusCode,
) extends WebSocketException {
  /// Whether the connection could not even be attempted, as on a device with no network.
  bool get isTransportUnavailable =>
      _kind == bindings.OkHttpWebSocket.FAILURE_TRANSPORT_UNAVAILABLE;

  /// Whether the host could not be reached: what a host that is down, or blocked on the user's
  /// network, looks like.
  bool get isHostFailure =>
      isTransportUnavailable || _kind == bindings.OkHttpWebSocket.FAILURE_HOST_UNREACHABLE;

  @override
  String toString() =>
      'OkHttpWebSocketException: $message [$description'
      '${statusCode != 0 ? ', HTTP $statusCode' : ''}]';
}

/// A [WebSocket] implemented with [OkHttp][okhttp], through the app's Kotlin `OkHttpWebSocket`
/// (`android/app/src/main/kotlin/org/lichess/mobileV2/network/OkHttpWebSocket.kt`).
///
/// [okhttp]: https://square.github.io/okhttp/
///
/// Unlike `dart:io`, which opens its own sockets, this goes through the Android networking stack,
/// so the connection honours the system proxy settings and the app's network security config.
///
/// All the connections share one `OkHttpClient`, which keeps them in one connection pool.
class OkHttpWebSocket._() implements WebSocket {
  /// How long [close] waits for the peer to answer its close frame before it drops the connection.
  ///
  /// The peer of a connection closed because it stopped answering pings will not answer the close
  /// frame either, and OkHttp would otherwise wait a minute before it drops the connection.
  static const _closeTimeout = Duration(seconds: 5);

  /// Drops the connections a previous isolate left open, the first time it is read.
  ///
  /// The `OkHttpClient` lives as long as the app process, so its connections survive the isolate
  /// that opened them: a hot restart, or an engine destroyed with the activity while the process
  /// stays alive (back on the root screen up to Android 11). They stay open with nobody listening,
  /// until the server drops them.
  static final bool _staleConnectionsCancelled = () {
    bindings.OkHttpWebSocket.cancelAll();
    return true;
  }();

  late final bindings.OkHttpWebSocket _socket;

  late final String _protocol;

  final _events = StreamController<WebSocketEvent>();

  /// Opens a WebSocket connection to [url], sending [headers] with the handshake request.
  ///
  /// Throws a [TimeoutException] if the connection is not open after [timeout], and an
  /// [OkHttpWebSocketException] if it fails.
  static Future<OkHttpWebSocket> connect(
    Uri url, {
    Map<String, String> headers = const {},
    Duration timeout = const Duration(seconds: 10),
  }) {
    if (!url.isScheme('ws') && !url.isScheme('wss')) {
      throw ArgumentError.value(url, 'url', 'only ws: and wss: schemes are supported');
    }

    // Reading it runs the clean-up, once per isolate, before this connection is opened.
    // ignore: unnecessary_statements
    _staleConnectionsCancelled;

    final readyCompleter = Completer<OkHttpWebSocket>();
    final webSocket = OkHttpWebSocket._();
    Timer? timeoutTimer;

    // Every callback is asynchronous: OkHttp calls them from its own threads, which then neither
    // wait for Dart nor can deadlock with a call Dart makes into OkHttp. They still reach Dart in
    // the order they were made.
    //
    // Lag compensation depends on it. OkHttp's reader thread answers the server's ping frames, but
    // only once the callbacks for the frames before them have returned. lila-ws sends a ping frame
    // after each move and records the time to its pong as the player's trusted lag. A synchronous
    // callback would make that pong wait for the Dart UI thread, so UI work would count as lag.
    //
    // In a successful flow, the callbacks are made in this order:
    // onOpen(...)                 // Good connect.
    // onTextMessage(...)          // Messages from the peer.
    // onClosing(...)              // Optional: peer sent a close frame.
    //
    // A failure to connect to the peer only calls onFailure(...), which can also be called at any
    // point after onOpen if the connection breaks.
    final listener = bindings.OkHttpWebSocket$Listener.implement(
      bindings.$OkHttpWebSocket$Listener(
        onOpen: (protocol) {
          // OkHttp opens a connection once at most.
          webSocket._protocol = protocol?.toDartString(releaseOriginal: true) ?? '';
          if (readyCompleter.isCompleted) return;
          timeoutTimer?.cancel();
          readyCompleter.complete(webSocket);
        },
        onOpen$async: true,
        onTextMessage: (text) {
          webSocket._addEvent(TextDataReceived(text.toDartString(releaseOriginal: true)));
        },
        onTextMessage$async: true,
        onBinaryMessage: (bytes) {
          final data = Uint8List.fromList(bytes.getRange(0, bytes.length));
          bytes.release();
          webSocket._addEvent(BinaryDataReceived(data));
        },
        onBinaryMessage$async: true,
        onClosing: (code, reason) {
          webSocket._connectionClosed(code, reason.toDartString(releaseOriginal: true));
        },
        onClosing$async: true,
        onFailure: (kind, description, statusCode) {
          final descriptionString = description.toDartString(releaseOriginal: true);
          if (!readyCompleter.isCompleted) {
            timeoutTimer?.cancel();
            readyCompleter.completeError(
              OkHttpWebSocketException('connection failed', kind, descriptionString, statusCode),
            );
          } else {
            webSocket._connectionClosed(
              kind == bindings.OkHttpWebSocket.FAILURE_PROTOCOL_ERROR ? 1002 : 1006,
              descriptionString,
            );
          }
        },
        onFailure$async: true,
      ),
    );

    using((arena) {
      webSocket._socket = bindings.OkHttpWebSocket.connect(
        url.toString().toJString()..releasedBy(arena),
        {
          for (final MapEntry(:key, :value) in headers.entries)
            key.toJString()..releasedBy(arena): value.toJString()..releasedBy(arena),
        }.toJMap()..releasedBy(arena),
        listener..releasedBy(arena),
      );
    });

    // Cancelling the connection makes sure one that opens late does not stay open with nobody
    // listening.
    timeoutTimer = Timer(timeout, () {
      if (readyCompleter.isCompleted) return;
      readyCompleter.completeError(
        TimeoutException('WebSocket connection to $url timed out', timeout),
      );
      // Nobody will listen to this socket: the events of the cancel are dropped.
      unawaited(webSocket._events.close());
      webSocket._socket.cancel();
    });

    return readyCompleter.future;
  }

  void _addEvent(WebSocketEvent event) {
    if (_events.isClosed) return;
    _events.add(event);
  }

  void _connectionClosed(int? closeCode, String reason) {
    if (_events.isClosed) return;
    _events
      ..add(CloseReceived(closeCode, reason))
      ..close();
  }

  @override
  void sendBytes(Uint8List b) {
    if (_events.isClosed) {
      throw WebSocketConnectionClosed();
    }
    final bytes = JByteArray.of(b);
    _socket.sendBytes(bytes);
    bytes.release();
  }

  @override
  void sendText(String s) {
    if (_events.isClosed) {
      throw WebSocketConnectionClosed();
    }
    final text = s.toJString();
    // False when OkHttp already knows the connection is ending: the message is dropped, as with
    // dart:io, and onClosing or onFailure follows. There is nobody to tell anyway, since
    // `AdapterWebSocketChannel` sends from a stream listener; messages that must arrive are acked
    // and sent again on the next connection.
    _socket.sendText(text);
    text.release();
  }

  /// Closes the connection, with a normal closure (1000) close frame when [code] is not given.
  @override
  Future<void> close([int? code, String? reason]) async {
    if (_events.isClosed) {
      throw WebSocketConnectionClosed();
    }
    if (code != null && code != 1000 && !(code >= 3000 && code <= 4999)) {
      throw ArgumentError('Invalid argument: $code, close code must be 1000 or in 3000-4999');
    }
    if (utf8.encode(reason ?? '').length > 123) {
      throw ArgumentError.value(reason, 'reason', 'must be <= 123 bytes when encoded as UTF-8');
    }

    unawaited(_events.close());
    final reasonString = reason?.toJString();
    _socket.close(code ?? 1000, reasonString);
    reasonString?.release();
    // A no-op once the peer has answered and the connection is closed.
    Timer(_closeTimeout, _socket.cancel);
  }

  @override
  Stream<WebSocketEvent> get events => _events.stream;

  @override
  String get protocol => _protocol;
}
