import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/coach/youtube_channel.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';

void main() {
  test('does not request a non-YouTube channel host', () async {
    var requestCount = 0;
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) {
              requestCount++;
              throw StateError('Unexpected request to ${request.url}');
            }),
          );
        }),
      },
    );

    final result = await container.read(
      youtubeChannelInfoProvider((
        url: 'https://youtube.com.attacker.test/@coach',
        languageCode: 'en',
      )).future,
    );

    expect(result, isNull);
    expect(requestCount, 0);
  });

  test('fetches metadata only from HTTPS YouTube hosts without following redirects', () async {
    var requestCount = 0;
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) async {
              requestCount++;
              expect(request.url.host, 'www.youtube.com');
              expect(request.url.path, '/@coach');
              expect(request.url.queryParameters['hl'], 'en');
              expect(request.followRedirects, isFalse);
              return http.Response('property="og:title" content="Coach Channel"', 200);
            }),
          );
        }),
      },
    );

    final result = await container.read(
      youtubeChannelInfoProvider((url: 'https://www.youtube.com/@coach', languageCode: 'en'))
          .future,
    );

    expect(requestCount, 1);
    expect(result?.title, 'Coach Channel');
  });
}
