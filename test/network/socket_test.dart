import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderOrFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../binding.dart';
import '../test_container.dart';
import '../utils/fake_connectivity.dart';
import 'fake_http_client_factory.dart';
import 'fake_websocket_channel.dart';

final defaultSocketUri = Uri(path: kDefaultSocketRoute);

SocketClient makeTestSocketClient({
  WebSocketChannelFactory fakeChannelFactory = defaultFakeWebSocketChannelFactory,
  int? version,
  VoidCallback? onEventGapFailure,
  String Function()? resolveHost,
  void Function(String host)? onHostFailure,
}) {
  final client = SocketClient(
    defaultSocketUri,
    version: version,
    channelFactory: fakeChannelFactory,
    onEventGapFailure: onEventGapFailure,
    resolveHost: resolveHost ?? () => 'socket.test',
    onHostFailure: onHostFailure,
    getSession: () => null,
    sri: 'testSri',
    packageInfo: PackageInfo(
      appName: 'lichess_mobile_test',
      version: 'test',
      buildNumber: '0.0.0',
      packageName: 'lichess_mobile_test',
    ),
    deviceInfo: BaseDeviceInfo({
      'name': 'test',
      'model': 'test',
      'manufacturer': 'test',
      'systemName': 'test',
      'systemVersion': 'test',
      'identifierForVendor': 'test',
      'isPhysicalDevice': true,
    }),
    pingDelay: const Duration(milliseconds: 50),
    pingMaxLag: const Duration(milliseconds: 200),
    autoReconnectDelay: const Duration(milliseconds: 100),
    reconnectGracePeriod: const Duration(seconds: 1),
    resendAckDelay: const Duration(milliseconds: 100),
  );

  return client;
}

void main() {
  TestLichessBinding.ensureInitialized();

  group('lichessWSUri', () {
    test('builds a secure URI for a host without a port', () {
      expect(
        lichessWSUri('/socket/v5', host: 'socket1.lichess.org').toString(),
        'wss://socket1.lichess.org/socket/v5',
      );
    });

    test('keeps the port of a host', () {
      expect(
        lichessWSUri('/socket/v5', host: 'localhost:8080').toString(),
        'ws://localhost:8080/socket/v5',
      );
      expect(
        lichessWSUri('/socket/v5', host: 'socket.example.org:8443').toString(),
        'wss://socket.example.org:8443/socket/v5',
      );
    });

    test('builds an unsecure URI for a local host without a port', () {
      expect(
        lichessWSUri('/socket/v5', host: '192.168.1.10').toString(),
        'ws://192.168.1.10/socket/v5',
      );
    });
  });

  group('SocketClient', () {
    test('handles ping/pong', () async {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
      );
      socketClient.connect();

      int sentPingCount = 0;
      fakeChannel.sentMessages.forEach((message) {
        if (FakeWebSocketChannel.isPing(message)) {
          sentPingCount++;
          // close after 3 pings
          if (sentPingCount == 3) {
            socketClient.close();
          }
        }
      });

      // 1 ready event is expected
      expectLater(socketClient.connectedStream, emitsInOrder([null]));

      // 2 pong messages are expected since we're closing just after 3 pings
      await expectLater(fakeChannel.stream, emitsInOrder(['0', '0']));
    });

    test('reconnects when connection attempt fails', () async {
      int numConnectionAttempts = 0;

      final fakeChannelFactory = FakeWebSocketChannelFactory((_) {
        numConnectionAttempts++;
        if (numConnectionAttempts == 1) {
          throw const SocketException('Connection failed');
        }
        return FakeWebSocketChannel(defaultSocketUri);
      });

      final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
      socketClient.connect();

      // The first connection attempt will fail, but the second one will succeed
      await socketClient.firstConnection;

      expect(numConnectionAttempts, 2);
      expect(socketClient.nbConnectionAttempts, 2);
      expect(socketClient.nbConnectionSuccess, 1);

      socketClient.close();
    });

    test('reports the host of each failed connection, and connects to the host resolved', () {
      final hosts = ['socket1.test', 'socket2.test'];
      var hostIndex = 0;
      final failedHosts = <String>[];
      final connectedHosts = <String>[];
      FakeWebSocketChannel? channel;
      final fakeChannelFactory = FakeWebSocketChannelFactory((uri) {
        connectedHosts.add(uri.host);
        if (connectedHosts.length == 1) throw const SocketException('Connection failed');
        // The third connection opens, but never answers a ping.
        return channel = FakeWebSocketChannel(uri)..shouldSendPong = connectedHosts.length < 3;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: fakeChannelFactory,
          resolveHost: () => hosts[hostIndex],
          onHostFailure: (host) {
            failedHosts.add(host);
            hostIndex = (hostIndex + 1) % hosts.length;
          },
        );
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 150));

        expect(failedHosts, ['socket1.test']);
        expect(socketClient.isConnected, isTrue);
        expect(connectedHosts, ['socket1.test', 'socket2.test']);

        // A connection that answered pings and is then closed, by a server restart say, is no
        // sign that its host is broken.
        channel!.closeFromServer();
        async.elapse(const Duration(milliseconds: 150));
        expect(failedHosts, ['socket1.test']);
        expect(connectedHosts, ['socket1.test', 'socket2.test', 'socket2.test']);

        // One broken before it answered a ping is.
        channel!.breakFromServer();
        async.elapse(const Duration(milliseconds: 1));
        expect(failedHosts, ['socket1.test', 'socket2.test']);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a connection dart:io reports broken before it answered a ping reports its host', () {
      var attempts = 0;
      final failedHosts = <String>[];
      final channels = <FakeWebSocketChannel>[];
      final fakeChannelFactory = FakeWebSocketChannelFactory((uri) {
        attempts++;
        // Closed before the host answered the upgrade, as a middlebox blocking it may do.
        if (attempts == 1) throw const HttpException('Connection closed before full header');
        final channel = FakeWebSocketChannel(uri)..shouldSendPong = attempts == 4;
        channels.add(channel);
        return channel;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: fakeChannelFactory,
          onHostFailure: failedHosts.add,
        );
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 150));
        expect(failedHosts, hasLength(1));

        channels.last.breakFromServer();
        async.elapse(const Duration(milliseconds: 150));
        expect(failedHosts, hasLength(2));

        channels.last.breakFromServer(WebSocketStatus.protocolError);
        async.elapse(const Duration(milliseconds: 150));
        expect(failedHosts, hasLength(3));

        // Once the connection answered pings, a break is no sign that its host is broken.
        expect(socketClient.isConnected, isTrue);
        channels.last.breakFromServer();
        async.elapse(const Duration(milliseconds: 1));
        expect(failedHosts, hasLength(3));

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a frame that cannot be decoded is no sign that its host is broken', () {
      final failedHosts = <String>[];
      FakeWebSocketChannel? channel;
      fakeAsync((async) {
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory(
            (uri) => channel = FakeWebSocketChannel(uri)..shouldSendPong = false,
          ),
          onHostFailure: failedHosts.add,
        );
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 10));

        // What the stream carries when a frame the host sent fails to decode.
        channel!.closeFromServer(const FormatException('Unexpected character'));
        async.elapse(const Duration(milliseconds: 1));

        expect(failedHosts, isEmpty);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a host that answers is not reported, whatever it answers', () {
      var attempts = 0;
      final failedHosts = <String>[];
      FakeWebSocketChannel? channel;
      final fakeChannelFactory = FakeWebSocketChannelFactory((uri) {
        attempts++;
        // An upgrade the host refuses: a route it doesn't know, a rate limit.
        if (attempts == 1) {
          throw const WebSocketException('Connection was not upgraded to websocket');
        }
        return channel = FakeWebSocketChannel(uri)..shouldSendPong = false;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: fakeChannelFactory,
          onHostFailure: failedHosts.add,
        );
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 150));
        expect(attempts, 2);

        // A connection the host closes before it answered a ping.
        channel!.closeFromServer();
        async.elapse(const Duration(milliseconds: 1));

        expect(failedHosts, isEmpty);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a connection that answered pings and then times out does not report its host', () {
      FakeWebSocketChannel? channel;
      final failedHosts = <String>[];
      fakeAsync((async) {
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory(
            (uri) => channel = FakeWebSocketChannel(uri),
          ),
          onHostFailure: failedHosts.add,
        );
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 150));
        expect(socketClient.isConnected, isTrue);

        // The device moved to another network: the connection answers nothing any more.
        channel!.shouldSendPong = false;
        async.elapse(const Duration(milliseconds: 300));

        expect(failedHosts, isEmpty);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('logs a connection failure at the level its cause deserves', () async {
      var attempts = 0;
      final fakeChannelFactory = FakeWebSocketChannelFactory((_) {
        attempts++;
        return switch (attempts) {
          // What a device with no network looks like: routine, and not worth a log the user's
          // crash reports would have to carry.
          1 => throw const SocketException('Connection failed'),
          // The server answered, but not with a websocket: a regression on its side, or a TLS
          // chain the device will not trust.
          2 => throw const WebSocketException('Connection was not upgraded to websocket'),
          // A bug in the connection setup, which no amount of retrying will fix.
          3 => throw StateError('boom'),
          _ => FakeWebSocketChannel(defaultSocketUri),
        };
      });

      final records = <LogRecord>[];
      final subscription = Logger.root.onRecord
          .where((record) => record.level >= Level.WARNING)
          .listen(records.add);
      addTearDown(subscription.cancel);

      final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
      socketClient.connect();

      await socketClient.firstConnection;
      expect(attempts, 4);

      expect(records, hasLength(2), reason: 'the missing network alone is not reported');
      expect(records.first.level, Level.WARNING);
      expect(records.first.error, isA<WebSocketException>());
      expect(records.last.level, Level.SEVERE);
      expect(records.last.error, isStateError);
      expect(
        records.every((record) => record.stackTrace != null),
        isTrue,
        reason: 'the stack trace is what points at the line that threw',
      );

      socketClient.close();
    });

    test('the first pong timeout reconnects at once, the ones after it wait', () {
      var channelsCreated = 0;
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        channelsCreated++;
        return FakeWebSocketChannel(route)..shouldSendPong = false;
      });

      fakeAsync((async) {
        // The ping goes out as the socket opens, so the first pong times out at [pingMaxLag].
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();

        async.elapse(const Duration(milliseconds: 199));
        expect(channelsCreated, 1);

        // 1ms past the timeout, and well short of the 100ms [autoReconnectDelay] this client is
        // built with: the socket has already spent [pingMaxLag] waiting, so it retries at once.
        async.elapse(const Duration(milliseconds: 2));
        expect(channelsCreated, 2);

        // That attempt goes the same way, and this one does wait: a peer that keeps accepting
        // handshakes and answering nothing must not be retried every [pingMaxLag] forever.
        async.elapse(const Duration(milliseconds: 249));
        expect(channelsCreated, 2, reason: 'the second timeout waits out the backoff');

        async.elapse(const Duration(milliseconds: 100));
        expect(channelsCreated, 3);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a message sent after a connection that broke while opening is queued, not lost', () {
      // Every message this client sends, ping excepted, whichever channel it goes out on: one
      // written to the channel of the attempt that failed would show up here just the same.
      final sent = <dynamic>[];
      var nextChannelFailsItsPing = true;
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        final channel = FakeWebSocketChannel(route);
        if (nextChannelFailsItsPing) {
          nextChannelFailsItsPing = false;
          channel.failWriteWhen = FakeWebSocketChannel.isPing;
        }
        channel.sentMessagesExceptPing.listen(sent.add);
        return channel;
      });

      fakeAsync((async) {
        // The handshake succeeds and the peer is gone by the first ping: the attempt fails with a
        // channel of its own already in hand.
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isFailing.value, isTrue);
        expect(socketClient.isConnected, isFalse);

        socketClient.send('test', {'foo': 'bar'});
        async.elapse(const Duration(milliseconds: 10));
        expect(sent, isEmpty, reason: 'the channel of the failed attempt is gone');

        // It goes out on the connection that the retry makes instead.
        async.elapse(const Duration(seconds: 1));
        expect(socketClient.isConnected, isTrue);
        expect(sent, [
          jsonEncode({
            't': 'test',
            'd': {'foo': 'bar'},
          }),
        ]);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a message sent with noRetry is dropped rather than queued', () {
      var canConnect = false;
      final sent = <dynamic>[];
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        if (!canConnect) throw const SocketException('No internet');
        final channel = FakeWebSocketChannel(route);
        channel.sentMessagesExceptPing.listen(sent.add);
        return channel;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isConnected, isFalse);

        // The keep-alive is only true of the moment it is sent; the other message is not.
        socketClient.send('keepAlive', null, noRetry: true);
        socketClient.send('talk', null);

        canConnect = true;
        async.elapse(const Duration(seconds: 1));

        expect(socketClient.isConnected, isTrue);
        expect(sent, [
          jsonEncode({'t': 'talk'}),
        ]);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a flush that breaks partway keeps the messages it did not send', () {
      var canConnect = false;
      var nextChannelBreaks = true;
      final sent = <dynamic>[];
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        if (!canConnect) throw const SocketException('No internet');
        final channel = FakeWebSocketChannel(route);
        if (nextChannelBreaks) {
          nextChannelBreaks = false;
          // This peer takes the first message and hangs up on the second.
          channel.failWriteWhen = (data) => data is String && data.contains('"t":"second"');
        }
        channel.sentMessagesExceptPing.listen(sent.add);
        return channel;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isFailing.value, isTrue);

        socketClient.send('first', null);
        socketClient.send('second', null);

        // The socket gets a channel again, and the flush breaks halfway through it.
        canConnect = true;
        async.elapse(const Duration(milliseconds: 150));
        expect(sent, [
          jsonEncode({'t': 'first'}),
        ]);
        expect(socketClient.isFailing.value, isTrue);

        // The message that sink never took is still queued, and goes out on the next connection.
        async.elapse(const Duration(seconds: 1));
        expect(socketClient.isConnected, isTrue);
        expect(sent, [
          jsonEncode({'t': 'first'}),
          jsonEncode({'t': 'second'}),
        ]);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a message sent while the socket waits out its backoff is queued, not lost', () {
      var offline = false;
      // Every message this client sends, ping excepted, whichever channel it goes out on: one
      // written to a channel that is already gone would show up here just the same.
      final sent = <dynamic>[];
      FakeWebSocketChannel? currentChannel;
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        if (offline) throw const SocketException('No internet');
        final channel = FakeWebSocketChannel(route);
        channel.sentMessagesExceptPing.listen(sent.add);
        return currentChannel = channel;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();

        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isConnected, isTrue);

        // The network goes away under the socket: the ping goes unanswered, and the attempts that
        // follow cannot get a channel either, so the client is left waiting out its backoff.
        offline = true;
        currentChannel!.shouldSendPong = false;
        async.elapse(const Duration(seconds: 1));
        expect(socketClient.isFailing.value, isTrue);
        expect(socketClient.isConnected, isFalse);

        socketClient.send('test', {'foo': 'bar'});
        async.elapse(const Duration(milliseconds: 500));
        expect(sent, isEmpty, reason: 'there is no channel to write it to');

        // It goes out on the connection that the network coming back makes possible.
        offline = false;
        async.elapse(const Duration(seconds: 2));

        expect(socketClient.isConnected, isTrue);
        expect(sent, [
          jsonEncode({
            't': 'test',
            'd': {'foo': 'bar'},
          }),
        ]);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a channel that takes its time closing does not disconnect the one after it', () {
      final channels = <FakeWebSocketChannel>[];
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        final channel = FakeWebSocketChannel(route)..closeDelay = const Duration(seconds: 5);
        channels.add(channel);
        return channel;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isConnected, isTrue);

        // Reconnecting closes the first channel, which takes seconds to finish doing so — long
        // after the socket that replaced it has answered a ping of its own.
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 20));
        expect(channels.length, 2);
        expect(socketClient.isConnected, isTrue);

        var disconnections = 0;
        socketClient.averageLag.addListener(() {
          if (socketClient.averageLag.value == Duration.zero) disconnections++;
        });

        async.elapse(const Duration(seconds: 6));

        expect(socketClient.isConnected, isTrue);
        expect(disconnections, 0, reason: 'the old channel closing says nothing about this one');

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a connection the peer drops is failing at once', () {
      FakeWebSocketChannel? channel;
      final fakeChannelFactory = FakeWebSocketChannelFactory(
        (route) => channel = FakeWebSocketChannel(route),
      );

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();

        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isConnected, isTrue);

        // What a device losing its network under an open socket looks like: the channel is torn
        // down, and there is nothing to wait for — least of all the pong timeout.
        channel!.closeFromServer(const SocketException('Network is unreachable'));
        async.elapse(const Duration(milliseconds: 1));

        expect(socketClient.isFailing.value, isTrue);
        expect(socketClient.isConnected, isFalse);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a connection the peer closes cleanly is failing at once', () {
      FakeWebSocketChannel? channel;
      final fakeChannelFactory = FakeWebSocketChannelFactory(
        (route) => channel = FakeWebSocketChannel(route),
      );

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();

        async.elapse(const Duration(milliseconds: 20));
        expect(socketClient.isConnected, isTrue);

        channel!.closeFromServer();
        async.elapse(const Duration(milliseconds: 1));

        expect(socketClient.isFailing.value, isTrue);
        expect(socketClient.isConnected, isFalse);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a socket that opens but never answers a ping is failing', () {
      var serverAnswers = false;
      var channelsCreated = 0;
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        channelsCreated++;
        return FakeWebSocketChannel(route)..shouldSendPong = serverAnswers;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        var failingChanges = 0;
        socketClient.isFailing.addListener(() => failingChanges++);
        socketClient.connect();

        async.elapse(const Duration(milliseconds: 10));
        expect(socketClient.isFailing.value, isFalse, reason: 'the first ping has yet to time out');

        // The handshake keeps succeeding, so nothing here fails to connect: it is the ping going
        // unanswered that says this socket is no use.
        async.elapse(const Duration(seconds: 1));
        expect(socketClient.isFailing.value, isTrue);
        expect(failingChanges, 1);

        final attemptsSoFar = channelsCreated;

        // Every one of those handshakes used to end the run, which kept the backoff at its
        // shortest and told nobody the socket was failing.
        async.elapse(const Duration(seconds: 5));
        expect(channelsCreated, greaterThan(attemptsSoFar), reason: 'it does keep reconnecting');
        expect(socketClient.isFailing.value, isTrue);
        expect(failingChanges, 1, reason: 'one run, not one per try');

        // The server answers again: a pong, not a handshake, is what ends the run.
        serverAnswers = true;
        async.elapse(const Duration(seconds: 30));
        expect(socketClient.isFailing.value, isFalse);
        expect(socketClient.isConnected, isTrue);

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a socket that never answers a ping is retried on the backoff, not on every timeout', () {
      var channelsCreated = 0;
      final fakeChannelFactory = FakeWebSocketChannelFactory((route) {
        channelsCreated++;
        return FakeWebSocketChannel(route)..shouldSendPong = false;
      });

      fakeAsync((async) {
        final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
        socketClient.connect();

        // Within the grace period the socket retries at full speed: a peer that has just stopped
        // answering is worth a few quick attempts.
        async.elapse(const Duration(seconds: 1));
        final earlyAttempts = channelsCreated;
        expect(earlyAttempts, greaterThan(2));

        // Minutes of a peer that accepts every handshake and answers nothing: the delay between
        // attempts has grown to its ceiling instead of staying at the pong timeout.
        async.elapse(const Duration(minutes: 5));
        final attemptsSoFar = channelsCreated;
        async.elapse(const Duration(minutes: 1));

        expect(
          channelsCreated - attemptsSoFar,
          lessThanOrEqualTo(2),
          reason: 'a minute of a socket that never answers is worth about one attempt',
        );

        socketClient.close();
        async.flushTimers();
      });
    });

    test('does not reconnect when closed while a connection attempt is in flight', () async {
      int numConnectionAttempts = 0;

      // Simulates a server that never accepts the connection: each attempt fails after a delay,
      // like a connection timeout would.
      final fakeChannelFactory = DelayedFakeWebSocketChannelFactory(
        const Duration(milliseconds: 100),
        (_) {
          numConnectionAttempts++;
          throw const SocketException('Connection failed');
        },
      );

      final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
      socketClient.connect();

      // Close while the first attempt is still awaiting the channel creation.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await socketClient.close();

      // Long enough for the in-flight attempt to fail and for a reconnect to have been scheduled
      // (autoReconnectDelay is 100ms) and fired.
      await Future<void>.delayed(const Duration(milliseconds: 400));

      expect(numConnectionAttempts, 1);
      expect(socketClient.isActive, false);
    });

    test('discards a connection that succeeds after the client was closed', () async {
      final Map<int, FakeWebSocketChannel> channels = {};
      int numConnectionAttempts = 0;

      final fakeChannelFactory = DelayedFakeWebSocketChannelFactory(
        const Duration(milliseconds: 100),
        (_) {
          numConnectionAttempts++;
          final channel = FakeWebSocketChannel(defaultSocketUri);
          channels[numConnectionAttempts] = channel;
          return channel;
        },
      );

      final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
      socketClient.connect();

      // Close while the connection attempt is still awaiting the channel creation.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await socketClient.close();

      await Future<void>.delayed(const Duration(milliseconds: 200));

      // The channel created by the stale attempt must not be adopted, and must be closed.
      expect(channels[1]!.closeCode, isNotNull);
      expect(socketClient.isConnected, false);
      expect(socketClient.nbConnectionSuccess, 0);
    });

    test('retries at full speed during the grace period, then backs off', () {
      final attempts = <Duration>[];

      fakeAsync((async) {
        final start = async.elapsed;
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory((_) {
            attempts.add(async.elapsed - start);
            throw const SocketException('Network is unreachable');
          }),
        );
        socketClient.connect();

        // The grace period is 1s in tests, the reconnect delay 100ms.
        async.elapse(const Duration(seconds: 5));

        final gaps = [for (var i = 1; i < attempts.length; i++) attempts[i] - attempts[i - 1]];

        expect(
          gaps.take(11),
          everyElement(const Duration(milliseconds: 100)),
          reason: 'a blip must not be made to wait',
        );
        expect(gaps[11], const Duration(milliseconds: 200), reason: 'then the delay doubles');
        expect(gaps.last, greaterThan(const Duration(milliseconds: 200)));

        socketClient.close();
        async.flushTimers();
      });
    });

    test('a successful connection resets the backoff', () {
      fakeAsync((async) {
        final attempts = <Duration>[];
        final start = async.elapsed;
        var failing = true;
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory((route) {
            attempts.add(async.elapsed - start);
            if (failing) throw const SocketException('Network is unreachable');
            return FakeWebSocketChannel(route);
          }),
        );
        socketClient.connect();

        // Fail well past the grace period, so the delay has grown.
        async.elapse(const Duration(seconds: 5));
        final grownGap = attempts.last - attempts[attempts.length - 2];
        expect(grownGap, greaterThan(const Duration(milliseconds: 100)));

        // The network comes back, then drops again: the next retry is at full speed, since this is
        // a new failure and not the continuation of the old one.
        failing = false;
        async.elapse(const Duration(seconds: 5));
        expect(socketClient.nbConnectionSuccess, greaterThan(0));

        failing = true;
        attempts.clear();
        socketClient.connect();
        async.elapse(const Duration(milliseconds: 250));

        expect(attempts[1] - attempts[0], const Duration(milliseconds: 100));

        socketClient.close();
        async.flushTimers();
      });
    });

    test('reconnects automatically if pong is not received', () async {
      int numConnectionAttempts = 0;
      // channels per connection attempt
      final Map<int, FakeWebSocketChannel> channels = {};

      final fakeChannelFactory = FakeWebSocketChannelFactory((_) {
        numConnectionAttempts++;
        final channel = FakeWebSocketChannel(defaultSocketUri);
        int sentPingCount = 0;
        channel.sentMessages.forEach((message) {
          if (FakeWebSocketChannel.isPing(message)) {
            sentPingCount++;
            // on first connection, stop responding to pings after 3 pings
            if (numConnectionAttempts == 1 && sentPingCount == 3) {
              channel.shouldSendPong = false;
            }
          }
        });
        channels[numConnectionAttempts] = channel;

        return channel;
      });

      final socketClient = makeTestSocketClient(fakeChannelFactory: fakeChannelFactory);
      socketClient.connect();

      await socketClient.firstConnection;

      // will only receive 3 pings since the server stops responding to pings
      expectLater(channels[1]!.stream, emitsInOrder(['0', '0', '0']));

      // we expect another connection because it reconnects if not receiving pong
      await expectLater(socketClient.connectedStream, emits(null));

      // check the first connection was closed
      // no need to check the close code since it will alway be 1000 in our fake channel
      expect(channels[1]!.closeCode, isNotNull);
      expect(channels[2]!.closeCode, isNull);

      socketClient.close();
    });

    test('computes average lag', () async {
      final fakeChannel = FakeWebSocketChannel(
        defaultSocketUri,
        connectionLag: const Duration(milliseconds: 10),
      );

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
      );
      socketClient.connect();

      // before the connection is ready the average lag is zero
      expect(socketClient.averageLag.value, Duration.zero);

      await socketClient.firstConnection;

      // after the connection is ready the average lag is still zero since
      // there was no ping/pong exchange yet
      expect(socketClient.averageLag.value, Duration.zero);

      // at this time the first ping is sent, wait for the pong
      await expectLater(fakeChannel.stream, emits('0'));

      // after the ping/pong exchange the average lag is computed
      expect(socketClient.averageLag.value.inMilliseconds, greaterThanOrEqualTo(10));

      // wait for more ping/pong exchanges
      await expectLater(fakeChannel.stream, emitsInOrder(['0', '0', '0', '0']));

      // average lag is still the same
      expect(socketClient.averageLag.value.inMilliseconds, greaterThanOrEqualTo(10));

      // increase the lag of the connection
      fakeChannel.connectionLag = const Duration(milliseconds: 100);

      // wait for more ping/pong exchanges
      await expectLater(fakeChannel.stream, emitsInOrder(['0', '0', '0', '0']));

      // average lag should be higher
      expect(socketClient.averageLag.value.inMilliseconds, greaterThanOrEqualTo(40));

      await socketClient.close();

      // after disconnecting the average lag is zero again
      expect(socketClient.averageLag.value, Duration.zero);
    });

    test('handles ackable messages', () async {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
      );
      await socketClient.connect();

      // send a message that requires an ack
      socketClient.send('test', {'data': 'ackable'}, ackable: true);

      // several messages are expected, since the server didn't ack the message
      await expectLater(
        fakeChannel.sentMessagesExceptPing,
        emitsInOrder([
          '{"t":"test","d":{"data":"ackable","a":1}}',
          '{"t":"test","d":{"data":"ackable","a":1}}',
          '{"t":"test","d":{"data":"ackable","a":1}}',
        ]),
      );

      // server acks the message
      sendServerSocketMessages(defaultSocketUri, ['{"t":"ack","d":1}']);

      // no more messages are expected
      await expectLater(fakeChannel.sentMessagesExceptPing, emitsInOrder([]));

      socketClient.close();
    });

    test(
      'queues non-ackable messages sent while not connected and flushes them on connect',
      () async {
        final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        );

        // Messages sent before the connection is open must be queued, not dropped.
        socketClient.send('test1', null);
        socketClient.send('test2', {'foo': 'bar'});

        // They are flushed, in order, once the connection opens. Subscribe before
        // connecting, since the flush happens as soon as the connection is ready
        // and [sentMessages] is a broadcast stream.
        final expectation = expectLater(
          fakeChannel.sentMessagesExceptPing,
          emitsInOrder(['{"t":"test1"}', '{"t":"test2","d":{"foo":"bar"}}']),
        );

        await socketClient.connect();
        await expectation;

        socketClient.close();
      },
    );

    test('closing before the first connection does not abandon those waiting for it', () async {
      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory(
          (_) => FakeWebSocketChannel(defaultSocketUri),
        ),
      );

      socketClient.connect();
      var isConnected = false;
      final firstConnection = socketClient.firstConnection.then((_) => isConnected = true);
      socketClient.close();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(isConnected, isFalse);

      socketClient.connect();
      await firstConnection.timeout(const Duration(seconds: 1));
      expect(socketClient.nbConnectionSuccess, 1);

      socketClient.close();
    });

    test('closing after the first connection makes the next one a first connection', () async {
      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory(
          (_) => FakeWebSocketChannel(defaultSocketUri),
        ),
      );

      socketClient.connect();
      await socketClient.firstConnection;
      socketClient.close();

      var isConnected = false;
      final firstConnection = socketClient.firstConnection.then((_) => isConnected = true);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(isConnected, isFalse);

      socketClient.connect();
      await firstConnection.timeout(const Duration(seconds: 1));

      socketClient.close();
    });

    test('queues a message sent while the socket is connecting and sends it once open', () async {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
      );

      // Start connecting but don't await: the connection is in progress (the
      // attempt is counted but not yet successful).
      final connectFuture = socketClient.connect();
      expect(socketClient.nbConnectionAttempts, 1);
      expect(socketClient.nbConnectionSuccess, 0);

      // Sent while connecting: must be queued, not dropped.
      socketClient.send('test', null);

      // Subscribe before the connection opens, since the flush is immediate and
      // [sentMessages] is a broadcast stream.
      final expectation = expectLater(
        fakeChannel.sentMessagesExceptPing,
        emitsThrough('{"t":"test"}'),
      );

      await connectFuture;
      expect(socketClient.nbConnectionSuccess, 1);
      await expectation;

      socketClient.close();
    });

    test('queues an ackable message sent while not connected and sends it on connect', () async {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
      );

      // An ackable message (e.g. a move) sent before the connection is open must
      // be sent as soon as it opens, not only after the ack-resend delay.
      socketClient.send('move', {'u': 'e2e4'}, ackable: true);

      final expectation = expectLater(
        fakeChannel.sentMessagesExceptPing,
        emitsThrough('{"t":"move","d":{"u":"e2e4","a":1}}'),
      );

      await socketClient.connect();
      await expectation;

      socketClient.close();
    });

    test('does not double-send a queued ackable message whose ack is past the resend cutoff', () {
      fakeAsync((async) {
        final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        );

        final sent = <dynamic>[];
        fakeChannel.sentMessagesExceptPing.listen(sent.add);

        // Sent while disconnected: queued and also tracked in _acks.
        socketClient.send('move', {'u': 'e2e4'}, ackable: true);

        // Let enough time pass that the ack is older than the resend cutoff
        // (2500ms), so _resendAcks() would otherwise resend it on connect.
        async.elapse(const Duration(seconds: 3));

        socketClient.connect();
        async.elapse(kFakeWebSocketConnectionLag);
        async.flushMicrotasks();

        // It is sent exactly once on reconnect (by the flush), not twice (flush
        // + _resendAcks).
        expect(sent.where((m) => m == '{"t":"move","d":{"u":"e2e4","a":1}}').length, 1);

        socketClient.close();
      });
    });

    test('a retry key replaces only matching messages on both reconnect and retry', () {
      fakeAsync((async) {
        final channel = FakeWebSocketChannel(defaultSocketUri);
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory((_) => channel),
        );
        final sent = <Object?>[];
        channel.sentMessagesExceptPing.listen(sent.add);
        socketClient.send('old', null, ackable: true, retryKey: 'first');
        socketClient.send('other', null, ackable: true, retryKey: 'second');
        socketClient.send('new', null, ackable: true, retryKey: 'first');
        socketClient.send('new', null, ackable: true);
        socketClient.send('new', null, ackable: true);
        socketClient.connect();
        async.flushMicrotasks();

        const expected = [
          '{"t":"other","d":{"a":2}}',
          '{"t":"new","d":{"a":3}}',
          '{"t":"new","d":{"a":4}}',
          '{"t":"new","d":{"a":5}}',
        ];
        expect(sent, expected);
        sent.clear();
        async.elapse(const Duration(milliseconds: 2600));
        expect(sent, expected);
        socketClient.dispose();
      });
    });

    test('cancelAck stops retrying the queued or sent message with that key only', () {
      fakeAsync((async) {
        final channel = FakeWebSocketChannel(defaultSocketUri);
        final socketClient = makeTestSocketClient(
          fakeChannelFactory: FakeWebSocketChannelFactory((_) => channel),
        );
        final sent = <Object?>[];
        channel.sentMessagesExceptPing.listen(sent.add);
        // Queued while not connected.
        socketClient.send('queued', null, ackable: true, retryKey: 'first');
        socketClient.send('other', null, ackable: true, retryKey: 'second');
        socketClient.cancelAck('first');
        socketClient.connect();
        async.flushMicrotasks();
        expect(sent, ['{"t":"other","d":{"a":2}}']);

        // Sent on an open socket, then cancelled before its retry.
        socketClient.send('sent', null, ackable: true, retryKey: 'first');
        async.flushMicrotasks();
        socketClient.cancelAck('first');
        socketClient.cancelAck('unknown');
        sent.clear();
        async.elapse(const Duration(milliseconds: 2600));
        expect(sent, ['{"t":"other","d":{"a":2}}']);
        socketClient.dispose();
      });
    });

    test('handles batch message', () async {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
      );
      await socketClient.connect();

      const serverMessage = '''
      {
         "t":"batch",
         "d":[
            {"t":"test1","d":"data"},
            {"t":"test2","d":"data"},
            {"t":"test3","d":"data"}
         ]
      }
      ''';

      const eventsToMatch = [
        SocketEvent(topic: 'test1', data: 'data', json: {'t': 'test1', 'd': 'data'}),
        SocketEvent(topic: 'test2', data: 'data', json: {'t': 'test2', 'd': 'data'}),
        SocketEvent(topic: 'test3', data: 'data', json: {'t': 'test3', 'd': 'data'}),
      ];

      // check that the messages in the batch were distributed
      await testEventEmitted(socketClient, fakeChannel, serverMessage, eventsToMatch);

      await socketClient.close();
    });
  });

  test('emits events', () async {
    final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

    final socketClient = makeTestSocketClient(
      fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
    );
    await socketClient.connect();

    // should not emit if _pong
    await testEventEmitted(socketClient, fakeChannel, '0', []);

    // should emit if n
    const pongMessage = '{"t":"n","d":10,"r":3}';
    const pongEvent = SocketEvent(topic: 'n', data: {'nbPlayers': 10, 'nbGames': 3});
    await testEventEmitted(socketClient, fakeChannel, pongMessage, [pongEvent]);

    // should not emit if ack
    const ackMessage = '{"t":"ack","d":1}';
    await testEventEmitted(socketClient, fakeChannel, ackMessage, []);

    // should not emit if batch
    const batchMessage = '{"t":"batch","d":[]}';
    await testEventEmitted(socketClient, fakeChannel, batchMessage, []);

    // should emit if random topic
    const randomMessage = '{"t":"test","d":"data"}';
    const randomEvent = SocketEvent(topic: 'test', data: 'data', json: {'t': 'test', 'd': 'data'});
    await testEventEmitted(socketClient, fakeChannel, randomMessage, [randomEvent]);

    await socketClient.close();
  });

  test('handle event gap', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 0,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();

      socketClient.stream.listen((event) {
        // ignore the events
      });
      expectLater(
        socketClient.stream,
        emitsInOrder([
          const SocketEvent(
            topic: 'test',
            version: 1,
            data: 'data',
            json: {'t': 'test', 'v': 1, 'd': 'data'},
          ),
          const SocketEvent(
            topic: 'test',
            version: 2,
            data: 'data',
            json: {'t': 'test', 'v': 2, 'd': 'data'},
          ),
          const SocketEvent(
            topic: 'test',
            version: 3,
            data: 'data',
            json: {'t': 'test', 'v': 3, 'd': 'data'},
          ),
          const SocketEvent(
            topic: 'test',
            version: 4,
            data: 'data',
            json: {'t': 'test', 'v': 4, 'd': 'data'},
          ),
        ]),
      );

      async.elapse(kFakeWebSocketConnectionLag);

      // server sends the message
      sendServerSocketMessages(defaultSocketUri, [
        '{"t":"test","v":1, "d":"data"}',
        '{"t":"test","v":2, "d":"data"}',
        '{"t":"test","v":4, "d":"data"}',
      ]);

      async.flushMicrotasks();

      async.elapse(const Duration(milliseconds: 200));

      sendServerSocketMessages(defaultSocketUri, ['{"t":"test","v":3, "d":"data"}']);

      async.elapse(const Duration(milliseconds: 2000));

      expect(onEventGapFailureCalled, 0);

      socketClient.close();
    });
  });

  test('handle event gap failure', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 0,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();

      socketClient.stream.listen((event) {
        // ignore the events
      });
      expectLater(
        socketClient.stream,
        emitsInOrder([
          const SocketEvent(
            topic: 'test',
            version: 1,
            data: 'data',
            json: {'t': 'test', 'v': 1, 'd': 'data'},
          ),
          const SocketEvent(
            topic: 'test',
            version: 2,
            data: 'data',
            json: {'t': 'test', 'v': 2, 'd': 'data'},
          ),
        ]),
      );

      async.elapse(kFakeWebSocketConnectionLag);

      // server sends the message
      sendServerSocketMessages(defaultSocketUri, [
        '{"t":"test","v":1, "d":"data"}',
        '{"t":"test","v":2, "d":"data"}',
        '{"t":"test","v":4, "d":"data"}',
      ]);

      async.flushMicrotasks();

      expect(onEventGapFailureCalled, 0);

      // wait for possibly missing events to be received

      async.elapse(const Duration(milliseconds: 2000));

      // check that the event gap failure was called after 2 seconds
      expect(onEventGapFailureCalled, 1);

      socketClient.close();
    });
  });

  test('gives up on an event gap 2 s after it opened, while later events keep coming in', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 0,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();

      final versions = <int?>[];
      socketClient.stream.listen((event) => versions.add(event.version));

      async.elapse(kFakeWebSocketConnectionLag);

      // Event 2 is lost: event 3 opens a gap, and moves keep coming in every 500 ms.
      sendServerSocketMessages(defaultSocketUri, ['{"t":"test","v":1,"d":"data"}']);
      for (var v = 3; v <= 6; v++) {
        async.elapse(const Duration(milliseconds: 500));
        sendServerSocketMessages(defaultSocketUri, ['{"t":"test","v":$v,"d":"data"}']);
      }
      async.elapse(const Duration(milliseconds: 100));
      expect(onEventGapFailureCalled, 0);

      async.elapse(const Duration(milliseconds: 500));
      expect(onEventGapFailureCalled, 1, reason: 'the gap has been open for 2 s');
      expect(versions, [1]);

      async.elapse(const Duration(seconds: 5));
      expect(onEventGapFailureCalled, 1, reason: 'the held events were dropped with the gap');

      socketClient.close();
    });
  });

  test('drops an event gap when the connection goes down', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 0,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();
      socketClient.stream.listen((_) {});

      async.elapse(kFakeWebSocketConnectionLag);

      sendServerSocketMessages(defaultSocketUri, [
        '{"t":"test","v":1,"d":"data"}',
        '{"t":"test","v":3,"d":"data"}',
      ]);
      async.elapse(const Duration(milliseconds: 500));

      // The reconnect asks for the events after version 1: the gap is no reason to reload.
      fakeChannel.breakFromServer();
      async.elapse(const Duration(seconds: 3));
      expect(onEventGapFailureCalled, 0);

      socketClient.close();
      async.flushTimers();
    });
  });

  test('takes the version of a full event, where it is in the stream', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 120,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();

      final events = <String>[];
      socketClient.stream.listen((event) => events.add('${event.topic} ${event.version}'));

      async.elapse(kFakeWebSocketConnectionLag);

      // The server restarted and lost the game's history: its versions start again, lower. The
      // move right behind the full event comes before any listener sees it.
      sendServerSocketMessages(defaultSocketUri, [
        '{"t":"full","d":{"socket":3}}',
        '{"t":"move","v":4,"d":"data"}',
      ]);
      async.flushMicrotasks();
      expect(socketClient.version, 4);
      expect(events, ['full null', 'move 4']);

      // Events held behind a gap are replayed once a full event closes it.
      sendServerSocketMessages(defaultSocketUri, ['{"t":"move","v":7,"d":"data"}']);
      async.elapse(const Duration(milliseconds: 400));
      sendServerSocketMessages(defaultSocketUri, ['{"t":"full","d":{"socket":6}}']);
      async.flushMicrotasks();
      expect(socketClient.version, 7);
      expect(events, ['full null', 'move 4', 'full null', 'move 7']);

      async.elapse(const Duration(seconds: 3));
      expect(onEventGapFailureCalled, 0);

      socketClient.close();
      async.flushTimers();
    });
  });

  test('gives what is left of a gap that partly closed its own 2 s', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 0,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();

      final versions = <int?>[];
      socketClient.stream.listen((event) => versions.add(event.version));

      async.elapse(kFakeWebSocketConnectionLag);

      // Events 2 and 4 are late.
      sendServerSocketMessages(defaultSocketUri, [
        '{"t":"test","v":1,"d":"data"}',
        '{"t":"test","v":3,"d":"data"}',
        '{"t":"test","v":5,"d":"data"}',
      ]);
      async.elapse(const Duration(milliseconds: 1850));

      // Event 2 comes just in time: 3 follows it, and the gap before 5 starts its own count.
      sendServerSocketMessages(defaultSocketUri, ['{"t":"test","v":2,"d":"data"}']);
      async.elapse(const Duration(milliseconds: 1000));
      expect(versions, [1, 2, 3]);
      expect(onEventGapFailureCalled, 0);

      async.elapse(const Duration(milliseconds: 1200));
      expect(onEventGapFailureCalled, 1);

      socketClient.close();
      async.flushTimers();
    });
  });

  test('replays the events held by a gap once the version catches up', () {
    fakeAsync((async) {
      final fakeChannel = FakeWebSocketChannel(defaultSocketUri);

      int onEventGapFailureCalled = 0;

      final socketClient = makeTestSocketClient(
        fakeChannelFactory: FakeWebSocketChannelFactory((_) => fakeChannel),
        version: 0,
        onEventGapFailure: () {
          onEventGapFailureCalled++;
        },
      );
      socketClient.connect();

      final versions = <int?>[];
      socketClient.stream.listen((event) => versions.add(event.version));

      async.elapse(kFakeWebSocketConnectionLag);

      sendServerSocketMessages(defaultSocketUri, [
        '{"t":"test","v":1,"d":"data"}',
        '{"t":"test","v":4,"d":"data"}',
        '{"t":"test","v":3,"d":"data"}',
      ]);
      async.elapse(const Duration(milliseconds: 400));
      expect(versions, [1]);

      // A controller reloading the game sets the version itself: event 3 is then behind it.
      socketClient.version = 3;
      async.elapse(const Duration(milliseconds: 200));
      expect(versions, [1, 4]);

      async.elapse(const Duration(seconds: 3));
      expect(onEventGapFailureCalled, 0);

      socketClient.close();
    });
  });

  group('SocketPool', () {
    test('gives a reused client the event gap callback of the last caller', () async {
      final container = await makeContainer();
      final pool = container.read(socketPoolProvider);
      final route = Uri(path: '/watch/abcdefgh/white/v6');

      var calls = '';
      final client = pool.open(route, onEventGapFailure: () => calls += 'first');
      expect(pool.open(route, onEventGapFailure: () => calls += 'second'), same(client));

      client.onEventGapFailure?.call();
      expect(calls, 'second');

      // An opener with no callback keeps the one there is.
      pool.open(route);
      client.onEventGapFailure?.call();
      expect(calls, 'secondsecond');

      await client.close();
    });

    test('closes the socket once the app has been in the background for a while', () async {
      final container = await makeContainer();
      final pool = container.read(socketPoolProvider);

      // The pool made by the test container does not connect on its own.
      pool.currentClient.connect();
      await pool.currentClient.firstConnection;
      expect(pool.currentClient.isActive, isTrue);

      fakeAsync((async) {
        pool.onAppHidden();

        async.elapse(const Duration(seconds: 59));
        expect(
          pool.currentClient.isActive,
          isTrue,
          reason: 'the socket is kept for a while, as the user may well come right back',
        );

        async.elapse(const Duration(seconds: 2));
        expect(pool.currentClient.isActive, isFalse);

        // Coming back to the app brings it up again.
        pool.onAppShown();
        expect(pool.currentClient.isActive, isTrue);

        pool.currentClient.close();
        async.flushTimers();
      });
    });

    test('reconnects the socket as soon as the device is back online', () async {
      var offline = true;
      final container = await makeContainer(overrides: offlineNetworkOverrides(() => offline));

      await container.read(connectivityChangesProvider.future);
      expect(container.read(isDeviceOnlineProvider), isFalse);

      final pool = container.read(socketPoolProvider);
      pool.currentClient.connect();
      await pumpEventQueue();
      expect(pool.currentClient.isConnected, isFalse);

      offline = false;
      FakeConnectivity.controller.add([ConnectivityResult.wifi]);

      // The socket, left to its own backoff, would not try again for seconds: connectivity knows
      // the network is back first and brings it up at once.
      await pool.currentClient.firstConnection.timeout(
        const Duration(seconds: 1),
        onTimeout: () => fail('the socket did not reconnect when the device came back online'),
      );
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);
      expect(pool.currentClient.isConnected, isTrue);

      pool.currentClient.close();
    });

    test(
      'reconnects a failing socket even if the route before it answered while offline',
      () async {
        const otherRoute = '/other/socket/v5';
        var networkDown = false;
        final attempts = <Uri>[];
        FakeWebSocketChannel? defaultChannel;
        final container = await makeContainer(
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (ref) => FakeHttpClientFactory(
                () => MockClient((request) async {
                  if (networkDown) throw const SocketException('No internet');
                  return http.Response('', 200);
                }),
              ),
            ),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
              FakeWebSocketChannelFactory((route) {
                attempts.add(route);
                if (networkDown) throw const SocketException('No internet');
                final channel = createDefaultFakeWebSocketChannel(route);
                if (route.path == kDefaultSocketRoute) defaultChannel = channel;
                return channel;
              }),
            ),
          },
        );

        fakeAsync((async) {
          container.read(connectivityChangesProvider);
          final pool = container.read(socketPoolProvider);
          pool.open(defaultSocketUri);
          async.elapse(const Duration(seconds: 1));
          expect(pool.currentClient.isConnected, isTrue);

          // The device is found offline, and the socket on the default route answers a ping all the
          // same — the channel it holds is fine, whatever the probed hosts say.
          networkDown = true;
          FakeConnectivity.controller.add([ConnectivityResult.none]);
          // A lag of its own, so that the pong to come is a change the pool hears about.
          defaultChannel!.connectionLag = const Duration(milliseconds: 40);
          async.elapse(const Duration(seconds: 30));
          expect(container.read(isDeviceOnlineProvider), isFalse);
          expect(pool.currentClient.isConnected, isTrue);

          // A screen then opens another route, whose socket cannot connect and settles into its
          // backoff. What the route before it answered says nothing about this one.
          pool.open(Uri(path: otherRoute));
          async.elapse(const Duration(milliseconds: 500));
          expect(pool.currentClient.isConnected, isFalse);
          final attemptsSoFar = attempts.length;

          // The network comes back. This socket has everything to gain from an attempt now, rather
          // than at the end of a backoff seconds away.
          networkDown = false;
          FakeConnectivity.controller.add([ConnectivityResult.wifi]);
          async.elapse(const Duration(milliseconds: 200));

          expect(container.read(isDeviceOnlineProvider), isTrue);
          expect(attempts.length, attemptsSoFar + 1);
          expect(pool.currentClient.isConnected, isTrue);

          pool.currentClient.close();
          async.flushTimers();
        });
      },
    );

    test('does not reconnect a socket that came back up before the check noticed', () async {
      var offline = false;
      var channelsCreated = 0;
      FakeWebSocketChannel? currentChannel;
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) async {
                if (offline) throw const SocketException('No internet');
                return http.Response('', 200);
              }),
            ),
          ),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            FakeWebSocketChannelFactory((route) {
              if (offline) throw const SocketException('No internet');
              channelsCreated++;
              return currentChannel = createDefaultFakeWebSocketChannel(route);
            }),
          ),
        },
      );

      fakeAsync((async) {
        container.read(connectivityChangesProvider);
        final pool = container.read(socketPoolProvider);
        pool.currentClient.connect();
        async.elapse(const Duration(seconds: 1));
        expect(channelsCreated, 1);
        expect(container.read(isDeviceOnlineProvider), isTrue);

        // The network goes away, the plugin says so, and the socket loses its channel with it.
        offline = true;
        FakeConnectivity.controller.add([ConnectivityResult.none]);
        currentChannel!.closeFromServer(const SocketException('No internet'));
        async.elapse(const Duration(seconds: 5));
        expect(container.read(isDeviceOnlineProvider), isFalse);
        expect(pool.currentClient.isConnected, isFalse);

        // The network comes back, and the socket's own retry gets there first.
        offline = false;
        async.elapse(const Duration(seconds: 10));
        expect(pool.currentClient.isConnected, isTrue);
        final channelsWhenBack = channelsCreated;

        // Only then does the check catch up. The socket it would reconnect has been up and
        // answering since before this edge, so tearing it down would cost an event gap for nothing.
        FakeConnectivity.controller.add([ConnectivityResult.wifi]);
        async.elapse(const Duration(seconds: 1));
        expect(container.read(isDeviceOnlineProvider), isTrue);
        expect(channelsCreated, channelsWhenBack);

        pool.currentClient.close();
        async.flushTimers();
      });
    });

    test(
      'reconnects a socket that has yet to notice the network went away and came back',
      () async {
        var offline = false;
        var channelsCreated = 0;
        final container = await makeContainer(
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (ref) => FakeHttpClientFactory(
                () => MockClient((request) async {
                  if (offline) throw const SocketException('No internet');
                  return http.Response('', 200);
                }),
              ),
            ),
            // The fake network has no idea it is gone: the channel stays open and goes on
            // answering, which is just what a socket bound to a lost network looks like until its
            // next ping — up to 25s away on the default route.
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
              FakeWebSocketChannelFactory((route) {
                channelsCreated++;
                return createDefaultFakeWebSocketChannel(route);
              }),
            ),
          },
        );

        fakeAsync((async) {
          // The notifier is built inside [fakeAsync] so that the timers it starts — the throttler's
          // among them — belong to this zone and answer to [elapse].
          container.read(connectivityChangesProvider);
          final pool = container.read(socketPoolProvider);
          pool.currentClient.connect();
          async.elapse(const Duration(seconds: 1));

          expect(channelsCreated, 1);
          expect(pool.currentClient.isConnected, isTrue);
          expect(container.read(isDeviceOnlineProvider), isTrue);

          offline = true;
          FakeConnectivity.controller.add([ConnectivityResult.none]);
          async.elapse(const Duration(milliseconds: 100));
          expect(container.read(isDeviceOnlineProvider), isFalse);
          expect(pool.currentClient.isConnected, isTrue, reason: 'the socket has yet to find out');
          expect(pool.currentClient.isFailing.value, isFalse);

          // The network comes back before the socket has noticed anything at all. Its connection
          // belongs to the network that went away, so it must be made again whatever it looks like.
          offline = false;
          async.elapse(kConnectivityThrottleDelay);
          FakeConnectivity.controller.add([ConnectivityResult.wifi]);
          async.elapse(const Duration(milliseconds: 100));

          expect(container.read(isDeviceOnlineProvider), isTrue);
          expect(channelsCreated, 2);

          pool.currentClient.close();
          async.flushTimers();
        });
      },
    );

    test('reconnects the socket when the plugin recovers on a retried build', () async {
      // The real plugin fails with a [PlatformException], which riverpod retries: the status the
      // socket listens to is settled by a later build than the one that first failed, and the edge
      // it produces has to reach the pool like any other.
      var socketDown = true;
      final connectivity = PluginFailingConnectivity();
      final container = await makeContainer(
        overrides: {
          connectivityPluginProvider: connectivityPluginProvider.overrideWith((_) => connectivity),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            FakeWebSocketChannelFactory((route) {
              if (socketDown) throw const SocketException('No internet');
              return createDefaultFakeWebSocketChannel(route);
            }),
          ),
        },
      );

      fakeAsync((async) {
        // Listened to, not merely read: a provider nobody listens to is not retried.
        container.listen(connectivityChangesProvider, (_, _) {});
        final pool = container.read(socketPoolProvider);
        pool.currentClient.connect();
        async.elapse(const Duration(milliseconds: 100));

        expect(container.read(isDeviceOnlineProvider), isFalse);
        expect(pool.currentClient.isFailing.value, isTrue);

        // Everything comes back at once, and the retried build is what says so. The socket's own
        // next attempt is [_kAutoReconnectDelay] away — seconds later than this.
        socketDown = false;
        connectivity.shouldFail = false;
        async.elapse(const Duration(milliseconds: 600));

        expect(container.read(isDeviceOnlineProvider), isTrue);
        expect(pool.currentClient.isConnected, isTrue);

        pool.currentClient.close();
        async.flushTimers();
      });
    });

    test(
      'reconnects the socket when a failed connectivity check is followed by an online one',
      () async {
        var offline = true;
        final container = await makeContainer(
          overrides: {
            ...offlineNetworkOverrides(() => offline),
            // The check itself cannot even run: what it leaves behind is an error, which the app
            // reads as offline like any other check that reached nothing.
            connectivityPluginProvider: connectivityPluginProvider.overrideWith(
              (_) => FailingConnectivity(),
            ),
          },
        );

        await expectLater(container.read(connectivityChangesProvider.future), throwsStateError);
        expect(container.read(isDeviceOnlineProvider), isFalse);

        final pool = container.read(socketPoolProvider);
        pool.currentClient.connect();
        await pumpEventQueue();
        expect(pool.currentClient.isConnected, isFalse);

        // The socket is waiting out its backoff, and the only thing that can cut it short is the
        // device coming back online — from an error just as much as from a settled offline status.
        offline = false;
        FakeConnectivity.controller.add([ConnectivityResult.wifi]);

        await pool.currentClient.firstConnection.timeout(
          const Duration(seconds: 1),
          onTimeout: () => fail('the socket did not reconnect when the device came back online'),
        );
        await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);
        expect(pool.currentClient.isConnected, isTrue);

        pool.currentClient.close();
      },
    );

    test('does not reconnect the socket while the app is in the background', () async {
      var offline = true;
      var socketAttempts = 0;
      final container = await makeContainer(
        overrides: offlineNetworkOverrides(() => offline, onSocketAttempt: (_) => socketAttempts++),
      );

      await container.read(connectivityChangesProvider.future);

      final pool = container.read(socketPoolProvider);
      pool.currentClient.connect();
      await pumpEventQueue();
      expect(socketAttempts, 1);

      pool.onAppHidden();

      offline = false;
      FakeConnectivity.controller.add([ConnectivityResult.wifi]);
      await pumpEventQueue();
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);

      expect(container.read(isDeviceOnlineProvider), isTrue);
      expect(
        socketAttempts,
        1,
        reason: 'nothing needs the socket while the app is in the background',
      );
      expect(pool.currentClient.isConnected, isFalse);

      // Coming back to the app is what brings it up.
      pool.onAppShown();
      await pool.currentClient.firstConnection.timeout(
        const Duration(seconds: 1),
        onTimeout: () => fail('the socket did not reconnect when the app came back'),
      );

      pool.currentClient.close();
    });

    test('nothing reopens the socket once it has been closed in the background', () async {
      final attempts = <Uri>[];
      final container = await makeContainer(
        overrides: offlineNetworkOverrides(() => false, onSocketAttempt: attempts.add),
      );
      final pool = container.read(socketPoolProvider);

      fakeAsync((async) {
        pool.currentClient.connect();
        async.elapse(const Duration(seconds: 1));
        expect(pool.currentClient.isConnected, isTrue);
        expect(attempts.length, 1);

        pool.onAppHidden();
        async.elapse(const Duration(minutes: 2));
        expect(pool.currentClient.isActive, isFalse, reason: 'the socket is closed in background');

        // Everything that would bring the socket back in the foreground must leave it closed
        // here, and no timer left over from the connected socket may bring it back either.
        pool.onDeviceBackOnline();
        pool.onAuthChanged();
        async.elapse(const Duration(minutes: 10));

        expect(attempts.length, 1, reason: 'the socket must stay closed while in the background');
        expect(pool.currentClient.isActive, isFalse);

        // The user coming back is the one thing that reopens it.
        pool.onAppShown();
        async.elapse(const Duration(seconds: 1));
        expect(attempts.length, 2);
        expect(pool.currentClient.isConnected, isTrue);

        pool.currentClient.close();
        async.flushTimers();
      });
    });

    test('does not reopen the default socket in the background when a route goes idle', () async {
      const route = '/lobby/socket/v5';
      final attempts = <Uri>[];
      final container = await makeContainer(
        overrides: offlineNetworkOverrides(() => false, onSocketAttempt: attempts.add),
      );
      final pool = container.read(socketPoolProvider);

      fakeAsync((async) {
        final client = pool.open(Uri(path: route));
        final subscription = client.stream.listen((_) {});
        async.elapse(const Duration(seconds: 1));
        expect(attempts.map((uri) => uri.path), [route]);

        pool.onAppHidden();
        async.elapse(const Duration(minutes: 2));

        // The screen that was using this route is gone: the pool disposes its idle client, which
        // in the foreground would have it fall back to the default socket.
        subscription.cancel();
        async.elapse(const Duration(minutes: 1));

        expect(attempts.map((uri) => uri.path), [route]);
        expect(pool.currentClient.isActive, isFalse);

        async.flushTimers();
      });
    });
  });

  group('socketPingProvider', () {
    test('reports no lag as soon as the device is known to be offline', () async {
      var offline = false;
      final container = await makeContainer(overrides: offlineNetworkOverrides(() => offline));

      await container.read(connectivityChangesProvider.future);

      final client = container.read(socketPoolProvider).currentClient;
      client.connect();
      await client.firstConnection;
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);
      await pumpEventQueue();

      expect(container.read(socketPingProvider(null)).averageLag, isNot(Duration.zero));

      // The network goes away. The socket has yet to notice — its next ping has not even been
      // sent — but the check does, and the indicator must not go on showing a lag measured over a
      // network that is no longer there.
      offline = true;
      FakeConnectivity.controller.add([ConnectivityResult.none]);
      await pumpEventQueue();

      expect(container.read(isDeviceOnlineProvider), isFalse);
      expect(container.read(socketPingProvider(null)).averageLag, Duration.zero);

      client.close();
    });
  });
}

/// Overrides for a container whose network is entirely down — the connectivity check and the
/// socket alike — for as long as [isOffline] returns true.
Map<ProviderOrFamily, Override> offlineNetworkOverrides(
  bool Function() isOffline, {
  void Function(Uri route)? onSocketAttempt,
}) => {
  httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
    (ref) => FakeHttpClientFactory(
      () => MockClient((request) async {
        if (isOffline()) throw const SocketException('No internet');
        return http.Response('', 200);
      }),
    ),
  ),
  webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
    FakeWebSocketChannelFactory((route) {
      onSocketAttempt?.call(route);
      if (isOffline()) throw const SocketException('No internet');
      return createDefaultFakeWebSocketChannel(route);
    }),
  ),
};

Future<void> testEventEmitted(
  SocketClient socketClient,
  FakeWebSocketChannel fakeChannel,
  String serverMessage,
  Iterable<SocketEvent> eventsToMatch,
) async {
  // start listening to the stream
  final futureExpect = expectLater(socketClient.stream, emitsInOrder(eventsToMatch));

  // server sends the message
  sendServerSocketMessages(defaultSocketUri, [serverMessage]);

  // check that the socket events were emitted in order
  await futureExpect;
}
