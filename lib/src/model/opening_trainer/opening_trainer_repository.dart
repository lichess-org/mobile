import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/db/openings_database.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';

/// Loads all named openings from the bundled `assets/chess_openings.db`, sorted by ECO and name.
final allOpeningLinesProvider = FutureProvider<IList<OpeningLine>>((Ref ref) async {
  final db = await ref.watch(openingsDatabaseProvider.future);
  final rows = await db.query(
    'openings',
    columns: ['eco', 'name', 'epd', 'pgn', 'uci'],
    orderBy: 'eco ASC, name ASC',
  );
  return [
    for (final row in rows)
      OpeningLine(
        eco: row['eco']! as String,
        name: row['name']! as String,
        epd: row['epd']! as String,
        pgnMoves: row['pgn']! as String,
        uciMoves: row['uci']! as String,
      ),
  ].lock;
}, name: 'AllOpeningLinesProvider');

/// Groups [allOpeningLinesProvider] into sorted [OpeningFamily] clusters.
final openingFamiliesProvider = FutureProvider<IList<OpeningFamily>>((Ref ref) async {
  final lines = await ref.watch(allOpeningLinesProvider.future);
  return groupOpeningFamilies(lines);
}, name: 'OpeningFamiliesProvider');

/// Groups a flat list of [OpeningLine]s by [OpeningLine.familyName].
IList<OpeningFamily> groupOpeningFamilies(IList<OpeningLine> lines) {
  final byFamily = <String, List<OpeningLine>>{};
  for (final line in lines) {
    byFamily.putIfAbsent(line.familyName, () => []).add(line);
  }

  final families = <OpeningFamily>[
    for (final entry in byFamily.entries)
      OpeningFamily(name: entry.key, ecoRange: _ecoRange(entry.value), lines: entry.value.lock),
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  return families.lock;
}

String _ecoRange(List<OpeningLine> lines) {
  if (lines.isEmpty) return '';
  var minEco = lines.first.eco;
  var maxEco = lines.first.eco;
  for (final line in lines.skip(1)) {
    if (line.eco.compareTo(minEco) < 0) minEco = line.eco;
    if (line.eco.compareTo(maxEco) > 0) maxEco = line.eco;
  }
  return minEco == maxEco ? minEco : '$minEco–$maxEco';
}

/// Finds the best matching [OpeningLine] for a game's [openingName] or [epd].
///
/// Prefers exact EPD match (when provided), then exact name match, then case-insensitive prefix or
/// family-name match.
OpeningLine? matchOpeningLine({
  required IList<OpeningLine> lines,
  String? openingName,
  String? fen,
}) {
  if (lines.isEmpty) return null;

  if (fen != null && fen.isNotEmpty) {
    final epd = fen.split(' - ').first.trim();
    final targetEpd = '$epd -';
    for (final line in lines) {
      if (line.epd == targetEpd || line.epd == epd) {
        return line;
      }
    }
  }

  final trimmed = openingName?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  final lower = trimmed.toLowerCase();

  for (final line in lines) {
    if (line.name.toLowerCase() == lower) return line;
  }

  final colonIdx = lower.indexOf(':');
  final familyLower = colonIdx == -1 ? lower : lower.substring(0, colonIdx).trim();

  for (final line in lines) {
    if (line.name.toLowerCase() == familyLower) return line;
  }
  for (final line in lines) {
    if (line.familyName.toLowerCase() == familyLower) return line;
  }

  return null;
}
