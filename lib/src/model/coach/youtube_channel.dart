import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Request, Response;
import 'package:lichess_mobile/src/network/http.dart';

typedef YoutubeChannelInfo = ({
  String? title,
  String? avatarUrl,
  String? subscriberText,
  String? videoCountText,
});

typedef YoutubeChannelParams = ({String url, String languageCode});

final youtubeChannelInfoProvider = FutureProvider.autoDispose
    .family<YoutubeChannelInfo?, YoutubeChannelParams>((ref, params) async {
      final uri = Uri.tryParse(params.url);
      if (uri == null || !_isAllowedYoutubeUri(uri)) return null;

      final client = ref.read(sessionlessClientProvider);
      try {
        final request =
            Request(
                'GET',
                uri.replace(queryParameters: {...uri.queryParameters, 'hl': params.languageCode}),
              )
              ..followRedirects = false
              ..headers.addAll({
                'Accept-Language': params.languageCode,
                'Cookie': 'CONSENT=YES+cb; SOCS=CAI',
              });
        final response = await Response.fromStream(await client.send(request))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) return null;
        return parseYoutubeChannelPage(utf8.decode(response.bodyBytes));
      } catch (_) {
        return null;
      }
    }, name: 'YoutubeChannelInfoProvider');

bool _isAllowedYoutubeUri(Uri uri) {
  final host = uri.host.toLowerCase();
  final isYoutubeHost = host == 'youtube.com' || host.endsWith('.youtube.com');
  return uri.scheme == 'https' && uri.port == 443 && uri.userInfo.isEmpty && isYoutubeHost;
}

YoutubeChannelInfo? parseYoutubeChannelPage(String html) {
  final title =
      RegExp('"channelMetadataRenderer":\\{"title":"([^"]+)"').firstMatch(html)?[1] ??
      RegExp('property="og:title" content="([^"]+)"').firstMatch(html)?[1];
  final avatar = RegExp('"avatar":\\{"thumbnails":\\[\\{"url":"([^"]+)"').firstMatch(html)?[1];
  final headerParts = RegExp(
    '"metadataParts":\\[\\{"text":\\{"content":"([^"]+)"\\},"accessibilityLabel":"[^"]*"\\},\\{"text":\\{"content":"([^"]+)"',
  ).firstMatch(html);
  final subscribers =
      headerParts?[1] ??
      RegExp('"subscriberCountText":\\{.*?"simpleText":"([^"]+)"').firstMatch(html)?[1];
  final videoCount =
      headerParts?[2] ??
      RegExp('"videosCountText":\\{.*?"simpleText":"([^"]+)"').firstMatch(html)?[1];
  if (title == null && subscribers == null && videoCount == null) return null;
  return (
    title: title != null ? _unescape(title) : null,
    avatarUrl: avatar != null ? _unescape(avatar) : null,
    subscriberText: subscribers != null ? _unescape(subscribers) : null,
    videoCountText: videoCount != null ? _unescape(videoCount) : null,
  );
}

String _unescape(String value) {
  return value.replaceAll(r'\/', '/').replaceAll(r'\u0026', '&').replaceAll(r'\u00a0', ' ');
}
