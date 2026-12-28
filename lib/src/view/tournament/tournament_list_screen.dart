import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_providers.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_faq.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_choice_chip.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:lichess_mobile/src/widgets/platform_tab_bar.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

class const TournamentListScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<void> buildRoute() {
    return buildScreenRoute(screen: const TournamentListScreen());
  }

  @override
  ConsumerState<TournamentListScreen> createState() => _TournamentListScreenState();
}

enum _ViewMode() {
  completed,
  ongoing,
  upcoming;

  String l10n(BuildContext context) {
    switch (this) {
      case _ViewMode.completed:
        return context.l10n.mobileTournamentCompleted;
      case _ViewMode.ongoing:
        return context.l10n.broadcastOngoing;
      case _ViewMode.upcoming:
        return context.l10n.broadcastUpcoming;
    }
  }
}

class _TournamentListScreenState()
    extends ConsumerState<TournamentListScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Speed? _speed;

  static const _speeds = [
    Speed.bullet,
    Speed.blitz,
    Speed.rapid,
    Speed.classical,
    Speed.ultraBullet,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, initialIndex: 1, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void setViewMode(_ViewMode mode) {
    _tabController.animateTo(switch (mode) {
      _ViewMode.completed => 0,
      _ViewMode.ongoing => 1,
      _ViewMode.upcoming => 2,
    });
  }

  @override
  Widget build(BuildContext context) {
    final tournamentAsync = ref.watch(tournamentsProvider);

    return FocusDetector(
      onFocusRegained: () {
        ref.invalidate(tournamentsProvider);
      },
      child: PlatformScaffold(
        // The fixed search and filter controls should stay below the app bar.
        extendBodyBehindAppBar: false,
        plainList: true,
        appBar: PlatformAppBar(
          title: Text(context.l10n.arenaArenaTournaments),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: context.l10n.tournamentFAQ,
              onPressed: () => showTournamentFaqSheet(context),
            ),
          ],
          bottom: PlatformTabBar(
            controller: _tabController,
            tabs: [for (final mode in _ViewMode.values) mode.l10n(context)],
          ),
        ),
        body: switch (tournamentAsync) {
          AsyncData(:final value) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: PlatformSearchBar(
                  controller: _searchController,
                  hintText: context.l10n.searchSearch,
                  onChanged: (term) => setState(() => _searchQuery = term.trim().toLowerCase()),
                  onClear: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    spacing: 8.0,
                    children: [
                      for (final speed in [null, ..._speeds])
                        PlatformChoiceChip(
                          label: Text(speed?.label(context.l10n) ?? 'All'),
                          selected: _speed == speed,
                          onSelected: (selected) =>
                              setState(() => _speed = selected ? speed : null),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    for (final mode in _ViewMode.values)
                      _TournamentListBody(
                        tournaments: switch (mode) {
                          _ViewMode.completed => value.finished,
                          _ViewMode.ongoing => value.started,
                          _ViewMode.upcoming => value.created,
                        },
                        viewMode: mode,
                        speed: _speed,
                        searchQuery: _searchQuery,
                      ),
                  ],
                ),
              ),
            ],
          ),
          AsyncError() => FullScreenRetryRequest(
            onRetry: () => ref.invalidate(tournamentsProvider),
          ),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

class const FeaturedTournamentsWidget({
  required final AsyncValue<IList<LightTournament>> featured,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (featured) {
      case AsyncData(:final value):
        if (value.where((t) => t.isSupportedInApp).isEmpty) {
          return const SizedBox.shrink();
        }
        return ListSection(
          hasLeading: true,
          header: Text(context.l10n.openTournaments),
          onHeaderTap: () {
            Navigator.of(context).push(TournamentListScreen.buildRoute());
          },
          children: [
            for (final tournament in value)
              if (tournament.isSupportedInApp) _TournamentListItem(tournament: tournament),
          ],
        );

      case AsyncError(:final error):
        debugPrint('$error');
        return const Padding(
          padding: Styles.bodySectionPadding,
          child: Text('Could not load featured tournaments'),
        );
      case _:
        return Shimmer(
          child: ShimmerLoading(
            isLoading: true,
            child: ListSection.loading(itemsNumber: 5, header: true),
          ),
        );
    }
  }
}

class const _TournamentListBody({
  required final IList<LightTournament> tournaments,
  required final _ViewMode viewMode,
  required final Speed? speed,
  required final String searchQuery,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TournamentListBody> createState() => _TournamentListBodyState();
}

class _TournamentListBodyState() extends ConsumerState<_TournamentListBody> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  Widget build(BuildContext context) {
    final List<LightTournament> systemTours = [];
    final List<LightTournament> userTours = [];

    for (final tournament in widget.tournaments) {
      if (!tournament.isSupportedInApp ||
          (widget.speed != null && tournament.meta.timeIncrement.speed != widget.speed) ||
          !tournament.meta.fullName.toLowerCase().contains(widget.searchQuery)) {
        continue;
      }
      if (tournament.isSystemTournament) {
        systemTours.add(tournament);
      } else {
        userTours.add(tournament);
      }
    }

    Comparator<LightTournament> makeComparator<T extends Comparable<T>>(
      T Function(LightTournament) p,
    ) =>
        (LightTournament a, LightTournament b) => p(a).compareTo(p(b));

    final sortByFrequency = makeComparator((t) => t.meta.freq ?? TournamentFreq.values.first);
    final sortByStartTime = makeComparator((t) => t.startsAt);
    final sortByPosition = makeComparator((t) => t.position);

    // Moves standard variant tournaments to the top.
    final sortStandardBeforeOtherVariants = makeComparator(
      (t) => t.meta.variant == Variant.standard ? 0 : 1,
    );

    // Moves tournaments without a max rating requirement to the top
    final sortByMaxRating = makeComparator((t) => t.meta.maxRating ?? 0);

    final sortedSystemTours = widget.viewMode == _ViewMode.upcoming
        ?
          // For upcoming tournaments, the user is probably looking for the ones starting soon, so put those at the top.
          systemTours.sorted(
            sortByStartTime
                .then(sortByFrequency)
                .then(sortByPosition)
                .then(sortStandardBeforeOtherVariants)
                .then(sortByMaxRating),
          )
        : systemTours
              .sorted(
                sortStandardBeforeOtherVariants
                    .then(sortByMaxRating)
                    .then(sortByPosition)
                    .then(sortByStartTime),
              )
              .sortedBy((t) => t.meta.freq ?? TournamentFreq.values.first);

    final tournamentListItems = [
      ...sortedSystemTours.map((tournament) => _TournamentListItem(tournament: tournament)),
      ...userTours.map((tournament) => _TournamentListItem(tournament: tournament)),
      if (sortedSystemTours.isEmpty && userTours.isEmpty)
        ListTile(title: Text(context.l10n.mobileNoSearchResults)),
    ];

    return HapticRefreshIndicator(
      key: _refreshIndicatorKey,
      onRefresh: () async => await ref.refresh(tournamentsProvider),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        shrinkWrap: true,
        itemCount: tournamentListItems.length,
        separatorBuilder: (context, index) => Theme.of(context).platform == TargetPlatform.iOS
            ? const PlatformDivider(height: 1, cupertinoHasLeading: true)
            : const SizedBox.shrink(),
        itemBuilder: (context, index) => tournamentListItems[index],
      ),
    );
  }
}

Color? _iconColor(LightTournament tournament) {
  return tournament.meta.maxRating != null
      ? LichessColors.purple
      : switch (tournament.meta.freq) {
          TournamentFreq.hourly => LichessColors.green,
          TournamentFreq.daily => LichessColors.blue,
          TournamentFreq.monthly => LichessColors.red,
          _ => null,
        };
}

class const _TournamentListItem({required final LightTournament tournament})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(tournament.meta.perf.icon, color: _iconColor(tournament)),
      title: Text(tournament.meta.fullName, overflow: TextOverflow.ellipsis, maxLines: 2),
      subtitle: Text(
        '${tournament.meta.timeIncrement.display} ${tournament.meta.rated ? context.l10n.rated : context.l10n.broadcastUnrated} • ${context.l10n.nbMinutes(tournament.meta.duration.inMinutes)}',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatTimeOfDay(context, tournament.startsAt),
            style: const TextStyle(fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
          ),
          Text.rich(
            TextSpan(
              style: const TextStyle(color: Colors.grey),
              children: [
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(Icons.group_outlined, size: 18),
                ),
                TextSpan(text: '${tournament.nbPlayers}', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
      onTap: () =>
          Navigator.of(context).pushHidingTabBar(TournamentScreen.buildRoute(tournament.id)),
    );
  }
}
