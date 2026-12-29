import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/coach/coach.dart';
import 'package:lichess_mobile/src/model/coach/coach_filter.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';

typedef CoachListPage = ({
  IList<CoachPreview> coaches,
  int? nextPage,
  IList<String> languages,
  IList<CoachFilterOption> countries,
});

final coachRepositoryProvider = Provider<CoachRepository>((ref) {
  return CoachRepository(ref.watch(lichessClientProvider));
}, name: 'CoachRepositoryProvider');

class CoachRepository(final LichessClient _client) {
  Future<CoachListPage> getCoaches(CoachFilters filters, {int page = 1}) async {
    final coachPage = await _client.readJson(
      lichessUri('/coach/${filters.language}/${filters.country}/${filters.order.key}', {
        'page': page.toString(),
      }),
      headers: {'Accept': 'application/json'},
      mapper: (json) {
        return (
          coaches: pick(
            json,
            'currentPageResults',
          ).asListOrThrow((p) => CoachPreview.fromPick(p.required())).toIList(),
          nextPage: pick(json, 'nextPage').asIntOrNull(),
          languages: pick(json, 'languages').asListOrEmpty((p) => p.asStringOrThrow()).toIList(),
          countries: pick(json, 'countries')
              .asListOrEmpty(
                (p) => CoachFilterOption(
                  code: p('code').asStringOrThrow(),
                  name: p('name').asStringOrThrow(),
                ),
              )
              .toIList(),
        );
      },
    );

    if (coachPage.coaches.isEmpty) return coachPage;

    final userProfiles = await _getUserProfiles(coachPage.coaches);
    return (
      coaches: coachPage.coaches.map((coach) {
        final profile = userProfiles[coach.user.id.value]?.profile;
        return coach.copyWith(location: profile?.location, country: profile?.country);
      }).toIList(),
      nextPage: coachPage.nextPage,
      languages: coachPage.languages,
      countries: coachPage.countries,
    );
  }

  Future<Map<String, User>> _getUserProfiles(IList<CoachPreview> coaches) async {
    try {
      final users = await _client.postReadNdJsonList(
        lichessUri('/api/users'),
        headers: {'Accept': 'application/x-ndjson'},
        body: coaches.map((coach) => coach.user.id.value).join(','),
        mapper: User.fromServerJson,
      );
      return {for (final user in users) user.id.value: user};
    } on Exception {
      return {};
    }
  }

  Future<CoachProfile> getCoach(String username) {
    return _client.readJson(
      lichessUri('/coach/$username'),
      headers: {'Accept': 'application/json'},
      mapper: (json) => CoachProfile.fromPick(pick(json).required()),
    );
  }
}
