import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/network/ok_http_bindings.jni.dart' as bindings;
import 'package:lichess_mobile/src/network/ok_http_web_socket.dart';
import 'package:lichess_mobile/src/network/socket.dart';

OkHttpWebSocketException failure(int kind, {int statusCode = 0}) =>
    OkHttpWebSocketException('connection failed', kind, 'java.io.IOException', statusCode);

void main() {
  group('OkHttpWebSocketException', () {
    test('a connection that could not be attempted is a host failure', () {
      final error = failure(bindings.OkHttpWebSocket.FAILURE_TRANSPORT_UNAVAILABLE);
      expect(error.isTransportUnavailable, isTrue);
      expect(error.isHostFailure, isTrue);
      expect(isSocketHostFailure(error), isTrue);
    });

    test('a failed TLS handshake or cut connection is a host failure', () {
      final error = failure(bindings.OkHttpWebSocket.FAILURE_HOST_UNREACHABLE);
      expect(error.isTransportUnavailable, isFalse);
      expect(error.isHostFailure, isTrue);
      expect(isSocketHostFailure(error), isTrue);
    });

    test('an upgrade the server refused is not a host failure', () {
      final error = failure(bindings.OkHttpWebSocket.FAILURE_OTHER, statusCode: 403);
      expect(error.isTransportUnavailable, isFalse);
      expect(error.isHostFailure, isFalse);
      expect(isSocketHostFailure(error), isFalse);
      expect(error.toString(), contains('HTTP 403'));
    });

    test('a protocol error is not a host failure', () {
      final error = failure(bindings.OkHttpWebSocket.FAILURE_PROTOCOL_ERROR);
      expect(error.isHostFailure, isFalse);
      expect(error.toString(), isNot(contains('HTTP')));
    });
  });
}
