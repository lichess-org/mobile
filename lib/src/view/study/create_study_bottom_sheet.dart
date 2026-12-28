import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/study/create_study_chapter_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:material_ui/material_ui.dart';

class const CreateStudyBottomSheet({
  required final LightUser user,
  final void Function(BuildContext, StudyId)? onStudyCreated,
  final void Function(BuildContext, StudyId, IList<StudyChapterId>)? onStudyAndChaptersCreated,
  final String? pgn,
  final Side? orientation,
  final String? initialStudyName,
  final String? initialChapterName,
  final String? noticeMessage,
  final StudyId? sourceStudyIdToCopy,
  final int? sourceStudyChapterCount,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<CreateStudyBottomSheet> createState() => _CreateStudyBottomSheetState();
}

class _CreateStudyBottomSheetState() extends ConsumerState<CreateStudyBottomSheet> {
  CreateStudyPayload payload = const CreateStudyPayload(
    name: '',
    chat: StudyFeatureAccess.member,
    cloneable: StudyFeatureAccess.everyone,
    computer: StudyFeatureAccess.everyone,
    explorer: StudyFeatureAccess.everyone,
    shareable: StudyFeatureAccess.everyone,
    visibility: StudyVisibility.unlisted,
    sticky: true,
  );

  final _nameController = TextEditingController();

  @override
  void initState() {
    final trimmed = widget.initialStudyName?.trim();
    payload = payload.copyWith(
      name: (trimmed != null && trimmed.isNotEmpty) ? trimmed : "${widget.user.name}'s Study",
    );
    _nameController.text = payload.name;
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetScrollableContainer(
      // The sheet grows upwards from the bottom of the screen and does no keyboard avoidance of
      // its own, so without this the on-screen keyboard covers the submit button
      // button while the study name is being edited.
      padding: Styles.verticalBodyPadding.add(
        EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      ),
      children: [
        if (widget.noticeMessage case final notice?)
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: ColorScheme.of(context).secondaryContainer,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Row(
                spacing: 8.0,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18.0,
                    color: ColorScheme.of(context).onSecondaryContainer,
                  ),
                  Expanded(
                    child: Text(
                      notice,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ColorScheme.of(context).onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Card.filled(
          margin: Styles.bodySectionPadding,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.0,
              children: [
                ListTile(
                  title: Text(context.l10n.name),
                  subtitle: TextField(
                    controller: _nameController,
                    onChanged: (value) => setState(() => payload = payload.copyWith(name: value)),
                  ),
                ),

                ListTile(
                  title: Text(context.l10n.studyVisibility),
                  trailing: TextButton(
                    onPressed: () {
                      showChoicePicker(
                        context,
                        choices: StudyVisibility.values,
                        selectedItem: payload.visibility,
                        labelBuilder: (StudyVisibility visibility) => Text(visibility.l10(context)),
                        onSelectedItemChanged: (StudyVisibility value) =>
                            setState(() => payload = payload.copyWith(visibility: value)),
                      );
                    },
                    child: Text(payload.visibility.l10(context)),
                  ),
                ),
                ListTile(
                  title: Text(context.l10n.chat),
                  trailing: TextButton(
                    onPressed: () {
                      showChoicePicker(
                        context,
                        choices: StudyFeatureAccess.values,
                        selectedItem: payload.chat,
                        labelBuilder: (StudyFeatureAccess access) => Text(access.l10(context)),
                        onSelectedItemChanged: (StudyFeatureAccess value) =>
                            setState(() => payload = payload.copyWith(chat: value)),
                      );
                    },
                    child: Text(payload.chat.l10(context)),
                  ),
                ),
                ListTile(
                  title: Text(context.l10n.computerAnalysis),
                  trailing: TextButton(
                    onPressed: () {
                      showChoicePicker(
                        context,
                        choices: StudyFeatureAccess.values,
                        selectedItem: payload.computer,
                        labelBuilder: (StudyFeatureAccess access) => Text(access.l10(context)),
                        onSelectedItemChanged: (StudyFeatureAccess value) =>
                            setState(() => payload = payload.copyWith(computer: value)),
                      );
                    },
                    child: Text(payload.computer.l10(context)),
                  ),
                ),

                ListTile(
                  title: Text(context.l10n.openingExplorerAndTablebase),
                  trailing: TextButton(
                    onPressed: () {
                      showChoicePicker(
                        context,
                        choices: StudyFeatureAccess.values,
                        selectedItem: payload.explorer,
                        labelBuilder: (StudyFeatureAccess access) => Text(access.l10(context)),
                        onSelectedItemChanged: (StudyFeatureAccess value) =>
                            setState(() => payload = payload.copyWith(explorer: value)),
                      );
                    },
                    child: Text(payload.explorer.l10(context)),
                  ),
                ),

                ListTile(
                  title: Text(context.l10n.studyAllowCloning),
                  trailing: TextButton(
                    onPressed: () {
                      showChoicePicker(
                        context,
                        choices: StudyFeatureAccess.values,
                        selectedItem: payload.cloneable,
                        labelBuilder: (StudyFeatureAccess access) => Text(access.l10(context)),
                        onSelectedItemChanged: (StudyFeatureAccess value) =>
                            setState(() => payload = payload.copyWith(cloneable: value)),
                      );
                    },
                    child: Text(payload.cloneable.l10(context)),
                  ),
                ),

                ListTile(
                  title: Text(context.l10n.studyEnableSync),
                  subtitle: Text(
                    payload.sticky
                        ? context.l10n.studyYesKeepEveryoneOnTheSamePosition
                        : context.l10n.studyNoLetPeopleBrowseFreely,
                  ),
                  trailing: Switch.adaptive(
                    value: payload.sticky,
                    onChanged: (bool value) =>
                        setState(() => payload = payload.copyWith(sticky: value)),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (!context.mounted) {
                return;
              }
              showAdaptiveBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useRootNavigator: true,
                builder: (context) => CreateStudyChapterBottomSheet(
                  params: CreateFirstChapterOfNewStudy(
                    payload,
                    pgn: widget.pgn,
                    orientation: widget.orientation,
                    sourceStudyIdToCopy: widget.sourceStudyIdToCopy,
                    sourceStudyChapterCount: widget.sourceStudyChapterCount,
                  ),
                  initialChapterName: (widget.initialChapterName?.trim().isNotEmpty ?? false)
                      ? widget.initialChapterName!.trim()
                      : context.l10n.studyChapterX('1'),
                  onChaptersCreated: (studyId, chapterIds) {
                    if (widget.onStudyAndChaptersCreated case final cb?) {
                      cb(context, studyId, chapterIds);
                    } else {
                      widget.onStudyCreated?.call(context, studyId);
                    }
                  },
                ),
              );
            },
            child: Text(context.l10n.studyCreateStudy),
          ),
        ),
      ],
    );
  }
}
