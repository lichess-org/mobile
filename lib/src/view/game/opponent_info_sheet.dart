import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/relation/relation_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository_providers.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/lichess_assets.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/view/user/user_profile.dart';
import 'package:lichess_mobile/src/view/user/user_stat_cards.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/network_image.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Accounts younger than this threshold display a subtle "NEW" badge.
const kNewAccountThreshold = Duration(days: 30);

/// Whether [createdAt] qualifies as a newly created account.
bool isNewAccount(DateTime? createdAt, {DateTime? now}) {
  if (createdAt == null) return false;
  return (now ?? DateTime.now()).difference(createdAt) < kNewAccountThreshold;
}

/// Formats a crosstable score (e.g. `3.5` -> `'3½'`).
String formatCrosstableScore(double score) {
  final integerPart = score.truncate();
  final decimalPart = score - integerPart;

  return integerPart == 0 && decimalPart == 0.5
      ? '½'
      : '$integerPart${decimalPart == 0.5 ? '½' : ''}';
}

/// Formats an account age relative to [now] concisely (e.g. `7 yrs`, `4 mos`, `12 days`).
String formatAccountAge(DateTime createdAt, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(createdAt);
  if (diff.inDays >= 365) {
    final years = diff.inDays ~/ 365;
    return '$years ${years == 1 ? 'yr' : 'yrs'}';
  }
  if (diff.inDays >= 30) {
    final months = diff.inDays ~/ 30;
    return '$months ${months == 1 ? 'mo' : 'mos'}';
  }
  final days = diff.inDays.clamp(0, 29);
  return '$days ${days == 1 ? 'day' : 'days'}';
}

/// Bottom sheet displaying rich opponent information during a game without leaving the board.
///
/// Reuses [userProvider] (typically already fetched for the inline player bar) and [crosstable],
/// while lazily fetching [userPerfStatsProvider] only when this sheet opens.
class const OpponentInfoBottomSheet({
  required final LightUser lightUser,
  required final Perf perf,
  required final NavigatorState navigator,
  final Crosstable? crosstable,
  final UserId? otherUserId,
  final bool? isOnline,
  final bool compareAsMe = false,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<OpponentInfoBottomSheet> createState() => _OpponentInfoBottomSheetState();
}

class _OpponentInfoBottomSheetState() extends ConsumerState<OpponentInfoBottomSheet> {
  bool _isActionLoading = false;
  bool _bioExpanded = false;

  Future<void> _runRelationAction(Future<void> Function() action) async {
    if (_isActionLoading) return;
    setState(() => _isActionLoading = true);
    try {
      await action();
      ref.invalidate(userProvider(widget.lightUser.id));
      ref.invalidate(followingProvider);
    } catch (_) {
      if (mounted) {
        showSnackBar(context, context.l10n.mobileSomethingWentWrong, type: .error);
      }
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider(widget.lightUser.id));
    final perfStatsAsync = ref.watch(userPerfStatsProvider((widget.lightUser.id, widget.perf)));
    final authUser = ref.watch(authControllerProvider);

    final user = userAsync.value;
    final displayLightUser =
        user?.lightUser.copyWith(isOnline: widget.isOnline) ??
        widget.lightUser.copyWith(isOnline: widget.isOnline);
    final isSelf = authUser != null && authUser.user.id == widget.lightUser.id;
    final effectiveCompareUserId = widget.compareAsMe && !isSelf
        ? (authUser?.user.id ?? widget.otherUserId)
        : widget.otherUserId;

    return BottomSheetScrollableContainer(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        _OpponentSheetHeader(lightUser: displayLightUser, user: user, isOnline: widget.isOnline),
        const SizedBox(height: 12),
        if (user == null)
          switch (userAsync) {
            AsyncError() => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Could not load player profile.',
                style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
              ),
            ),
            _ => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator.adaptive()),
            ),
          }
        else ...[
          if (user.createdAt != null || user.playTime != null) ...[
            _AccountMetaCard(user: user),
            const SizedBox(height: 12),
          ],
          if (user.profile?.bio != null && user.profile!.bio!.trim().isNotEmpty) ...[
            _CollapsibleBioCard(
              bio: user.profile!.bio!,
              expanded: _bioExpanded,
              onToggle: () => setState(() => _bioExpanded = !_bioExpanded),
            ),
            const SizedBox(height: 12),
          ],
          if (_hasOfficialRatings(user)) ...[
            _OfficialRatingsSection(user: user),
            const SizedBox(height: 12),
          ],
          if (widget.crosstable != null &&
              widget.crosstable!.nbGames > 0 &&
              effectiveCompareUserId != null) ...[
            _HeadToHeadCard(
              crosstable: widget.crosstable!,
              playerId: widget.lightUser.id,
              otherUserId: effectiveCompareUserId,
              compareAsMe: widget.compareAsMe,
              isSelf: isSelf,
            ),
            const SizedBox(height: 12),
          ],
          if (user.count != null && user.count!.all > 0) ...[
            Theme(
              data: Theme.of(
                context,
              ).copyWith(cardTheme: Theme.of(context).cardTheme.copyWith(margin: EdgeInsets.zero)),
              child: GameResultsCard(
                total: user.count!.all,
                won: user.count!.win,
                drawn: user.count!.draw,
                lost: user.count!.loss,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _OtherRatingsCard(user: user, currentPerf: widget.perf),
          const SizedBox(height: 12),
          _CurrentPerfDeepStatsCard(perf: widget.perf, perfStatsAsync: perfStatsAsync),
          if (user.profile?.links != null && user.profile!.links!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SocialLinksCard(user: user),
          ],
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: () {
              Navigator.of(context).pop();
              widget.navigator.push(UserOrProfileScreen.buildRoute(displayLightUser));
            },
            icon: const Icon(Icons.person_outline),
            label: Text(context.l10n.profile),
          ),
        ),
        if (authUser != null && !isSelf && user != null) ...[
          const SizedBox(height: 8),
          Wrap(
            alignment: .center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (user.followable == true && user.following != true)
                OutlinedButton.icon(
                  onPressed: _isActionLoading
                      ? null
                      : () => _runRelationAction(
                          () => ref.read(relationRepositoryProvider).follow(user.id),
                        ),
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text(context.l10n.follow),
                )
              else if (user.following == true)
                OutlinedButton.icon(
                  onPressed: _isActionLoading
                      ? null
                      : () => _runRelationAction(
                          () => ref.read(relationRepositoryProvider).unfollow(user.id),
                        ),
                  icon: const Icon(Icons.person_remove_outlined, size: 18),
                  label: Text(context.l10n.unfollow),
                ),
              if (user.following != true && user.blocking != true)
                OutlinedButton.icon(
                  onPressed: _isActionLoading
                      ? null
                      : () => _runRelationAction(
                          () => ref.read(relationRepositoryProvider).block(user.id),
                        ),
                  icon: const Icon(Icons.block_outlined, size: 18),
                  label: Text(context.l10n.block),
                )
              else if (user.blocking == true)
                OutlinedButton.icon(
                  onPressed: _isActionLoading
                      ? null
                      : () => _runRelationAction(
                          () => ref.read(relationRepositoryProvider).unblock(user.id),
                        ),
                  icon: const Icon(Icons.block_outlined, size: 18),
                  label: Text(context.l10n.unblock),
                ),
              OutlinedButton.icon(
                onPressed: () {
                  launchUrl(
                    lichessUri('/report', {'username': user.id, 'login': authUser.user.id}),
                  );
                },
                icon: const Icon(Icons.report_problem_outlined, size: 18),
                label: Text(context.l10n.reportXToModerators(user.username)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

bool _hasOfficialRatings(User user) {
  final profile = user.profile;
  if (profile == null) return false;
  return profile.fideRating != null ||
      profile.uscfRating != null ||
      profile.ecfRating != null ||
      profile.rcfRating != null ||
      profile.cfcRating != null ||
      profile.dsbRating != null;
}

class const _OpponentSheetHeader({
  required final LightUser lightUser,
  required final User? user,
  required final bool? isOnline,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isNew = isNewAccount(user?.createdAt);
    final profile = user?.profile;
    final statusText = isOnline == true
        ? context.l10n.online
        : user?.seenAt != null
        ? context.l10n.lastSeenActive(relativeDate(context.l10n, user!.seenAt!))
        : null;

    return Column(
      crossAxisAlignment: .start,
      children: [
        Row(
          crossAxisAlignment: .center,
          children: [
            if (lightUser.isPatron) ...[
              PatronIcon(size: 20, color: lightUser.patronColor),
              const SizedBox(width: 6),
            ],
            if (lightUser.title != null) ...[
              Text(
                lightUser.title!,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: lightUser.isBot ? null : FontWeight.bold,
                  color: lightUser.isBot ? context.lichessColors.fancy : context.lichessColors.brag,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                lightUser.name,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            if (lightUser.flair != null) ...[
              const SizedBox(width: 6),
              HttpNetworkImageWidget(
                lichessFlairSrc(lightUser.flair!),
                errorBuilder: (_, _, _) => kEmptyWidget,
                width: 20,
                height: 20,
              ),
            ],
            if (user?.isBot == true && user?.verified == true) ...[
              const SizedBox(width: 6),
              Tooltip(
                message: 'Verified bot',
                child: Icon(Icons.verified, size: 18, color: context.lichessColors.green),
              ),
            ],
            if (isNew) ...[const SizedBox(width: 6), const NewAccountPill()],
          ],
        ),
        if (profile?.realName != null && profile!.realName!.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(profile.realName!, style: Styles.subtitle),
        ],
        if (profile?.country != null || profile?.location != null) ...[
          const SizedBox(height: 6),
          Location(profile: profile!),
        ],
        if (statusText != null) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisSize: .min,
            children: [
              ConnectedIcon(
                isConnected: isOnline == true,
                shouldShowIsOnGameLabels: true,
                size: 12,
              ),
              const SizedBox(width: 6),
              Text(
                statusText,
                style: TextStyle(fontSize: 13, color: textShade(context, Styles.subtitleOpacity)),
              ),
            ],
          ),
        ],
        if (user?.tosViolation == true) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: context.lichessColors.red.withValues(alpha: 0.14),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Row(
              children: [
                Icon(Icons.error, size: 18, color: context.lichessColors.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.thisAccountViolatedTos,
                    style: TextStyle(
                      color: context.lichessColors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (user?.disabled == true) ...[
          const SizedBox(height: 6),
          Text(
            context.l10n.settingsThisAccountIsClosed,
            style: TextStyle(color: context.lichessColors.red, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}

/// Compact "NEW" pill shown for accounts younger than [kNewAccountThreshold].
class const NewAccountPill({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = context.lichessColors.brag;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 0.8),
      ),
      child: Text(
        'NEW',
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color, height: 1.2),
      ),
    );
  }
}

class const _AccountMetaCard({required final User user}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final playTime = user.playTime;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            if (user.createdAt != null)
              IconStatRow(
                icon: Icons.calendar_today_outlined,
                label: context.l10n.memberSince,
                value: DateFormat.yMMMd().format(user.createdAt!),
                valueCaption: formatAccountAge(user.createdAt!),
              ),
            if (user.createdAt != null && playTime != null) const Divider(height: 1),
            if (playTime != null)
              IconStatRow(
                icon: Icons.schedule,
                label: context.l10n.perfStatTimeSpentPlaying,
                value: playTime.total.toDaysHoursMinutes(context.l10n),
                valueCaption: playTime.tv > Duration.zero
                    ? '${context.l10n.tpTimeSpentOnTV('').replaceFirst(RegExp(r'[\s:：]+$'), '')}: ${playTime.tv.toDaysHoursMinutes(context.l10n)}'
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class const _CollapsibleBioCard({
  required final String bio,
  required final bool expanded,
  required final VoidCallback onToggle,
}) extends ConsumerWidget {
  static const _collapsedMaxLines = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLong = bio.split('\n').length > _collapsedMaxLines || bio.length > 220;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            RichLinkText(
              onOpen: (link) async =>
                  await ref.read(appLinksServiceProvider).onLinkifyOpen(context, link),
              linkifiers: AppLinksService.kLichessLinkifiers,
              text: bio,
              maxLines: expanded ? 40 : _collapsedMaxLines,
              overflow: .ellipsis,
              linkStyle: Styles.linkStyle(context),
              embedImages: true,
            ),
            if (isLong) ...[
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onToggle,
                child: Text(
                  expanded ? 'Show less' : 'Show more',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ColorScheme.of(context).primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class const _OfficialRatingsSection({required final User user}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final profile = user.profile!;
    final entries = <(String, int)>[
      if (profile.fideRating != null) ('FIDE', profile.fideRating!),
      if (profile.uscfRating != null) ('USCF', profile.uscfRating!),
      if (profile.ecfRating != null) ('ECF', profile.ecfRating!),
      if (profile.rcfRating != null) ('RCF', profile.rcfRating!),
      if (profile.cfcRating != null) ('CFC', profile.cfcRating!),
      if (profile.dsbRating != null) ('DSB', profile.dsbRating!),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, rating) in entries)
          Chip(
            materialTapTargetSize: .shrinkWrap,
            visualDensity: .compact,
            label: Text('${context.l10n.xRating(label)}: $rating'),
          ),
      ],
    );
  }
}

class const _HeadToHeadCard({
  required final Crosstable crosstable,
  required final UserId playerId,
  required final UserId otherUserId,
  required final bool compareAsMe,
  required final bool isSelf,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final playerScore = crosstable.users[playerId] ?? 0;
    final otherScore = crosstable.users[otherUserId] ?? 0;
    final scoreText = compareAsMe && !isSelf
        ? '${formatCrosstableScore(otherScore)} – ${formatCrosstableScore(playerScore)}'
        : '${formatCrosstableScore(playerScore)} – ${formatCrosstableScore(otherScore)}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: IconStatRow(
          icon: Icons.scoreboard_outlined,
          label: compareAsMe ? context.l10n.yourScore(scoreText) : 'Head-to-head',
          value: compareAsMe ? '${crosstable.nbGames}' : scoreText,
          valueCaption: context.l10n.nbGames(crosstable.nbGames),
        ),
      ),
    );
  }
}

class const _OtherRatingsCard({required final User user, required final Perf currentPerf})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final perfsToShow = <Perf>[
      .bullet,
      .blitz,
      .rapid,
      .classical,
      if (!const [Perf.bullet, Perf.blitz, Perf.rapid, Perf.classical].contains(currentPerf))
        currentPerf,
    ];

    final availablePerfs = [
      for (final perf in perfsToShow)
        if (user.perfs[perf] != null && (user.perfs[perf]!.numberOfGamesOrRuns > 0)) perf,
    ];
    if (availablePerfs.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              'Ratings',
              style: TextStyle(fontSize: 13, color: textShade(context, Styles.subtitleOpacity)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                for (final perf in availablePerfs)
                  _CompactPerfBadge(
                    perf: perf,
                    userPerf: user.perfs[perf]!,
                    highlighted: perf == currentPerf,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _CompactPerfBadge({
  required final Perf perf,
  required final UserPerf userPerf,
  required final bool highlighted,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final prog = userPerf.progression;
    final progColor = prog > 0
        ? context.lichessColors.green
        : prog < 0
        ? context.lichessColors.red
        : textShade(context, Styles.subtitleOpacity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted
            ? ColorScheme.of(context).primaryContainer.withValues(alpha: 0.5)
            : ColorScheme.of(context).surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(perf.icon, size: 16),
          const SizedBox(width: 6),
          Text(
            perf.shortLabel(context.l10n),
            style: TextStyle(fontSize: 12, color: textShade(context, Styles.subtitleOpacity)),
          ),
          const SizedBox(width: 6),
          Text(
            '${userPerf.rating}${userPerf.provisional == true ? '?' : ''}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          if (prog != 0) ...[
            const SizedBox(width: 4),
            Text(
              '${prog > 0 ? '↑' : '↓'}${prog.abs()}',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: progColor),
            ),
          ],
        ],
      ),
    );
  }
}

class const _CurrentPerfDeepStatsCard({
  required final Perf perf,
  required final AsyncValue<UserPerfStats> perfStatsAsync,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return switch (perfStatsAsync) {
      AsyncData(:final value) => _PerfStatsBody(perf: perf, stats: value),
      AsyncLoading() => const Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            ),
          ),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class const _PerfStatsBody({required final Perf perf, required final UserPerfStats stats})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final streak = switch ((stats.curWinStreak, stats.curLossStreak)) {
      (UserGameStreak(:final gamesPlayed, isValueEmpty: false), _) => (
        label: 'Current win streak',
        value: '$gamesPlayed',
        color: context.lichessColors.green,
      ),
      (_, UserGameStreak(:final gamesPlayed, isValueEmpty: false)) => (
        label: 'Current loss streak',
        value: '$gamesPlayed',
        color: context.lichessColors.red,
      ),
      _ => null,
    };
    final berserkPct = stats.totalGames > 0 && stats.berserkGames > 0
        ? '${((stats.berserkGames / stats.totalGames) * 100).toStringAsFixed(0)}%'
        : null;

    final items = <({IconData icon, String label, String value, Color? valueColor})>[
      if (stats.highestRating != null)
        (
          icon: Icons.trending_up,
          label: context.l10n.perfStatHighestRating(''),
          value: '${stats.highestRating}',
          valueColor: null,
        ),
      if (stats.lowestRating != null)
        (
          icon: Icons.trending_down,
          label: context.l10n.perfStatLowestRating(''),
          value: '${stats.lowestRating}',
          valueColor: null,
        ),
      if (streak != null)
        (
          icon: Icons.local_fire_department_outlined,
          label: streak.label,
          value: streak.value,
          valueColor: streak.color,
        ),
      if (berserkPct != null)
        (
          icon: Icons.bolt_outlined,
          label: context.l10n.arenaBerserk,
          value: berserkPct,
          valueColor: null,
        ),
      if (stats.disconnections > 0)
        (
          icon: Icons.wifi_off_outlined,
          label: context.l10n.perfStatDisconnections,
          value: '${stats.disconnections}',
          valueColor: null,
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                Icon(perf.icon, size: 16, color: textShade(context, Styles.subtitleOpacity)),
                const SizedBox(width: 6),
                Text(
                  '${perf.label(context.l10n)} stats',
                  style: TextStyle(fontSize: 13, color: textShade(context, Styles.subtitleOpacity)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final item in items)
                  Row(
                    mainAxisSize: .min,
                    children: [
                      Icon(item.icon, size: 15, color: textShade(context, Styles.subtitleOpacity)),
                      const SizedBox(width: 4),
                      Text(
                        '${item.label.trim().replaceFirst(RegExp(r'[:：]+$'), '')}: ',
                        style: TextStyle(
                          fontSize: 13,
                          color: textShade(context, Styles.subtitleOpacity),
                        ),
                      ),
                      Text(
                        item.value,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: item.valueColor,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _SocialLinksCard({required final User user}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = user.profile!.links!;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              context.l10n.socialMediaLinks,
              style: TextStyle(fontSize: 13, color: textShade(context, Styles.subtitleOpacity)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final link in links)
                  InkWell(
                    onTap: () => ref
                        .read(appLinksServiceProvider)
                        .onLinkifyOpen(context, UrlElement(link.url.toString())),
                    child: Text(
                      link.site?.title ?? link.url.toString(),
                      style: Styles.linkStyle(context),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
