import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_name_tree.dart';
import 'package:lichess_mobile/src/service/opening_service.dart';

/// Loads the local opening-name tree.
final openingNameTreeProvider = FutureProvider.autoDispose<OpeningNameTree>((Ref ref) async {
  final openings = await ref.read(openingServiceProvider).fetchCatalogue();
  return OpeningNameTree.fromOpenings(openings);
}, name: 'OpeningNameTreeProvider');

/// Searches the local opening catalogue using the website-style search behavior.
final openingNameSearchProvider = FutureProvider.autoDispose.family<IList<FullOpening>, String>((
  Ref ref,
  String query,
) {
  return ref.read(openingServiceProvider).searchOpenings(query);
}, name: 'OpeningNameSearchProvider');
