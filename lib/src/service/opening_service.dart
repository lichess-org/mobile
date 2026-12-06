import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/db/openings_database.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_name_key.dart';
import 'package:sqflite/sqflite.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

const kOpeningAllowedVariants = ISetConst({
  Variant.standard,
  Variant.kingOfTheHill,
  Variant.threeCheck,
  Variant.crazyhouse,
});

/// A provider for [OpeningService].
final openingServiceProvider = Provider<OpeningService>((Ref ref) {
  return OpeningService(ref);
}, name: 'OpeningServiceProvider');

class OpeningService(final Ref _ref) {
  static const _searchResultLimit = 32;

  Future<Database> get _db => _ref.read(openingsDatabaseProvider.future);

  Future<List<FullOpening>>? _catalogue;

  Future<FullOpening?> fetchFromFen(String fen) async {
    final db = await _db;
    final epd = '${fen.split(' - ')[0]} -';
    final list = await db.query('openings', where: 'epd = ?', whereArgs: [epd], limit: 1);
    final first = list.firstOrNull;

    if (first != null) {
      return FullOpening(
        eco: first['eco']! as String,
        name: first['name']! as String,
        fen: first['epd']! as String,
        pgnMoves: first['pgn']! as String,
        uciMoves: first['uci']! as String,
      );
    } else {
      return null;
    }
  }

  /// Searches the local opening catalogue using the website's name and notation ranking rules.
  Future<IList<FullOpening>> searchOpenings(String query) async {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) return const IList.empty();

    final openings = await (_catalogue ??= _loadCatalogue());
    final searchQuery = _openingSearchQueryFrom(cleanQuery);
    final matches = <_OpeningSearchMatch>[];
    for (final opening in openings) {
      final score = _scoreOpening(searchQuery, opening);
      if (score != null) matches.add(_OpeningSearchMatch(opening, score));
    }

    // Lila ranks by score alone. Keep that ordering contract without introducing a secondary
    // name/ECO tie-break that would change which results make the 32-item cutoff.
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.take(_searchResultLimit).map((match) => match.opening).toIList();
  }

  /// Returns the deduplicated opening catalogue used by search and the name tree.
  Future<IList<FullOpening>> fetchCatalogue() async =>
      (await (_catalogue ??= _loadCatalogue())).toIList();

  Future<List<FullOpening>> _loadCatalogue() async {
    final db = await _db;
    final rows = await db.query('openings', columns: const ['eco', 'name', 'pgn', 'uci', 'epd']);
    final openingsByKey = <String, FullOpening>{};
    for (final row in rows) {
      final opening = FullOpening(
        eco: row['eco']! as String,
        name: row['name']! as String,
        fen: row['epd']! as String,
        pgnMoves: row['pgn']! as String,
        uciMoves: row['uci']! as String,
      );
      final key = openingNameKey(opening.name);
      final existing = openingsByKey[key];
      if (existing == null || existing.uciMoves.length >= opening.uciMoves.length) {
        openingsByKey[key] = opening;
      }
    }
    return openingsByKey.values.toList(growable: false);
  }
}

class const _OpeningSearchQuery({
  required final String raw,
  required final String numberedPgn,
  required final Set<String> tokens,
}) {
  static const _excludedTokens = {'opening', 'variation'};
}

_OpeningSearchQuery _openingSearchQueryFrom(String query) {
  final normalizedQuery = query.substring(0, query.length < 200 ? query.length : 200);
  final numberedPgn = normalizedQuery
      .replaceAll('.', ' ')
      .split(' ')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty && !RegExp(r'^\d+$').hasMatch(part))
      .toList()
      .slices(2)
      .mapIndexed((index, moves) => '${index + 1}. ${moves.join(' ')}')
      .join(' ');

  final tokens = normalizedQuery
      .split(RegExp('[ _.-]'))
      .map((token) => token.trim())
      .where((token) => token.isNotEmpty)
      .take(6)
      .map(_normalizeOpeningSearchToken)
      .where((token) => token.isNotEmpty)
      .map((token) => token == 'defence' ? 'defense' : token)
      .where((token) => !_OpeningSearchQuery._excludedTokens.contains(token))
      .toSet();

  return _OpeningSearchQuery(raw: normalizedQuery, numberedPgn: numberedPgn, tokens: tokens);
}

String _normalizeOpeningSearchToken(String token) =>
    unorm.nfd(token).toLowerCase().replaceAll(_openingSearchNonAlphanumeric, '');

final _openingSearchNonAlphanumeric = RegExp('[^a-zA-Z0-9]+');

class const _OpeningSearchMatch(final FullOpening opening, final int score);

int? _scoreOpening(_OpeningSearchQuery query, FullOpening opening) {
  final pgnLower = opening.pgnMoves.toLowerCase();
  final uciLower = opening.uciMoves.toLowerCase();
  final nameLower = opening.name.toLowerCase();
  final key = openingNameKey(opening.name);
  final keyLength = key.length;
  final openingTokens = <String>{
    ...key
        .toLowerCase()
        .replaceAll('-', '_')
        .split('_')
        .where((token) => token.isNotEmpty && token != 'opening' && token != 'variation'),
    opening.eco.toLowerCase(),
    ...pgnLower.split(' ').take(6),
  };
  final moveCount = _moveCount(opening);

  if (pgnLower.startsWith(query.raw) ||
      pgnLower.startsWith(query.numberedPgn) ||
      uciLower.startsWith(query.raw) ||
      nameLower.startsWith(query.raw)) {
    final score = query.raw.length * 1000 - moveCount;
    return score > 0 ? score : null;
  }

  var score = 0;
  final remainingTokens = <String>{...query.tokens};
  for (final token in query.tokens) {
    if (openingTokens.contains(token) || openingTokens.contains('${token}s')) {
      remainingTokens.remove(token);
      score += token.length * 100;
    }
  }

  for (final token in remainingTokens) {
    for (final openingToken in openingTokens) {
      if (openingToken.startsWith(token)) {
        score += token.length * 50;
      } else if (openingToken.contains(token)) {
        score += token.length * 20;
      }
    }
  }

  final finalScore = score - keyLength;
  return finalScore > 0 ? finalScore : null;
}

int _moveCount(FullOpening opening) =>
    opening.uciMoves.trim().isEmpty ? 0 : opening.uciMoves.trim().split(RegExp(r'\s+')).length;
