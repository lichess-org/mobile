import 'dart:math';

import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_federation.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_providers.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_player_widget.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_team_screen.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/network_image.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/progression_widget.dart';
import 'package:lichess_mobile/src/widgets/side_indicator.dart';
import 'package:lichess_mobile/src/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

final broadcastTournamentIdProvider = FutureProvider.autoDispose
    .family<BroadcastTournamentId, BroadcastRoundId>((Ref ref, BroadcastRoundId roundId) async {
      return (await ref.watch(broadcastRoundProvider(roundId).future)).tournament.id;
    }, name: 'BroadcastTournamentIdProvider');

/// Returns the year that should be used as the reference point for the
/// player's age display, matching lichess.org behaviour: the year the
/// tournament took place (preferring its end date when known, otherwise its
/// start date). Falls back to the current year only if no dates are known.
int tournamentReferenceYear(BroadcastTournament tournament) {
  final dates = tournament.data.information.dates;
  if (dates == null) {
    return DateTime.now().year;
  }
  return (dates.endsAt ?? dates.startsAt).year;
}

class const BroadcastPlayerResultsScreenLoading({
  required final BroadcastRoundId roundId,
  final BroadcastPlayer? player,
  required final String playerId,
}) extends ConsumerWidget {
  static Route<dynamic> buildRoute(
    BroadcastRoundId roundId,
    String playerId, {
    BroadcastPlayer? player,
  }) {
    return buildScreenRoute(
      screen: BroadcastPlayerResultsScreenLoading(
        roundId: roundId,
        player: player,
        playerId: playerId,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentId = ref.watch(broadcastTournamentIdProvider(roundId));

    return switch (tournamentId) {
      AsyncData(value: final tournamentId) => BroadcastPlayerResultsScreen(
        tournamentId: tournamentId,
        player: player,
        playerId: playerId,
      ),
      AsyncError(:final error) => PlatformScaffold(
        appBar: const PlatformAppBar(title: Text('')),
        body: Center(child: Text('Cannot load round data: $error')),
      ),
      _ => const PlatformScaffold(
        appBar: PlatformAppBar(title: Text('')),
        body: Center(child: CircularProgressIndicator.adaptive()),
      ),
    };
  }
}

class const BroadcastPlayerResultsScreen({
  required final BroadcastTournamentId tournamentId,
  final BroadcastPlayer? player,
  required final String playerId,
}) extends ConsumerWidget {
  static Route<dynamic> buildRoute(
    BroadcastTournamentId tournamentId,
    BroadcastPlayer player,
    String playerId,
  ) {
    return buildScreenRoute(
      screen: BroadcastPlayerResultsScreen(
        tournamentId: tournamentId,
        player: player,
        playerId: playerId,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(_playerAndTournamentProvider((tournamentId, playerId)));

    final displayPlayer =
        player ??
        switch (asyncData) {
          AsyncData(value: final data) => data.$1.playerWithOverallResult.player,
          _ => null,
        };

    final playerResults = asyncData.value?.$1;
    final fideId = playerResults?.playerWithOverallResult.player.fideId;
    final isFollowing = fideId != null
        ? ref.watch(_followingOverrideProvider(fideId)) ?? playerResults?.isFollowing
        : null;

    return PlatformScaffold(
      appBar: PlatformAppBar(
        // A long title, next to the actions.
        centerTitle: false,
        routeTitle: displayPlayer?.name,
        title: displayPlayer != null
            ? BroadcastPlayerWidget(player: displayPlayer, showFederation: false, showRating: false)
            : const SizedBox.shrink(),
        actions: [
          if (fideId != null && isFollowing != null)
            SemanticIconButton(
              icon: Icon(isFollowing ? Icons.star : Icons.star_border),
              semanticsLabel: isFollowing ? context.l10n.unfollow : context.l10n.follow,
              onPressed: () async {
                final newValue = !isFollowing;
                final override = ref.read(_followingOverrideProvider(fideId).notifier);
                override.state = newValue;
                try {
                  await ref.read(broadcastRepositoryProvider).setFollowingPlayer(fideId, newValue);
                } catch (e, st) {
                  // TODO: remove, temporary logging to debug FIDE player follow errors.
                  debugPrint('Could not update the follow status of $fideId: $e\n$st');
                  if (!context.mounted) return;
                  override.state = !newValue;
                  showSnackBar(
                    context,
                    'Could not update the follow status',
                    type: SnackBarType.error,
                  );
                }
              },
            ),
          if (asyncData case AsyncData(value: final data))
            SemanticIconButton(
              icon: const PlatformShareIcon(),
              semanticsLabel: context.l10n.mobileShare,
              onPressed: () {
                final (playerData, tournament) = data;
                final playerId = playerData.playerWithOverallResult.player.id;

                final baseUri = lichessUri(
                  '/broadcast/${tournament.data.slug}/${tournament.data.id}',
                );

                final shareUri = playerId != null
                    ? baseUri.replace(fragment: 'players/$playerId')
                    : baseUri;

                launchShareDialog(context, ShareParams(uri: shareUri));
              },
            ),
        ],
      ),
      body: _Body(tournamentId, playerId),
    );
  }
}

/// The follow status of a player set from the app bar, until the screen is closed.
///
/// The button reacts immediately, without refetching the player. The status is reverted if the
/// request fails.
final _followingOverrideProvider = StateProvider.autoDispose.family<bool?, FideId>(
  (ref, _) => null,
);

final _playerAndTournamentProvider = FutureProvider.autoDispose
    .family<
      (BroadcastPlayerWithGameResults player, BroadcastTournament tournament),
      (BroadcastTournamentId, String)
    >((ref, args) async {
      final (tournamentId, playerId) = args;
      final player = await ref.watch(broadcastPlayerProvider(args).future);
      final tournament = await ref.watch(broadcastTournamentProvider(tournamentId).future);

      return (player, tournament);
    });

class const _Body(final BroadcastTournamentId tournamentId, final String playerId)
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (ref.watch(_playerAndTournamentProvider((tournamentId, playerId)))) {
      case AsyncData(value: final data):
        final (playerWithGameResults, tournament) = data;
        final BroadcastPlayerWithGameResults(:playerWithOverallResult, :games) =
            playerWithGameResults;
        final BroadcastPlayerWithOverallResult(:tieBreaks) = playerWithOverallResult;

        final showRatingDiff = games.any((result) => result.ratingDiff != null);
        final showTCIcon = games.map((g) => g.fideTC).toSet().length > 1;
        final indexWidth = max(8.0 + games.length.toString().length * 10.0, 28.0);

        final gamesSectionHeader = ColoredBox(
          color: ColorScheme.of(context).surfaceDim,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              context.l10n.broadcastGamesThisTournament,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        );

        final itemCount =
            games.length +
            1 + // overall stats
            (tieBreaks != null ? 1 : 0) + // tie-breaks
            1; // games header

        return ListView.builder(
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final gamesStartIndex = itemCount - games.length;

            if (index == 0) {
              return _OverallStatPlayer(
                playerWithGameResults: playerWithGameResults,
                tournament: tournament,
              );
            }
            if (tieBreaks != null) {
              if (index == 1) {
                return _TieBreaksSection(tieBreaks, playerWithOverallResult);
              }
              if (index == 2) {
                return gamesSectionHeader;
              }
            } else {
              if (index == 1) {
                return gamesSectionHeader;
              }
            }

            return _GameResultListTile(
              playerGameResult: games[index - gamesStartIndex],
              tournament: tournament,
              index: index,
              indexWidth: indexWidth,
              showRatingDiff: showRatingDiff,
              showTCIcon: showTCIcon,
            );
          },
        );
      case AsyncError(:final error):
        return Center(child: Text('Cannot load player data: $error'));
      case _:
        return const Center(child: CircularProgressIndicator.adaptive());
    }
  }
}

class const _OverallStatPlayer({
  required final BroadcastPlayerWithGameResults playerWithGameResults,
  required final BroadcastTournament tournament,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final BroadcastPlayerWithGameResults(:playerWithOverallResult, :fideData, :games) =
        playerWithGameResults;
    final birthYear = fideData.birthYear;
    final BroadcastPlayerWithOverallResult(
      :player,
      :score,
      :played,
      :performances,
      :ratingsMap,
      :ratingDiffs,
      :team,
    ) = playerWithOverallResult;
    final BroadcastPlayer(:federation, :fideId) = player;

    final pic = player.fideId != null ? tournament.photos?.get(player.fideId!) : null;

    final statWidth = (MediaQuery.widthOf(context) - Styles.bodyPadding.horizontal - 10 * 2) / 3;
    const cardSpacing = 10.0;

    final picWidth = MediaQuery.widthOf(context) / 3;

    return Padding(
      padding: Styles.bodyPadding,
      child: Column(
        spacing: cardSpacing,
        children: [
          Row(
            children: [
              if (pic != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: HttpNetworkImageWidget(pic.mediumUrl, width: picWidth),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: .spaceAround,
                  children: [
                    if (federation != null)
                      Row(
                        children: [
                          SizedBox(width: 100, child: Text(context.l10n.broadcastFederation)),
                          Expanded(
                            child: Row(
                              children: [
                                Image.asset(federation.flagAsset, height: 12),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    federation.name,
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(height: 1.2),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    if (team != null) ...[
                      GestureDetector(
                        onTap: () {
                          if (tournament.data.showTeamScores == true) {
                            Navigator.of(context)
                                .push(BroadcastTeamScreen.buildRoute(tournament.data.id, team));
                          }
                        },
                        child: Row(
                          children: [
                            SizedBox(width: 100, child: Text(context.l10n.teamTeam)),
                            Expanded(
                              child: Text(team, style: Theme.of(context).textTheme.bodyLarge),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (birthYear != null)
                      Row(
                        children: [
                          SizedBox(width: 100, child: Text(context.l10n.broadcastAge)),
                          Expanded(
                            child: Text(
                              (tournamentReferenceYear(tournament) - birthYear).toString(),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (fideData.ratings.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: cardSpacing,
              children: BroadcastFideTC.values
                  .map((tc) {
                    final rating = fideData.ratings.get(tc);
                    final titleColor = textShade(context, 0.7);
                    final isTournamentTC = tc == tournament.data.information.fideTC;
                    if (rating != null) {
                      return SizedBox(
                        width: statWidth,
                        child: _StatCard(
                          tc.i18nName(context),
                          title: FittedBox(
                            alignment: Alignment.center,
                            fit: BoxFit.scaleDown,
                            child: Row(
                              children: [
                                Icon(tc.icon, size: 16, color: titleColor),
                                const SizedBox(width: 4),
                                Text(
                                  tc.i18nName(context),
                                  style: TextStyle(fontSize: 12, color: titleColor),
                                ),
                              ],
                            ),
                          ),
                          child: Text(
                            rating.toString(),
                            style: TextStyle(
                              fontSize: 16,
                              color: isTournamentTC ? context.lichessColors.brag : null,
                              fontWeight: isTournamentTC ? FontWeight.bold : null,
                            ),
                          ),
                        ),
                      );
                    }
                  })
                  .nonNulls
                  .toList(),
            ),
          if (score != null || performances != null || ratingDiffs != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: cardSpacing,
              children: [
                if (score != null)
                  SizedBox(
                    width: statWidth,
                    child: _StatCard(
                      context.l10n.broadcastScore,
                      value: '${NumberFormat('0.#').format(score)} / $played',
                    ),
                  ),
                if (performances != null)
                  SizedBox(
                    width: statWidth,
                    child: _StatCard(
                      context.l10n.performance,
                      child: Column(
                        mainAxisSize: .min,
                        children: performances
                            .mapTo(
                              (tc, p) => Row(
                                mainAxisAlignment: .center,
                                spacing: 4.0,
                                children: [
                                  if (performances.length > 1) Icon(tc.icon, size: 16),
                                  Text(
                                    '${p.rating}${p.isUncertain ? '?' : ''}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                if (ratingDiffs != null)
                  SizedBox(
                    width: statWidth,
                    child: _StatCard(
                      context.l10n.broadcastRatingDiff,
                      child: Column(
                        mainAxisSize: .min,
                        children: ratingDiffs
                            .mapTo(
                              (tc, diff) => Row(
                                mainAxisAlignment: .center,
                                spacing: 4.0,
                                children: [
                                  if (ratingDiffs.length > 1) Icon(tc.icon, size: 16),
                                  Text(
                                    ratingsMap?.get(tc)?.toString() ?? '',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  ProgressionWidget(diff, fontSize: 16.0),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class const _TieBreaksSection(
  final IList<BroadcastTieBreakDetail> tieBreaks,
  final BroadcastPlayerWithOverallResult player,
) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Container(
            width: double.infinity,
            color: ColorScheme.of(context).surfaceDim,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Tie-breaking', style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
          ...tieBreaks
              .where((t) => t.extendedCode != 'TPR')
              .map(
                (tieBreak) => ListTile(
                  dense: true,
                  title: Text(tieBreak.description),
                  trailing: Text(
                    NumberFormat('0.##').format(tieBreak.points),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class const _GameResultListTile({
  required final BroadcastPlayerGameResult playerGameResult,
  required final BroadcastTournament tournament,
  required final int index,
  required final double indexWidth,
  required final bool showRatingDiff,
  required final bool showTCIcon,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final BroadcastPlayerGameResult(
      :roundId,
      :gameId,
      :color,
      :points,
      :customPoints,
      :ratingDiff,
      :opponent,
      :fideTC,
      :ongoing,
    ) = playerGameResult;
    final BroadcastPlayer(:federation, :rating) = opponent;
    final pic = opponent.fideId != null ? tournament.photos?.get(opponent.fideId!) : null;

    return ListTile(
      tileColor: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      onTap: () {
        Navigator.of(context).push(
          BroadcastGameScreen.buildRoute(
            tournamentId: tournament.data.id,
            roundId: roundId,
            gameId: gameId,
          ),
        );
      },
      leading: ClipRRect(
        borderRadius: Styles.thumbnailBorderRadius,
        child: pic != null
            ? HttpNetworkImageWidget(pic.smallUrl, width: 40, height: 40)
            : opponent.isBot
            ? Image.asset('assets/images/anon-engine.webp', width: 40, height: 40)
            : Image.asset('assets/images/anon-face.webp', width: 40, height: 40),
      ),
      title: BroadcastPlayerWidget(player: opponent, showFederation: false, showRating: false),
      subtitle: federation != null
          ? Row(
              mainAxisSize: .min,
              children: [
                Image.asset(federation.flagAsset, height: 12),
                const SizedBox(width: 5),
                if (rating != null) Text(rating.toString()),
              ],
            )
          : null,
      trailing: SizedBox(
        width: showTCIcon ? 75 : 60,
        child: Row(
          mainAxisSize: .min,
          mainAxisAlignment: .center,
          children: [
            SizedBox(
              width: 30,
              // Rows against the same opponent can show the same text: the round and color tell
              // them apart for screen readers.
              child: Semantics(
                label: [
                  ?tournament.rounds.firstWhereOrNull((round) => round.id == roundId)?.name,
                  if (color == .white) context.l10n.white else context.l10n.black,
                ].join(', '),
                child: Center(child: SideIndicator(side: color, size: 15)),
              ),
            ),
            if (showTCIcon) Icon(fideTC.icon, size: 15),
            SizedBox(
              width: 30,
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .end,
                children: [
                  Row(
                    mainAxisSize: .min,
                    children: [
                      Text(
                        customPoints != null && customPoints != points?.value
                            ? NumberFormat('0.##').format(customPoints)
                            : points?.resultFor(color).resultToString(color) ??
                                  (ongoing ? '*' : ''),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: .bold,
                          color: points?.resultFor(color).colorFor(color, context),
                        ),
                      ),
                    ],
                  ),
                  if (showRatingDiff &&
                      playerGameResult.ratingDiff != null &&
                      playerGameResult.ratingDiff != 0)
                    ProgressionWidget(playerGameResult.ratingDiff!, fontSize: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _StatCard(
  final String stat, {
  final String? value,
  final Widget? child,
  final Widget? title,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StatCard(
      contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      stat,
      value: value,
      title: title,
      child: child,
    );
  }
}
