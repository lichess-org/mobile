import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/service/opening_service.dart';

class const FakeOpeningService({
  /// Maps EPD (first 4 fields of FEN) to a [FullOpening].
  final Map<String, FullOpening> openings = const {},
  final Map<String, IList<FullOpening>> searchResults = const {},
}) implements OpeningService {
  @override
  Future<FullOpening?> fetchFromFen(String fen) {
    final epd = fen.split(' ').take(4).join(' ');
    return Future.value(openings[epd]);
  }

  @override
  Future<IList<FullOpening>> searchOpenings(String query) =>
      Future.value(searchResults[query] ?? const IList.empty());

  @override
  Future<IList<FullOpening>> fetchCatalogue() => Future.value(openings.values.toIList());
}
