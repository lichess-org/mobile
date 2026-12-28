import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:logging/logging.dart';

typedef TournamentFilterPrefs = ({
  ISet<Speed> speeds,
  ISet<int?> ratingLimits,
  ISet<Variant> variants,
  String search,
});

/// Local device-wide preferences for the arena tournament list.
abstract final class TournamentFilterStorage {
  static const storageKey = 'preferences.tournamentFilters';
  static final _logger = Logger('TournamentFilterStorage');

  static const TournamentFilterPrefs defaults = (
    speeds: ISetConst({}),
    ratingLimits: ISetConst({}),
    variants: ISetConst({}),
    search: '',
  );

  static TournamentFilterPrefs load() {
    try {
      final stored = LichessBinding.instance.sharedPreferences.getString(storageKey);
      if (stored == null) return defaults;
      final data = jsonDecode(stored) as Map<String, dynamic>;
      final Object? speeds = data['speeds'];
      final Object? limits = data['ratingLimits'];
      final Object? variants = data['variants'];
      final Object? search = data['search'];
      return (
        speeds: ISet(
          Speed.values.where(
            (speed) =>
                speed != Speed.correspondence &&
                speeds is List<Object?> &&
                speeds.contains(speed.name),
          ),
        ),
        ratingLimits: ISet<int?>([
          if (limits is List<Object?>)
            for (final Object? limit in limits)
              if (limit == null)
                null
              else if (limit is int && limit > 0)
                limit,
        ]),
        variants: ISet(
          playSupportedVariants.where(
            (variant) => variants is List<Object?> && variants.contains(variant.name),
          ),
        ),
        search: search is String ? search : '',
      );
    } catch (error, stackTrace) {
      _logger.warning('Could not restore arena filters', error, stackTrace);
      return defaults;
    }
  }

  static Future<void> save(TournamentFilterPrefs prefs) async {
    try {
      await LichessBinding.instance.sharedPreferences.setString(
        storageKey,
        jsonEncode({
          'speeds': prefs.speeds.map((speed) => speed.name).toList(),
          'ratingLimits': prefs.ratingLimits.toList(),
          'variants': prefs.variants.map((variant) => variant.name).toList(),
          'search': prefs.search,
        }),
      );
    } catch (error, stackTrace) {
      _logger.warning('Could not save arena filters', error, stackTrace);
    }
  }
}
