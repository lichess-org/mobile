import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/message/conversation_controller.dart';
import 'package:lichess_mobile/src/model/message/message.dart';
import 'package:lichess_mobile/src/model/message/message_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chat/chat_context_menu.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/message_input.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';

sealed class DisplayItem();

class DateItem(final DateTime date) extends DisplayItem;

class MessageItem(
  final Message message, {
  required final bool isMe,
  required final int groupLength,
  required final int groupIndex,
}) extends DisplayItem;

class GetMoreItem() extends DisplayItem;

class ContactTypingItem() extends DisplayItem;

class const ConversationScreen({super.key, required final LightUser user})
    extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({required LightUser user}) {
    return buildScreenRoute(screen: ConversationScreen(user: user));
  }

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState() extends ConsumerState<ConversationScreen> {
  // `ref` can't be used in dispose.
  late final ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void dispose() {
    // Refreshes the unread count in dispose rather than when the route is popped: in a navigation
    // sheet, closing the sheet disposes the screen without popping it. After the frame, as the
    // widget tree is locked during dispose.
    final container = _container;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => container.invalidate(unreadMessagesProvider),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      appBar: PlatformAppBar(
        centerTitle: false, // user name can be long
        titleSpacing: 0,
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          child: UserAppBarTitleWidget(user: widget.user, isOnline: widget.user.isOnline == true),
          onTap: () {
            Navigator.push(context, UserOrProfileScreen.buildRoute(widget.user))
            // invalidate to refresh potential blocking status change
            .then((_) {
              if (context.mounted) {
                ref.invalidate(conversationControllerProvider(widget.user.id));
              }
            });
          },
        ),
        actions: [
          if (widget.user.id.value != 'lichess')
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete conversation',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => YesNoDialog(
                    title: Text(context.l10n.mobileAreYouSure),
                    content: const Text('Are you sure you want to delete this conversation?'),
                    onYes: () => Navigator.of(context).pop(true),
                    onNo: () => Navigator.of(context).pop(false),
                  ),
                );
                if (confirmed == true && context.mounted) {
                  await ref
                      .read(conversationControllerProvider(widget.user.id).notifier)
                      .deleteThread();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                }
              },
            ),
        ],
      ),
      body: _Body(user: widget.user),
    );
  }
}

class const _Body({required final LightUser user}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messageStateAsync = ref.watch(conversationControllerProvider(user.id));

    switch (messageStateAsync) {
      case AsyncData(:final value):
        final items = buildDisplayItems(value);
        return MessageInputLayout(
          input: _MessageInput(user: user, state: value),
          messages: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView.builder(
              reverse: true,
              // In a navigation sheet, the primary scroll controller is the sheet's, which a
              // reversed list would drag at its start (the newest messages) instead of scrolling.
              primary: NavigationSheetScope.maybeOf(context) == null,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                switch (item) {
                  case DateItem(:final date):
                    return _DateBubble(date: date);
                  case MessageItem(:final message, :final isMe):
                    return _MessageBubble(
                      message: message,
                      isMe: isMe,
                      groupLength: item.groupLength,
                      groupIndex: item.groupIndex,
                    );
                  case GetMoreItem():
                    return Center(
                      child: TextButton(
                        onPressed: () =>
                            ref.read(conversationControllerProvider(user.id).notifier).getMore(),
                        child: const Text('Load more'),
                      ),
                    );
                  case ContactTypingItem():
                    return _ContactTyping(user: user);
                }
              },
            ),
          ),
        );
      case AsyncError(error: final e, stackTrace: final st):
        debugPrint('Error loading messages for ${user.id}: $e\n$st');
        return Center(child: Text('Error: $e'));
      case _:
        return const Center(child: CircularProgressIndicator());
    }
  }

  List<List<Message>> _groupContiguousByUser(List<Message> messages) {
    final grouped = <List<Message>>[];
    if (messages.isEmpty) return grouped;

    var currentGroup = <Message>[];
    for (final message in messages) {
      if (currentGroup.isEmpty || currentGroup.last.userId == message.userId) {
        currentGroup.add(message);
      } else {
        grouped.add(currentGroup);
        currentGroup = [message];
      }
    }
    if (currentGroup.isNotEmpty) {
      grouped.add(currentGroup);
    }
    return grouped;
  }

  List<DisplayItem> buildDisplayItems(ConversationState state) {
    final messages = state.convo.messages;
    final items = <DisplayItem>[];
    DateTime? currentDate;
    final List<Message> dayMessages = [];

    items.add(ContactTypingItem());

    void processDayMessages() {
      final byUser = _groupContiguousByUser(dayMessages);
      for (final group in byUser) {
        for (var i = 0; i < group.length; i++) {
          final m = group[i];
          items.add(
            MessageItem(m, isMe: m.userId == state.me.id, groupLength: group.length, groupIndex: i),
          );
        }
      }
    }

    for (int i = 0; i < messages.length; i++) {
      final message = messages[i];
      final messageDate = DateTime(message.date.year, message.date.month, message.date.day);
      final isNewDay = currentDate == null || currentDate != messageDate;
      final isLast = i == messages.length - 1;

      if (isNewDay && dayMessages.isNotEmpty) {
        processDayMessages();
        items.add(DateItem(currentDate!));
        dayMessages.clear();
      }

      currentDate = messageDate;
      dayMessages.add(message);

      if (isLast) {
        processDayMessages();
        items.add(DateItem(currentDate));
      }
    }

    if (state.canGetMoreSince != null) {
      items.add(GetMoreItem());
    }

    return items;
  }
}

class const _ContactTyping({required final LightUser user}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTyping = ref.watch(
      conversationControllerProvider(user.id).select((state) => state.value?.contactTyping == true),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: isTyping
          ? Text(
              '${user.name} is typing...',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
              ),
            )
          : Text(
              '', // Empty text to maintain layout when not typing
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize),
            ),
    );
  }
}

class const _DateBubble({required final DateTime date}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final aDate = DateTime(date.year, date.month, date.day);
    final formatted = DateFormat.yMMMd().format(date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            aDate.isAtSameMomentAs(today)
                ? context.l10n.today
                : aDate.isAtSameMomentAs(yesterday)
                ? context.l10n.yesterday
                : formatted,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onTertiaryContainer.withValues(alpha: 0.8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class const _MessageBubble({
  required final Message message,
  required final bool isMe,
  required final int groupLength,
  required final int groupIndex,
}) extends ConsumerWidget {
  Color _bubbleColor(BuildContext context) {
    return isMe
        ? ColorScheme.of(context).secondaryContainer
        : Theme.of(context).cardTheme.color ?? ColorScheme.of(context).surfaceContainer;
  }

  Color _textColor(BuildContext context) {
    return isMe ? ColorScheme.of(context).onSecondaryContainer : ColorScheme.of(context).onSurface;
  }

  bool get isInGroup => groupLength > 1;
  bool get isFirstInGroup => groupIndex == 0;
  bool get isLastInGroup => groupIndex == groupLength - 1;

  static const _bubbleRadius = Radius.circular(16);
  static const _inGroupRadius = Radius.circular(4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = formatTimeOfDay(context, message.date);

    return ChatBubbleContextMenu(
      message: message.text,
      child: FractionallySizedBox(
        alignment: isMe ? .centerRight : .centerLeft,
        widthFactor: 0.85,
        child: Align(
          alignment: isMe ? .centerRight : .centerLeft,
          child: Container(
            margin: EdgeInsets.only(
              bottom: !isInGroup || isFirstInGroup ? 8 : 2,
              top: !isInGroup || isLastInGroup ? 8 : 2,
              left: 8,
              right: 8,
            ),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: _bubbleColor(context),
              borderRadius: BorderRadius.only(
                topLeft: isMe
                    ? _bubbleRadius
                    : isInGroup && !isLastInGroup
                    ? _inGroupRadius
                    : _bubbleRadius,
                topRight: isMe
                    ? isInGroup && !isLastInGroup
                          ? _inGroupRadius
                          : _bubbleRadius
                    : _bubbleRadius,
                bottomLeft: isMe
                    ? _bubbleRadius
                    : isInGroup && !isFirstInGroup
                    ? _inGroupRadius
                    : _bubbleRadius,
                bottomRight: isMe
                    ? isInGroup && !isFirstInGroup
                          ? _inGroupRadius
                          : _bubbleRadius
                    : _bubbleRadius,
              ),
            ),
            child: _MessageContent(
              text: message.text,
              time: time,
              textColor: _textColor(context),
              onLinkOpen: (link) => ref.read(appLinksServiceProvider).onLinkifyOpen(context, link),
            ),
          ),
        ),
      ),
    );
  }
}

class const _MessageContent({
  required final String text,
  required final String time,
  required final Color textColor,
  required final LinkCallback onLinkOpen,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final timeStyle = TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.6));
    // workaround to prevent the message text from overlapping with the timestamp
    final spacer = WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: Opacity(
        opacity: 0,
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(time, style: timeStyle),
        ),
      ),
    );

    return Stack(
      children: [
        RichLinkText(
          text: text,
          linkifiers: AppLinksService.kLichessLinkifiers,
          style: TextStyle(color: textColor),
          linkStyle: Styles.linkStyle(context).copyWith(decoration: TextDecoration.underline),
          onOpen: onLinkOpen,
          trailing: spacer,
        ),
        Positioned(right: 0, bottom: 0, child: Text(time, style: timeStyle)),
      ],
    );
  }
}

class const _MessageInput({required final LightUser user, required final ConversationState state})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_MessageInput> createState() => _MessageInputState();
}

class _MessageInputState() extends ConsumerState<_MessageInput> {
  final controller = TextEditingController();

  bool get isBlocked => widget.state.isBlocked ?? false;

  bool get isBot => widget.state.isBot;

  bool get canPost => widget.state.convo.postable;

  bool get readOnly => isBlocked || isBot || !canPost;

  @override
  void initState() {
    super.initState();
    controller.addListener(_handleTypingStatus);
  }

  void _handleTypingStatus() {
    if (controller.text.isNotEmpty && mounted) {
      ref.read(conversationControllerProvider(widget.user.id).notifier).setTyping(widget.user.id);
    }
  }

  @override
  void dispose() {
    controller.removeListener(_handleTypingStatus);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sendButton = IconButton(
      icon: Icon(readOnly ? Icons.block : Icons.send),
      onPressed: () {
        final text = controller.text.trim();
        if (text.isNotEmpty) {
          ref
              .read(conversationControllerProvider(widget.user.id).notifier)
              .sendMessage(widget.user.id, text);
          controller.clear();
        }
      },
    );

    return MessageInputBar(
      fallbackVerticalPadding: 6.0,
      field: TextField(
        decoration: messageInputDecoration(
          context,
          suffixIcon: sendButton,
          hintText: isBlocked
              ? 'This conversation is blocked.'
              : isBot
              ? 'Bot accounts cannot send nor receive messages.'
              : !canPost
              ? "${widget.user.name} doesn't accept new messages."
              : null,
        ),
        controller: controller,
        keyboardType: TextInputType.text,
        textCapitalization: TextCapitalization.sentences,
        minLines: 1,
        maxLines: 4,
        enableSuggestions: true,
        readOnly: readOnly,
      ),
    );
  }
}
