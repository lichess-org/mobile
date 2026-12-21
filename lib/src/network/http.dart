import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:cronet_http/cronet_http.dart';
import 'package:cupertino_http/cupertino_http.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart'
    show
        AbortableRequest,
        BaseClient,
        BaseRequest,
        BaseResponse,
        BaseResponseWithUrl,
        Client,
        ClientException,
        Request,
        RequestAbortedException,
        Response,
        StreamedResponse;
import 'package:http/io_client.dart';
import 'package:http/retry.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/bearer.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/log/http_log_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/server_status.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:lichess_mobile/src/utils/riverpod.dart';
import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';

final _logger = Logger('HttpClient');

const _maxCacheSize = 2 * 1024 * 1024;
const _maxDiskCacheSize = 50 * 1024 * 1024;

/// Request header marking a request whose failure is expected and must not pollute the logs.
///
/// The connectivity checks run precisely when the device may be offline, so their requests fail
/// as a matter of course; logging each failure as a warning only buries the records that matter.
/// A request carrying this header is logged at [Level.FINEST] instead. The header is stripped
/// before the request goes out, so it never reaches the server.
const kQuietRequestHeader = 'x-quiet-request';

bool guessIsUnsecureSchemeFromHost(String host) {
  return host.startsWith('localhost') || host.startsWith('10.') || host.startsWith('192.168.');
}

/// Creates a Uri pointing to lichess server with the given unencoded path and query parameters.
Uri lichessUri(String unencodedPath, [Map<String, dynamic>? queryParameters]) =>
    guessIsUnsecureSchemeFromHost(kLichessHost)
    ? Uri.http(kLichessHost, unencodedPath, queryParameters)
    : Uri.https(kLichessHost, unencodedPath, queryParameters);

/// Creates the Uri of the lichess page of the game [id], seen from [orientation] if given.
Uri lichessGameUri(GameId id, {Side? orientation}) =>
    lichessUri(orientation != null ? '/game/$id/${orientation.name}' : '/game/$id');

/// The host of the lichess main server, without the port part.
///
/// Other lichess services, such as the opening explorer, the tablebase or the
/// CDN, are served by different hosts.
final _lichessMainHost = lichessUri('/').host;

/// Creates the appropriate http client for the platform.
///
/// Do not use directly, use [sessionlessClientProvider], [imageClientProvider] or
/// [lichessClientProvider] instead.
class const HttpClientFactory({
  final Client Function(Client client, {required bool diskCache})? wrapper,
}) {
  Client _createClient({Directory? diskCacheDirectory}) {
    const userAgent = 'Lichess Mobile';
    try {
      if (Platform.isAndroid) {
        final engine = CronetEngine.build(
          cacheMode: diskCacheDirectory != null ? .disk : .memory,
          cacheMaxSize: diskCacheDirectory != null ? _maxDiskCacheSize : _maxCacheSize,
          storagePath: diskCacheDirectory?.path,
          userAgent: userAgent,
          enableHttp2: true,
        );
        return CronetClient.fromCronetEngine(engine);
      } else if (Platform.isIOS || Platform.isMacOS) {
        // An ephemeral session never writes its cache to disk.
        final config = diskCacheDirectory != null
            ? URLSessionConfiguration.defaultSessionConfiguration()
            : URLSessionConfiguration.ephemeralSessionConfiguration();
        config
          ..cache = URLCache.withCapacity(
            memoryCapacity: _maxCacheSize,
            diskCapacity: diskCacheDirectory != null ? _maxDiskCacheSize : 0,
            directory: diskCacheDirectory?.uri,
          )
          ..httpAdditionalHeaders = {'User-Agent': userAgent};
        return CupertinoClient.fromSessionConfiguration(config);
      }
    } catch (_) {
      return IOClient(HttpClient()..userAgent = userAgent);
    }
    return IOClient(HttpClient()..userAgent = userAgent);
  }

  /// Creates a client.
  ///
  /// With a [diskCacheDirectory], the client caches the responses on disk in that directory, which
  /// must exist and not be used by any other client. Otherwise it caches them in memory only.
  Client call({Directory? diskCacheDirectory}) {
    final client = _createClient(diskCacheDirectory: diskCacheDirectory);
    return wrapper?.call(client, diskCache: diskCacheDirectory != null) ?? client;
  }
}

/// The global [HttpClientFactory] provider.
///
/// Http clients created by this factory log all requests and responses to the database.
final httpClientFactoryProvider = Provider<HttpClientFactory>((Ref ref) {
  return HttpClientFactory(
    wrapper: (client, {required diskCache}) => wrapWithCallbacks(ref, client, diskCache: diskCache),
  );
});

/// Wraps [client] in the callbacks of the clients created by [httpClientFactoryProvider].
///
/// They log all requests and responses to the database, and tell [ConnectivityChangesNotifier]
/// about every response received.
///
/// [diskCache] tells whether [client] caches its responses on disk, to log which cache served a
/// cached response.
///
/// Exposed so that tests overriding [httpClientFactoryProvider] can still go through them.
@visibleForTesting
Client wrapWithCallbacks(Ref ref, Client client, {bool diskCache = false}) =>
    _RegisterCallbackClient(
      client,
      onRequest: (request) async {
        if (request.method == 'HEAD') return;
        final httpLogStorage = await ref.read(httpLogStorageProvider.future);
        httpLogStorage.save(
          HttpLogEntry(
            httpLogId: request.hashCode.toString(),
            requestDateTime: DateTime.now(),
            requestMethod: request.method,
            requestUrl: request.url,
          ),
        );
      },
      onResponse: (response) async {
        if (ref.mounted && ref.read(connectivityChangesProvider.exists)) {
          ref.read(connectivityChangesProvider.notifier).onHttpResponse(response.request?.url);
        }
        if (response.request != null) {
          final httpLogStorage = await ref.read(httpLogStorageProvider.future);
          httpLogStorage.updateWithResponse(
            response.request!.hashCode.toString(),
            responseCode: response.statusCode,
            responseDateTime: DateTime.now(),
            cache: isCachedResponse(response)
                ? (diskCache ? HttpLogCache.disk : HttpLogCache.memory)
                : null,
          );
        }
      },
      onResponseBody: (response, size) async {
        if (response.request != null) {
          final httpLogStorage = await ref.read(httpLogStorageProvider.future);
          httpLogStorage.updateWithResponseSize(
            response.request!.hashCode.toString(),
            responseSize: size,
          );
        }
      },
      onError: (request, error, [st]) async {
        if (request.method == 'HEAD') return;
        final httpLogStorage = await ref.read(httpLogStorageProvider.future);
        if (error is ClientException) {
          httpLogStorage.updateWithError(request.hashCode.toString(), errorMessage: error.message);
        } else {
          httpLogStorage.updateWithError(
            request.hashCode.toString(),
            errorMessage: error.toString(),
          );
        }
      },
    );

/// Whether [response] was served by the http client cache instead of the network.
///
/// Cronet (Android) tells it, including for a cached response revalidated over the network.
/// The other clients (`cupertino_http` on iOS) don't, so it is guessed from the `Date` header.
@visibleForTesting
bool isCachedResponse(BaseResponse response, {DateTime? now}) {
  if (response is CronetStreamedResponse) return response.wasCached;
  if (response.statusCode != 200) return false;
  final dateHeader = response.headers['date'];
  if (dateHeader == null) return false;
  try {
    final date = HttpDate.parse(dateHeader);
    return (now ?? DateTime.now()).difference(date) > const Duration(seconds: 60);
  } on HttpException catch (_) {
    return false;
  }
}

/// The http client for requests that must not carry the user's session.
///
/// It never adds an Authorization header by itself. Use it for external hosts, and for the requests
/// to the main lichess server that are anonymous or sign themselves with a specific token.
///
/// Only the main lichess server gets the full user agent: see [SessionlessClient].
///
/// Only one instance of this client is created and kept alive for the whole app.
final sessionlessClientProvider = Provider<SessionlessClient>((Ref ref) {
  final preloadedData = ref.read(preloadedDataProvider).requireValue;
  final client = SessionlessClient(
    ref.read(httpClientFactoryProvider)(),
    packageInfo: preloadedData.packageInfo,
    deviceInfo: preloadedData.deviceInfo,
    sri: preloadedData.sri,
  );
  ref.onDispose(() => client.close());
  return client;
}, name: 'SessionlessHttpClientProvider');

/// The http client used to download images, such as flairs or blog and broadcast images.
///
/// It is the same as [sessionlessClientProvider], except that it caches the responses on disk, so
/// the images survive app restarts and are not evicted by other responses. It follows the cache
/// headers of the responses: the lichess CDN serves its assets with a one year max-age.
///
/// Falls back to an in-memory cache if the cache directory could not be created.
///
/// Only one instance of this client is created and kept alive for the whole app.
final imageClientProvider = Provider<SessionlessClient>((Ref ref) {
  final preloadedData = ref.read(preloadedDataProvider).requireValue;
  final client = SessionlessClient(
    ref.read(httpClientFactoryProvider)(diskCacheDirectory: preloadedData.imageCacheDirectory),
    packageInfo: preloadedData.packageInfo,
    deviceInfo: preloadedData.deviceInfo,
    sri: preloadedData.sri,
  );
  ref.onDispose(() => client.close());
  return client;
}, name: 'ImageHttpClientProvider');

/// The http client for the lichess API, acting as the signed in user if there is one.
///
/// This is the client to use for lichess requests, unless they must not depend on the user's
/// session: see [sessionlessClientProvider].
///
/// Only one instance of this client is created and kept alive for the whole app.
final lichessClientProvider = Provider<LichessClient>((Ref ref) {
  final client = LichessClient(
    // Retry just once on 429 Too Many Requests.
    RetryClient(
      ref.read(httpClientFactoryProvider)(),
      retries: 1,
      delay: _defaultDelay,
      when: shouldRetryOn429,
    ),
    ref,
  );
  ref.onDispose(() => client.close());
  return client;
}, name: 'LichessHttpClientProvider');

/// Whether a response should be retried once by [lichessClientProvider].
///
/// Retries on 429 Too Many Requests, except for endpoints which are rate-limited deliberately:
/// - puzzle solve submissions (`POST /api/puzzle/batch/…`) are handled with a back-off by
///   `PuzzleSolveLimiter`, so retrying here only burns a request and delays arming the back-off;
/// - puzzle batch downloads (`GET /api/puzzle/batch/…`) are issued once per puzzle angle, so a
///   retry doubles an already large burst against an endpoint that has just said it is receiving
///   too many requests;
/// - account closing and deletion (`POST /account/close`, `POST /account/delete`) check the
///   password under the password hasher rate limit, so a retry sends the credentials again and
///   counts as another attempt.
/// - player reports (`POST /report`) have a dedicated rate limit shown in the report form.
@visibleForTesting
bool shouldRetryOn429(BaseResponse response) {
  if (response.statusCode != 429) return false;
  final request = response.request;
  if (request == null) return true;
  final path = request.url.path;
  return !path.startsWith('/api/puzzle/batch/') &&
      path != '/account/close' &&
      path != '/account/delete' &&
      !(request.method == 'POST' && path == '/report');
}

Duration _defaultDelay(int retryCount) =>
    const Duration(milliseconds: 900) * math.pow(1.5, retryCount);

final userAgentProvider = Provider<String>((Ref ref) {
  final user = ref.watch(authControllerProvider.select((value) => value?.user));

  return makeUserAgent(
    ref.read(preloadedDataProvider).requireValue.packageInfo,
    ref.read(preloadedDataProvider).requireValue.deviceInfo,
    ref.read(preloadedDataProvider).requireValue.sri,
    user,
  );
});

/// Creates a user-agent string with the app version, build number, and device info and possibly the user ID if a user is logged in.
String makeUserAgent(PackageInfo info, BaseDeviceInfo deviceInfo, String sri, LightUser? user) {
  final base = 'Lichess Mobile/${info.version} as:${user?.id ?? 'anon'} sri:$sri';

  if (deviceInfo is AndroidDeviceInfo) {
    return '$base os:Android/${deviceInfo.version.release} dev:${deviceInfo.model}';
  } else if (deviceInfo is IosDeviceInfo) {
    return '$base os:iOS/${deviceInfo.systemVersion} dev:${deviceInfo.model}';
  }

  return base;
}

/// Downloads a file from the given [url] and saves it to the [file].
///
/// Returns true if the download was successful, false otherwise. A download that fails halfway
/// through leaves nothing behind: the partial file is deleted, so that a later attempt starts from
/// a clean slate instead of finding a file that looks downloaded but is truncated.
Future<bool> downloadFile(
  Client client,
  Uri url,
  File file, {
  int? expectedLength,
  void Function(int received, int length)? onProgress,
}) async {
  _logger.fine('Downloading $url to ${file.path}');

  Future<bool> discard(String reason, [Object? error, StackTrace? stackTrace]) async {
    _logger.warning('Download of $url failed: $reason', error, stackTrace);
    try {
      if (await file.exists()) await file.delete();
    } catch (e, st) {
      _logger.warning('Could not delete the incomplete ${file.path}:', e, st);
    }
    return false;
  }

  final StreamedResponse response;
  try {
    response = await client.send(Request('GET', url));
  } catch (e, st) {
    return await discard('the request failed', e, st);
  }

  if (response.statusCode != 200) {
    // The body is an error page, not the file we asked for.
    await response.stream.drain<void>().catchError((Object _) {});
    return await discard('unexpected status ${response.statusCode}');
  }

  final sink = file.openWrite();

  int received = 0;
  final contentLength = response.contentLength;
  final totalLength = contentLength ?? expectedLength;

  Object? failure;
  StackTrace? failureStackTrace;

  try {
    await response.stream
        .map((s) {
          received += s.length;
          if (totalLength != null && totalLength > 0) {
            onProgress?.call(received, totalLength);
          }
          return s;
        })
        .pipe(sink);
  } catch (e, st) {
    failure = e;
    failureStackTrace = st;
  } finally {
    // Closing the sink is what actually flushes the bytes to disk, so its failure is a download
    // failure, not a detail to log and forget.
    try {
      await sink.flush();
      await sink.close();
    } catch (e, st) {
      failure ??= e;
      failureStackTrace ??= st;
    }
  }

  if (failure != null) {
    return await discard('the file could not be written', failure, failureStackTrace);
  }

  // Fewer bytes than announced means the body was cut short. More is not an error: a client that
  // transparently decompresses the body reports the compressed length here.
  if (contentLength != null && received < contentLength) {
    return await discard('got $received bytes out of $contentLength');
  }

  final int length;
  try {
    length = await file.length();
  } catch (e, st) {
    return await discard('the file could not be read back', e, st);
  }

  if (length != received) {
    return await discard('only $length bytes of $received made it to disk');
  }

  return length > 0;
}

/// A [Client] that intercepts all requests, responses, and errors using the provided callbacks.
///
/// This client wraps around another [Client] and intercepts the requests, responses,
/// and errors, allowing custom handling through the provided callback functions.
///
/// The [onRequest] callback is called before the request is sent.
/// The [onResponse] callback is called after a response is received.
/// The [onResponseBody] callback is called once the response body has been fully received.
/// The [onError] callback is called when an error occurs during the request.
///
///
/// This class is intended for debugging and monitoring purposes.
///
/// See also:
/// - [BaseClient] for the base class.
/// - [Client] for the interface that this class implements.
class _RegisterCallbackClient(
  final Client _inner, {
  final void Function(BaseRequest request)? onRequest,
  final void Function(BaseResponse response)? onResponse,

  /// Called with the size in bytes of the response body, once it has been fully received.
  final void Function(BaseResponse response, int size)? onResponseBody,
  final void Function(BaseRequest request, Object error, [StackTrace? stackTrace])? onError,
}) extends BaseClient {
  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    try {
      onRequest?.call(request);
      final response = await _inner.send(request);
      onResponse?.call(response);
      if (onResponseBody == null) return response;
      var size = 0;
      final stream = response.stream.transform(
        StreamTransformer<List<int>, List<int>>.fromHandlers(
          handleData: (chunk, sink) {
            size += chunk.length;
            sink.add(chunk);
          },
          handleDone: (sink) {
            onResponseBody?.call(response, size);
            sink.close();
          },
        ),
      );
      return _StreamedResponseWithUrl(
        stream,
        response.statusCode,
        url: switch (response) {
          BaseResponseWithUrl(:final url) => url,
          _ => request.url,
        },
        contentLength: response.contentLength,
        request: response.request,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase,
      );
    } catch (error, st) {
      onError?.call(request, error, st);
      rethrow;
    }
  }
}

/// A [StreamedResponse] that keeps the final url of the response it replaces.
class _StreamedResponseWithUrl(
  super.stream,
  super.statusCode, {
  @override required final Uri url,
  super.contentLength,
  super.request,
  super.headers,
  super.isRedirect,
  super.persistentConnection,
  super.reasonPhrase,
}) extends StreamedResponse implements BaseResponseWithUrl;

/// Lichess HTTP client.
///
/// * Requests made with [head], [get], [post], [put], [patch], [delete] that contain
/// only a path (no host or scheme) are automatically routed to the lichess server
/// defined in [kLichessHost]. If the URL already contains a host and scheme, it is
/// used as-is. It does not apply to the low-level [send] method.
/// * Sets the Authorization header when a token has been stored.
/// * Sets the user-agent header with the app version, build number, and device info. If the user is logged in, it also includes the user's id.
/// * Logs all requests and responses with status code >= 400.
/// * When a response has the 401 status, checks if the authUser token is still valid,
/// and deletes the authUser if it's not.
class LichessClient(final Client _inner, final Ref _ref) implements Client {
  static const defaultRequestTimeout = Duration(seconds: 15);

  final PackageInfo _cachedPackageInfo = _ref.read(preloadedDataProvider).requireValue.packageInfo;
  final BaseDeviceInfo _cachedDeviceInfo = _ref.read(preloadedDataProvider).requireValue.deviceInfo;
  final String _cachedSri = _ref.read(preloadedDataProvider).requireValue.sri;

  /// The id of the signed in account, whose token the requests are signed with.
  UserId? get signedInUserId => _ref.read(authControllerProvider)?.user.id;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    final authUser = _ref.read(authControllerProvider);

    if (authUser != null && !request.headers.containsKey('Authorization')) {
      final bearer = signBearerToken(authUser.token);
      request.headers['Authorization'] = 'Bearer $bearer';
    }
    request.headers['User-Agent'] = makeUserAgent(
      _cachedPackageInfo,
      _cachedDeviceInfo,
      _cachedSri,
      authUser?.user,
    );

    final quiet = request.headers.remove(kQuietRequestHeader) != null;

    _logger.log(
      quiet ? Level.FINEST : Level.INFO,
      '${request.method} ${request.url} ${request.headers['User-Agent']}',
    );

    try {
      final response = await _inner.send(request).timeout(defaultRequestTimeout);

      _logIfError(response, quiet: quiet);

      // Only the main server can tell us whether lichess is up: the opening
      // explorer and the tablebase run on their own servers and may well be
      // available while lichess itself is down (and vice versa).
      if (_ref.mounted && request.url.host == _lichessMainHost) {
        _ref.read(serverStatusProvider.notifier).handleHttpResponse(response.statusCode);
      }

      if (response.statusCode == 401 && authUser != null) {
        _ref.read(authControllerProvider.notifier).checkToken(authUser);
      }

      return response;
    } on RequestAbortedException {
      _logger.fine('Request to ${request.url} aborted.');
      rethrow;
    } catch (e, st) {
      _logger.log(quiet ? Level.FINEST : Level.WARNING, 'Request to ${request.url} failed:', e, st);
      rethrow;
    }
  }

  void _logIfError(BaseResponse response, {required bool quiet}) {
    if (response.request != null && response.statusCode >= 400) {
      final request = response.request!;
      final method = request.method;
      final url = request.url;
      _logger.log(
        quiet ? Level.FINEST : Level.WARNING,
        '$method $url responded with status ${response.statusCode} ${response.reasonPhrase}',
      );
    }
  }

  @override
  void close() {
    _inner.close();
  }

  @override
  Future<Response> head(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamed('HEAD', url, headers);

  @override
  Future<Response> get(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamed('GET', url, headers);

  @override
  Future<Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('POST', url, headers, body, encoding);

  @override
  Future<Response> put(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) =>
      _sendUnstreamed('PUT', url, headers, body, encoding);

  @override
  Future<Response> patch(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('PATCH', url, headers, body, encoding);

  @override
  Future<Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('DELETE', url, headers, body, encoding);

  @override
  Future<String> read(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response.body;
  }

  @override
  Future<Uint8List> readBytes(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response.bodyBytes;
  }

  /// Sends a non-streaming [Request] and returns a non-streaming [Response].
  Future<Response> _sendUnstreamed(
    String method,
    Uri url,
    Map<String, String>? headers, [
    Object? body,
    Encoding? encoding,
  ]) async {
    final request = Request(method, _resolveLichessUri(url));

    if (headers != null) request.headers.addAll(headers);
    if (encoding != null) request.encoding = encoding;
    if (body != null) {
      if (body is String) {
        request.body = body;
      } else if (body is List) {
        request.bodyBytes = body.cast<int>();
      } else if (body is Map) {
        request.bodyFields = body.cast<String, String>();
      } else {
        throw ArgumentError('Invalid request body "$body".');
      }
    }

    return await Response.fromStream(await send(request));
  }
}

/// HTTP client that does not use the session of the signed in user.
///
/// * Sets the user-agent header. The main lichess server gets the app version, the SRI and the device
/// info. Any other host gets the app version only, because the SRI identifies the installation.
/// * Logs all requests and responses with status code >= 400.
class SessionlessClient(
  final Client _inner, {
  required PackageInfo packageInfo,
  required BaseDeviceInfo deviceInfo,
  required String sri,
}) implements Client {
  final String _lichessUserAgent = makeUserAgent(packageInfo, deviceInfo, sri, null);
  final String _externalUserAgent = 'Lichess Mobile/${packageInfo.version}';

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    request.headers['User-Agent'] = request.url.host == _lichessMainHost
        ? _lichessUserAgent
        : _externalUserAgent;

    final quiet = request.headers.remove(kQuietRequestHeader) != null;

    _logger.log(
      quiet ? Level.FINEST : Level.INFO,
      '${request.method} ${request.url} ${request.headers['User-Agent']}',
    );

    try {
      final response = await _inner.send(request);

      _logIfError(response, quiet: quiet);

      return response;
    } on RequestAbortedException {
      _logger.fine('Request to ${request.url} aborted.');
      rethrow;
    } catch (e, st) {
      _logger.log(quiet ? Level.FINEST : Level.WARNING, 'Request to ${request.url} failed:', e, st);
      rethrow;
    }
  }

  void _logIfError(BaseResponse response, {required bool quiet}) {
    if (response.request != null && response.statusCode >= 400) {
      final request = response.request!;
      final method = request.method;
      final url = request.url;
      _logger.log(
        quiet ? Level.FINEST : Level.WARNING,
        '$method $url responded with status ${response.statusCode} ${response.reasonPhrase}',
      );
    }
  }

  @override
  void close() {
    _inner.close();
  }

  @override
  Future<Response> head(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamed('HEAD', url, headers);

  @override
  Future<Response> get(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamed('GET', url, headers);

  @override
  Future<Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('POST', url, headers, body, encoding);

  @override
  Future<Response> put(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) =>
      _sendUnstreamed('PUT', url, headers, body, encoding);

  @override
  Future<Response> patch(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('PATCH', url, headers, body, encoding);

  @override
  Future<Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('DELETE', url, headers, body, encoding);

  @override
  Future<String> read(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response.body;
  }

  @override
  Future<Uint8List> readBytes(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response.bodyBytes;
  }

  /// Sends a non-streaming [Request] and returns a non-streaming [Response].
  Future<Response> _sendUnstreamed(
    String method,
    Uri url,
    Map<String, String>? headers, [
    Object? body,
    Encoding? encoding,
  ]) async {
    final request = Request(method, url);

    if (headers != null) request.headers.addAll(headers);
    if (encoding != null) request.encoding = encoding;
    if (body != null) {
      if (body is String) {
        request.body = body;
      } else if (body is List) {
        request.bodyBytes = body.cast<int>();
      } else if (body is Map) {
        request.bodyFields = body.cast<String, String>();
      } else {
        throw ArgumentError('Invalid request body "$body".');
      }
    }

    return await Response.fromStream(await send(request));
  }
}

/// An exception thrown when the server responds with a status code >= 400.
class ServerException(
  final int statusCode,
  super.message,
  Uri super.url,
  final Map<String, dynamic>? jsonError,
) extends ClientException;

/// Throws an error if [response] is not successful.
void _checkResponseSuccess(Uri url, Response response) {
  if (response.statusCode < 400) return;
  var message = 'Request to $url failed with status ${response.statusCode}';
  Map<String, dynamic>? jsonError;
  if (response.body.isNotEmpty) {
    try {
      final json = jsonDecode(response.body);
      if (json is Map<String, dynamic>) {
        jsonError = json;
        if (json.containsKey('error')) {
          message = '$message: ${json['error']}';
        }
      }
    } catch (_) {
      message = '$message: ${response.body}';
    }
  }
  throw ServerException(response.statusCode, message, url, jsonError);
}

/// Resolves a [url] without a host, such as `Uri(path: '/api/account')`, against the lichess server.
Uri _resolveLichessUri(Uri url) =>
    url.host.isNotEmpty ? url : lichessUri(url.path, url.hasQuery ? url.queryParameters : null);

extension ClientExtension on Client {
  /// Sends an HTTP POST request with the given headers and body to the given URL and read response body.
  ///
  /// Returns a Future that completes to the body of the response as a string.
  /// Throws a [ServerException] if the response doesn't have a success status code.
  Future<String> postRead(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    final response = await post(url, headers: headers, body: body, encoding: encoding);
    _checkResponseSuccess(url, response);
    return response.body;
  }

  /// Sends an HTTP GET request with the given headers to the given URL and returns a [Future<Response>] that completes to the response.
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  Future<Response> readResponse(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response;
  }

  /// Sends an HTTP DELETE request with the given headers and body to the given URL and read response body.
  ///
  /// Returns a Future that completes to the body of the response as a string.
  /// Throws a [ServerException] if the response doesn't have a success status code.
  Future<String> deleteRead(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    final response = await delete(url, headers: headers, body: body, encoding: encoding);
    _checkResponseSuccess(url, response);
    return response.body;
  }

  /// Sends an HTTP GET request with the given headers to the given URL and
  /// returns a Future that completes to the body of the response as a JSON object
  /// mapped to [T].
  ///
  /// The request is aborted when [abortTrigger] completes, throwing a [RequestAbortedException].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<T> readJson<T>(
    Uri url, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) mapper,
    Future<void>? abortTrigger,
  }) async {
    final request = AbortableRequest('GET', _resolveLichessUri(url), abortTrigger: abortTrigger);
    if (headers != null) request.headers.addAll(headers);
    final response = await Response.fromStream(await send(request));
    _checkResponseSuccess(url, response);
    final json = jsonUtf8Decoder.convert(response.bodyBytes);
    if (json is! Map<String, dynamic>) {
      _logger.severe('Could not read JSON object as $T: expected an object.');
      throw ClientException('Could not read JSON object as $T: expected an object.', url);
    }
    try {
      return mapper(json);
    } catch (e, st) {
      _logger.severe('Could not read JSON object as $T:', e, st);
      throw ClientException('Could not read JSON object as $T: $e\n$st', url);
    }
  }

  /// Sends an HTTP GET request with the given headers to the given URL and
  /// returns a Future that completes to the body of the response as a JSON list
  /// of objects mapped to [T].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<IList<T>> readJsonList<T>(
    Uri url, {
    Map<String, String>? headers,
    required T? Function(Map<String, dynamic>) mapper,
  }) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    final json = jsonUtf8Decoder.convert(response.bodyBytes);
    if (json is! List<dynamic>) {
      _logger.severe('Could not read JSON object as List: expected a list.');
      throw ClientException('Could not read JSON object as List: expected a list.', url);
    }

    final List<T> list = [];
    for (final e in json) {
      if (e is! Map<String, dynamic>) {
        _logger.severe('Could not read JSON object as $T: expected an object.');
        throw ClientException('Could not read JSON object as $T: expected an object.', url);
      }
      try {
        final mapped = mapper(e);
        if (mapped != null) {
          list.add(mapped);
        }
      } catch (e, st) {
        _logger.severe('Could not read JSON object as $T:', e, st);
        throw ClientException('Could not read JSON object as $T: $e', url);
      }
    }
    return IList(list);
  }

  /// Sends an HTTP GET request with the given headers to the given URL and
  /// returns a Future that completes to the body of the response as a ND-JSON
  /// list of objects mapped to [T].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<IList<T>> readNdJsonList<T>(
    Uri url, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) mapper,
  }) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return _readNdJsonList(response, mapper);
  }

  /// Sends an HTTP GET request with the given headers to the given URL and
  /// returns a Future that completes to the stream of the response as a ND-JSON
  /// object mapped to T.
  ///
  /// The request is aborted when [abortTrigger] completes, throwing a [RequestAbortedException].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<Stream<T>> readNdJsonStream<T>(
    Uri url, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) mapper,
    Future<void>? abortTrigger,
  }) async {
    final request = AbortableRequest('GET', _resolveLichessUri(url), abortTrigger: abortTrigger);
    if (headers != null) request.headers.addAll(headers);
    final response = await send(request);
    if (response.statusCode >= 400) {
      var message = 'Request to $url failed with status ${response.statusCode}';
      if (response.reasonPhrase != null) {
        message = '$message: ${response.reasonPhrase}';
      }
      throw ServerException(response.statusCode, '$message.', url, null);
    }
    try {
      return response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .where((e) => e.isNotEmpty)
          .map((e) => mapper(jsonDecode(e) as Map<String, dynamic>));
    } catch (e, st) {
      _logger.severe('Could not read nd-json object as $T.', e, st);
      throw ClientException('Could not read nd-json object as $T: $e', url);
    }
  }

  /// Sends an HTTP POST request with the given headers and body to the given URL and
  /// returns a Future that completes to the body of the response as a JSON object
  /// mapped to [T].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<T> postReadJson<T>(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    required T Function(Map<String, dynamic>) mapper,
  }) async {
    final response = await post(url, headers: headers, body: body, encoding: encoding);
    _checkResponseSuccess(url, response);
    final json = jsonUtf8Decoder.convert(response.bodyBytes);
    if (json is! Map<String, dynamic>) {
      _logger.severe('Could not read json object as $T: expected an object.');
      throw ClientException('Could not read json object as $T: expected an object.', url);
    }
    try {
      return mapper(json);
    } catch (e, st) {
      _logger.severe('Could not read json as $T:', e, st);
      throw ClientException('Could not read json as $T: $e', url);
    }
  }

  /// Sends an HTTP POST request with the given headers and body to the given URL and
  /// returns a Future that completes to the body of the response as a JSON list
  /// of objects mapped to [T].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<IList<T>> postReadNdJsonList<T>(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    required T Function(Map<String, dynamic>) mapper,
  }) async {
    final response = await post(url, headers: headers, body: body, encoding: encoding);
    _checkResponseSuccess(url, response);
    return _readNdJsonList(response, mapper);
  }

  IList<T> _readNdJsonList<T>(Response response, T Function(Map<String, dynamic>) mapper) {
    try {
      return IList(
        LineSplitter.split(utf8.decode(response.bodyBytes))
            .where((e) => e.isNotEmpty && e != '\n')
            .map((e) {
              final json = jsonDecode(e) as Map<String, dynamic>;
              return mapper(json);
            }),
      );
    } catch (e, st) {
      _logger.severe('Could not read nd-json objects as List<$T>.', e, st);
      throw ClientException(
        'Could not read nd-json objects as List<$T>: $e',
        response.request?.url,
      );
    }
  }
}

extension ClientRefExtension on Ref {
  /// Runs [fn] with a [LichessClient].
  Future<T> withClient<T>(Future<T> Function(LichessClient) fn) async {
    final client = read(lichessClientProvider);
    return await fn(client);
  }

  /// Runs [fn] with a [LichessClient] and keeps the provider alive for [duration].
  ///
  /// This is primarily used for caching network requests in a [FutureProvider].
  ///
  /// If [fn] throws with a [ServerException], the provider is kept alive as we don't want to retry
  /// server errors immediately.
  ///
  /// The response may be that of the signed in account, so the provider runs [fn] again when the
  /// user signs in to, out of, or switches to another account.
  Future<U> withClientCacheFor<U>(Future<U> Function(LichessClient) fn, Duration duration) async {
    _watchSignedInAccount();
    final link = cacheFor(duration);
    final client = read(lichessClientProvider);
    try {
      return await fn(client);
    } on ServerException {
      rethrow;
    } on Exception {
      link.close();
      rethrow;
    }
  }

  /// Runs [fn] with the [Aggregator] and keeps the provider alive for [duration].
  ///
  /// This is primarily used for caching network requests in a [FutureProvider].
  ///
  /// If [fn] throws with a [ServerException], the provider is kept alive as we don't want to retry
  /// server errors immediately.
  ///
  /// Like [withClientCacheFor], the provider runs [fn] again when the signed in account changes.
  Future<U> withAggregatorCacheFor<U>(
    Future<U> Function(LichessClient, Aggregator) fn,
    Duration duration,
  ) async {
    _watchSignedInAccount();
    final link = cacheFor(duration);
    final client = read(lichessClientProvider);
    final aggregator = read(aggregatorProvider);
    try {
      return await fn(client, aggregator);
    } on ServerException {
      rethrow;
    } on Exception {
      link.close();
      rethrow;
    }
  }

  void _watchSignedInAccount() {
    watch(authControllerProvider.select((authUser) => authUser?.user.id));
  }
}
