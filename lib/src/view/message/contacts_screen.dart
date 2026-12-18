import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/message/message.dart';
import 'package:lichess_mobile/src/model/message/message_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:lichess_mobile/src/view/message/conversation_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

final messageSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final messageSearchResultsProvider = FutureProvider.autoDispose<SearchResult>((ref) async {
  final repo = ref.read(messageRepositoryProvider);
  final query = ref.watch(messageSearchQueryProvider);
  if (query.length < 3) {
    return _emptySearchResult;
  }
  return await repo.search(query);
});

const _emptySearchResult = SearchResult(
  contacts: IListConst([]),
  friends: IListConst([]),
  users: IListConst([]),
);

class const ContactsScreen({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();

  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const ContactsScreen());
  }
}

class _ContactsScreenState() extends ConsumerState<ContactsScreen> {
  final onChangedDebouncer = Debouncer(const Duration(milliseconds: 300));
  final controller = TextEditingController();
  final focusNode = FocusNode();

  @override
  void dispose() {
    onChangedDebouncer.cancel();
    super.dispose();
  }

  Future<void> pushConversationScreen(LightUser user) async {
    final navigator = Navigator.of(context);
    final route = ConversationScreen.buildRoute(user: user);
    // In the account menu sheet, the conversation is a page of the sheet.
    await (NavigationSheetScope.maybeOf(context) != null
        ? navigator.push(route)
        : navigator.pushHidingTabBar(route));
    if (!mounted) return;
    ref.invalidate(contactsProvider);
    ref.read(messageSearchQueryProvider.notifier).state = '';
    controller.clear();
    focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(messageSearchQueryProvider);
    final searchResultsAsync = ref.watch(messageSearchResultsProvider);
    final me = ref.watch(authControllerProvider)?.user;

    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return PlatformScaffold(
      plainList: true,
      appBar: PlatformAppBar(
        title: Text(context.l10n.inbox),
        // On iOS, the search field is below the large title, and sticks below the bar buttons once
        // the large title is scrolled away.
        largeTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(
            // The 44pt glass search field and its vertical padding.
            isIOS ? kGlassAppBarBottomPadding.vertical + 44.0 : kToolbarHeight,
          ),
          child: Padding(
            padding: isIOS
                ? kGlassAppBarBottomPadding
                : const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: PlatformSearchBar(
              controller: controller,
              focusNode: focusNode,
              hintText: context.l10n.searchOrStartNewDiscussion,
              inAppBar: true,
              onChanged: (value) {
                onChangedDebouncer.call(() {
                  ref.read(messageSearchQueryProvider.notifier).state = value;
                });
              },
            ),
          ),
        ),
      ),
      body: searchQuery.isNotEmpty && me != null
          ? searchResultsAsync.when(
              data: (result) => ListView(
                children: [
                  if (result.contacts.isNotEmpty) _SearchCategoryTitle(context.l10n.discussions),
                  ...result.contacts.map(
                    (contact) => ContactTile(contact, me, openConvo: pushConversationScreen),
                  ),
                  if (result.friends.isNotEmpty) _SearchCategoryTitle(context.l10n.friends),
                  ...result.friends.map(
                    (user) => UserTile(user, openConvo: pushConversationScreen),
                  ),
                  if (result.users.isNotEmpty) _SearchCategoryTitle(context.l10n.players),
                  ...result.users.map((user) => UserTile(user, openConvo: pushConversationScreen)),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            )
          : HapticRefreshIndicator(
              onRefresh: () => ref.refresh(contactsProvider.future),
              child: ContactsListView(openConvo: pushConversationScreen),
            ),
    );
  }
}

class const _SearchCategoryTitle(final String title) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class const ContactsListView({required final void Function(LightUser user) openConvo, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    switch (contactsAsync) {
      case AsyncData(:final value):
        final contacts = value.contacts;
        return ListView.separated(
          separatorBuilder: (context, index) => Theme.of(context).platform == TargetPlatform.iOS
              ? const PlatformDivider(
                  height: 1,
                  cupertinoHasLeading: true,
                  cupertinoLeadingIndent: 56,
                )
              : const SizedBox.shrink(),
          itemCount: contacts.length,
          itemBuilder: (context, index) {
            final contact = contacts[index];
            return ContactTile(contact, value.me, openConvo: openConvo);
          },
        );
      case AsyncError(:final error, :final stackTrace):
        debugPrint('Error loading contacts: $error, $stackTrace');
        return Center(child: Text('Could not load contacts: $error'));
      case _:
        return const Center(child: CircularProgressIndicator());
    }
  }
}

class const ContactTile(
  final Contact contact,
  final LightUser me, {
  required final void Function(LightUser user) openConvo,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final unreadStyle = TextStyle(
      color: ColorScheme.of(context).primary,
      fontWeight: FontWeight.bold,
    );
    final isRead = contact.lastMessage.read || contact.lastMessage.userId == me.id;

    return ListTile(
      contentPadding: Theme.of(context).listTileTheme.contentPadding
          ?.add(const EdgeInsets.symmetric(vertical: 4.0)),
      leading: UserAvatar(contact.user),
      title: UserFullNameWidget(user: contact.user, showFlair: false, showPatron: true),
      subtitle: Text(contact.lastMessage.text),
      trailing: Column(
        mainAxisSize: .min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            relativeDate(context.l10n, contact.lastMessage.date),
            style: isRead ? null : unreadStyle,
          ),
          if (!isRead) ...[
            const SizedBox(height: 4),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: ColorScheme.of(context).primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
      onTap: () => openConvo(contact.user),
    );
  }
}

class const UserTile(
  final LightUser user, {
  required final void Function(LightUser user) openConvo,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: UserFullNameWidget(user: user, showFlair: true, showPatron: true),
      onTap: () => openConvo(user),
    );
  }
}
