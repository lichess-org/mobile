import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart' show Variant;
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';

final openingExplorerProvider = AsyncNotifierProvider.autoDispose
    .family<
      OpeningExplorer,
      ({OpeningExplorerEntry entry, bool isIndexing})?,
      ({String fen, Variant variant})
    >((request) => OpeningExplorer(request.fen, request.variant), name: 'OpeningExplorerProvider');

class OpeningExplorer(final String fen, final Variant variant)
    extends AsyncNotifier<({OpeningExplorerEntry entry, bool isIndexing})?> {
  StreamSubscription<OpeningExplorerEntry>? _openingExplorerSubscription;

  @override
  Future<({OpeningExplorerEntry entry, bool isIndexing})?> build() async {
    final abort = Completer<void>();
    ref.onDispose(() {
      abort.complete();
      _openingExplorerSubscription?.cancel();
    });

    final prefs = ref.watch(openingExplorerPreferencesProvider);
    final isLoggedIn = ref.watch(isLoggedInProvider);
    final db = prefs.effectiveDb(isLoggedIn: isLoggedIn, variant: variant);
    final repository = ref.read(openingExplorerRepositoryProvider);
    switch (db) {
      case null:
        return null;
      case OpeningDatabase.master:
        final openingExplorer = await repository.getMasterDatabase(
          fen,
          since: prefs.masterDb.since,
          until: prefs.masterDb.until,
          abortTrigger: abort.future,
        );
        return (entry: openingExplorer, isIndexing: false);
      case OpeningDatabase.lichess:
        final openingExplorer = await repository.getLichessDatabase(
          fen,
          variant: variant,
          speeds: prefs.lichessDb.speeds,
          ratings: prefs.lichessDb.ratings,
          since: prefs.lichessDb.since,
          until: prefs.lichessDb.until,
          abortTrigger: abort.future,
        );
        return (entry: openingExplorer, isIndexing: false);
      case OpeningDatabase.player:
        final openingExplorerStream = await repository.getPlayerDatabase(
          fen,
          variant: variant,
          // null check handled by widget
          usernameOrId: prefs.playerDb.username!,
          color: prefs.playerDb.side,
          speeds: prefs.playerDb.speeds,
          gameModes: prefs.playerDb.gameModes,
          since: prefs.playerDb.since,
          until: prefs.playerDb.until,
          abortTrigger: abort.future,
        );

        _openingExplorerSubscription = openingExplorerStream.listen(
          (openingExplorer) => state = AsyncValue.data((entry: openingExplorer, isIndexing: true)),
          onDone: () => state.value != null
              ? state = AsyncValue.data((entry: state.value!.entry, isIndexing: false))
              : state = AsyncValue.error(
                  'No opening explorer data returned for player ${prefs.playerDb.username}',
                  StackTrace.current,
                ),
        );
        return null;
    }
  }
}

/// A provider for [OpeningExplorerRepository].
final openingExplorerRepositoryProvider = Provider<OpeningExplorerRepository>((Ref ref) {
  return OpeningExplorerRepository(
    lichessClient: ref.watch(lichessClientProvider),
    sessionlessClient: ref.watch(sessionlessClientProvider),
  );
}, name: 'OpeningExplorerRepositoryProvider');

const _kMasterRequestTimeout = Duration(seconds: 15);

Uri _explorerUri(String path, [Map<String, dynamic>? queryParameters]) =>
    kLichessOpeningExplorerHost.startsWith('localhost') ||
        kLichessOpeningExplorerHost.startsWith('10.') ||
        kLichessOpeningExplorerHost.startsWith('192.168.')
    ? Uri.http(kLichessOpeningExplorerHost, path, queryParameters)
    : Uri.https(kLichessOpeningExplorerHost, path, queryParameters);

/// The master database is public, so its requests go through [sessionlessClient]. The lichess and
/// player databases need the user's token, so theirs go through [lichessClient].
class const OpeningExplorerRepository({
  required final Client lichessClient,
  required final Client sessionlessClient,
}) {
  Future<OpeningExplorerEntry> getMasterDatabase(
    String fen, {
    DateTime? since,
    DateTime? until,
    bool withGames = true,
    Future<void>? abortTrigger,
  }) {
    return sessionlessClient
        .readJson(
          _explorerUri('/masters', {
            'source': 'mobile',
            'fen': fen,
            if (since != null) 'since': since.year.toString(),
            if (until != null) 'until': until.year.toString(),
            if (!withGames) ..._kNoGames,
          }),
          mapper: OpeningExplorerEntry.fromJson,
          abortTrigger: abortTrigger,
        )
        .timeout(_kMasterRequestTimeout);
  }

  Future<OpeningExplorerEntry> getLichessDatabase(
    String fen, {
    required Variant variant,
    required ISet<Speed> speeds,
    required ISet<int> ratings,
    DateTime? since,
    DateTime? until,
    bool withGames = true,
    Future<void>? abortTrigger,
  }) {
    return lichessClient.readJson(
      _explorerUri('/lichess', {
        'source': 'mobile',
        'variant': _openingExplorerVariantKey(variant),
        'fen': fen,
        if (speeds.isNotEmpty) 'speeds': _joinNames(speeds),
        if (ratings.isNotEmpty) 'ratings': ratings.toList(compare: Comparable.compare).join(','),
        if (since != null) 'since': _explorerMonth(since),
        if (until != null) 'until': _explorerMonth(until),
        if (!withGames) ..._kNoGames,
      }),
      mapper: OpeningExplorerEntry.fromJson,
      abortTrigger: abortTrigger,
    );
  }

  Future<Stream<OpeningExplorerEntry>> getPlayerDatabase(
    String fen, {
    required Variant variant,
    required String usernameOrId,
    required Side color,
    required ISet<Speed> speeds,
    required ISet<GameMode> gameModes,
    DateTime? since,
    DateTime? until,
    Future<void>? abortTrigger,
  }) {
    return lichessClient.readNdJsonStream(
      _explorerUri('/player', {
        'source': 'mobile',
        'variant': _openingExplorerVariantKey(variant),
        'fen': fen,
        'player': usernameOrId,
        'color': color.name,
        if (speeds.isNotEmpty) 'speeds': _joinNames(speeds),
        if (gameModes.isNotEmpty) 'modes': _joinNames(gameModes),
        if (since != null) 'since': _explorerMonth(since),
        if (until != null) 'until': _explorerMonth(until),
      }),
      mapper: OpeningExplorerEntry.fromJson,
      abortTrigger: abortTrigger,
    );
  }
}

const _kNoGames = {'topGames': '0', 'recentGames': '0'};

/// Consistent order for more request cache hits.
String _joinNames(ISet<Enum> values) =>
    values.toList(compare: Enum.compareByIndex).map((value) => value.name).join(',');

/// Formats a month in the `YYYY-MM` format expected by the explorer API.
String _explorerMonth(DateTime month) => '${month.year}-${month.month.toString().padLeft(2, '0')}';

// Opening explorer treats imported/custom positions as standard chess.
// Other variants must be explicit or the API falls back to standard data.
String _openingExplorerVariantKey(Variant variant) =>
    variant == Variant.fromPosition ? Variant.standard.name : variant.name;
