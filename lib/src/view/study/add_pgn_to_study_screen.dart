import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_filter.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/study/create_study_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/study/create_study_chapter_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/study/study_list.dart';
import 'package:lichess_mobile/src/view/study/study_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_search_bar.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// Returns `true` when [userId] owns [study] or is a contributor (`role == 'w'`).
///
/// Compares IDs case-insensitively to avoid mismatches between display/canonical casing.
bool canEditStudy(StudyPageItem study, UserId userId) {
  final target = userId.value.toLowerCase();
  return study.owner?.id.value.toLowerCase() == target ||
      study.members.any((m) => m.user.id.value.toLowerCase() == target && m.role == 'w');
}

/// Opens [CreateStudyBottomSheet] pre-filled with [pgn] and pushes the created study onto the
/// caller's navigator (not the root sheet navigator) so the back button works properly.
Future<void> showCreateStudyFromPgnSheet(
  BuildContext context, {
  required LightUser user,
  required String pgn,
  Side? orientation,
  String? initialStudyName,
  String? initialChapterName,
  String? noticeMessage,
}) {
  final navigator = Navigator.of(context);
  return showAdaptiveBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheetContext) => CreateStudyBottomSheet(
      user: user,
      pgn: pgn,
      orientation: orientation,
      initialStudyName: initialStudyName,
      initialChapterName: initialChapterName,
      noticeMessage: noticeMessage,
      onStudyCreated: (_, studyId) {
        if (!navigator.mounted) return;
        navigator.pushHidingTabBar(StudyScreen.buildRoute((id: studyId, initialChapter: null)));
      },
    ),
  );
}

class const AddPgnToStudyScreen({
  required final String pgn,
  final Side? orientation,
  final String? initialStudyName,
  final String? initialChapterName,
}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({
    required String pgn,
    Side? orientation,
    String? initialStudyName,
    String? initialChapterName,
  }) {
    return buildScreenRoute(
      screen: AddPgnToStudyScreen(
        pgn: pgn,
        orientation: orientation,
        initialStudyName: initialStudyName,
        initialChapterName: initialChapterName,
      ),
    );
  }

  @override
  ConsumerState<AddPgnToStudyScreen> createState() => _AddPgnToStudyScreenState();
}

class _AddPgnToStudyScreenState() extends ConsumerState<AddPgnToStudyScreen> {
  StudyCategory category = StudyCategory.private;

  void _openStudyAndReplacePicker(
    NavigatorState navigator,
    StudyId studyId, {
    StudyChapterId? initialChapter,
  }) {
    if (!navigator.mounted) return;
    navigator.pop();
    if (!navigator.mounted) return;
    navigator.pushHidingTabBar(
      StudyScreen.buildRoute((id: studyId, initialChapter: initialChapter)),
    );
  }

  void _showCreateStudySheet(
    LightUser authUser, {
    String? suggestedStudyName,
    String? noticeMessage,
    StudyId? sourceStudyIdToCopy,
    int? sourceStudyChapterCount,
  }) {
    // Capture the tab navigator before opening the root-navigator bottom sheet so popping the
    // picker and pushing StudyScreen never pops the root app route.
    final navigator = Navigator.of(context);
    showAdaptiveBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (sheetContext) => CreateStudyBottomSheet(
        user: authUser,
        pgn: widget.pgn,
        orientation: widget.orientation,
        initialStudyName: suggestedStudyName ?? widget.initialStudyName,
        initialChapterName: widget.initialChapterName,
        noticeMessage: noticeMessage,
        sourceStudyIdToCopy: sourceStudyIdToCopy,
        sourceStudyChapterCount: sourceStudyChapterCount,
        onStudyAndChaptersCreated: (_, studyId, chapters) {
          _openStudyAndReplacePicker(navigator, studyId, initialChapter: chapters.firstOrNull);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authControllerProvider)?.user;
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.mobileSelectAStudy)),
      body: StudyList(
        category: category,
        order: StudyListOrder.updated,
        showVisibilityBadge: true,
        onStudyTap: (itemContext, study) {
          final navigator = Navigator.of(context);
          if (authUser != null && !canEditStudy(study, authUser.id)) {
            final count = study.chapters.length;
            final chapterLabel = count == 1 ? '1 existing chapter' : '$count existing chapters';
            _showCreateStudySheet(
              authUser,
              suggestedStudyName: study.name,
              sourceStudyIdToCopy: study.id,
              sourceStudyChapterCount: count,
              noticeMessage:
                  "You can't edit \"${study.name}\" — creating a new study with its $chapterLabel plus your moves.",
            );
            return;
          }
          showAdaptiveBottomSheet<void>(
            context: itemContext,
            isScrollControlled: true,
            useRootNavigator: true,
            builder: (sheetContext) => CreateStudyChapterBottomSheet(
              params: CreateChapterOfExistingStudy(
                study.id,
                pgn: widget.pgn,
                orientation: widget.orientation,
              ),
              initialChapterName: (widget.initialChapterName?.trim().isNotEmpty ?? false)
                  ? widget.initialChapterName!.trim()
                  : context.l10n.studyNewChapter,
              onChaptersCreated: (studyId, chapters) {
                final chapterId = chapters.firstOrNull;
                if (chapterId != null) {
                  _openStudyAndReplacePicker(navigator, studyId, initialChapter: chapterId);
                }
              },
            ),
          );
        },
        header: authUser != null
            ? StudyCategoryChips(
                categories: [
                  StudyCategory.private,
                  StudyCategory.public,
                  StudyCategory.mine,
                  StudyCategory.member,
                  StudyCategory.likes,
                  StudyCategory.all,
                ].lock,
                currentCategory: category,
                onCategorySelected: (cat) {
                  setState(() {
                    category = cat;
                  });
                },
              )
            : null,
        searchAction: authUser != null
            ? BottomSearchBarButton(
                onPressed: () => _showCreateStudySheet(authUser),
                icon: const Icon(Icons.add),
                semanticsLabel: context.l10n.studyCreateStudy,
              )
            : null,
      ),
      // On iOS, the action is next to the search field at the bottom of the screen.
      floatingActionButton: authUser != null && !isIOS
          ? PlatformFloatingActionButton(
              onPressed: () => _showCreateStudySheet(authUser),
              label: context.l10n.studyCreateStudy,
            )
          : null,
    );
  }
}
