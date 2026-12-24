import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/tv/live_tv_channels.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';

import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_container.dart';
import 'tv_repository_test.dart' show tvChannelsResponse;

const _connectionDelay = Duration(milliseconds: 100);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final defaultRoute = Uri(path: kDefaultSocketRoute);
  final otherRoute = Uri(path: '/other/socket');

  Future<(ProviderContainer, List<dynamic>)> makeTvContainer({
    Future<String> Function()? getChannels,
  }) async {
    final sentMessages = <dynamic>[];
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) async {
              if (request.url.path != '/api/tv/channels') return http.Response('', 404);
              return http.Response(await getChannels?.call() ?? tvChannelsResponse, 200);
            }),
          );
        }),
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
          DelayedFakeWebSocketChannelFactory(_connectionDelay, (uri) {
            final channel = createDefaultFakeWebSocketChannel(uri);
            channel.sentMessagesExceptPing.listen(sentMessages.add);
            return channel;
          }),
        ),
      },
    );
    return (container, sentMessages);
  }

  Matcher startsWatching() => contains(contains('startWatchingTvChannels'));

  test('watches the channels once connected', () async {
    final (container, sentMessages) = await makeTvContainer();
    container.listen(liveTvChannelsProvider, (_, _) {});

    await Future<void>.delayed(_connectionDelay * 3);

    expect(container.read(liveTvChannelsProvider).value, isNotEmpty);
    expect(sentMessages, startsWatching());
  });

  test('does not watch if it was stopped before the socket connected', () async {
    final (container, sentMessages) = await makeTvContainer();
    container.listen(liveTvChannelsProvider, (_, _) {});
    await Future<void>.delayed(_connectionDelay ~/ 2);

    final pool = container.read(socketPoolProvider);
    expect(pool.currentClient.nbConnectionSuccess, 0);
    container.read(liveTvChannelsProvider.notifier).stopWatching();
    pool.open(otherRoute);
    pool.open(defaultRoute);
    await Future<void>.delayed(_connectionDelay * 3);

    expect(pool.currentClient.nbConnectionSuccess, 1);
    expect(sentMessages, isNot(startsWatching()));

    container.read(liveTvChannelsProvider.notifier).startWatching();
    await Future<void>.delayed(_connectionDelay);
    expect(sentMessages, startsWatching());
  });

  test('does not take the socket if it was stopped while the channels were loading', () async {
    final channels = Completer<String>();
    final (container, sentMessages) = await makeTvContainer(getChannels: () => channels.future);
    container.listen(liveTvChannelsProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);

    final pool = container.read(socketPoolProvider);
    container.read(liveTvChannelsProvider.notifier).stopWatching();
    pool.open(otherRoute);
    channels.complete(tvChannelsResponse);
    await Future<void>.delayed(_connectionDelay * 3);

    expect(pool.currentClient.route, otherRoute);
    expect(sentMessages, isNot(startsWatching()));
  });

  test('ignores the channels requested before it was started again', () async {
    final firstChannels = Completer<String>();
    var requests = 0;
    final (container, sentMessages) = await makeTvContainer(
      getChannels: () => ++requests == 1
          ? firstChannels.future
          : Future.value(tvChannelsResponse.replaceAll('Chessisnotfair', 'NewPlayer')),
    );
    container.listen(liveTvChannelsProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);

    container.read(liveTvChannelsProvider.notifier).stopWatching();
    container.read(liveTvChannelsProvider.notifier).startWatching();
    await Future<void>.delayed(_connectionDelay * 3);
    sentMessages.clear();
    firstChannels.complete(tvChannelsResponse);
    await Future<void>.delayed(_connectionDelay);

    final channels = container.read(liveTvChannelsProvider).requireValue;
    expect(channels[TvChannel.best]?.player.name, 'NewPlayer');
    expect(sentMessages, isEmpty);
  });
}
