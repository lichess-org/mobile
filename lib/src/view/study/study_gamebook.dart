import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/study/study_controller.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';

class const StudyGamebook(final StudyOptions options) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasHint = ref.watch(
      studyControllerProvider(options).select((state) => state.value?.gamebookHint != null),
    );
    // Above a bar floating over the view: the comment scrolls under it, unless the hint is shown,
    // which is kept above it.
    final bottomPadding = 16.0 + MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Comment(options: options, bottomPadding: hasHint ? 0.0 : bottomPadding),
          _Hint(options: options, bottomPadding: bottomPadding),
        ],
      ),
    );
  }
}

class const _Comment({required final StudyOptions options, required final double bottomPadding})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Comment> createState() => _CommentState();
}

class _CommentState() extends ConsumerState<_Comment> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant _Comment oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(studyControllerProvider(widget.options)).requireValue;

    final comment =
        state.gamebookComment ??
        switch (state.gamebookState) {
          GamebookState.findTheMove => context.l10n.studyWhatWouldYouPlay,
          GamebookState.correctMove => context.l10n.studyGoodMove,
          GamebookState.incorrectMove => context.l10n.puzzleNotTheMove,
          GamebookState.lessonComplete => context.l10n.studyYouCompletedThisLesson,
          _ => '',
        };

    return Expanded(
      child: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.only(bottom: widget.bottomPadding),
          child: Padding(
            padding: const EdgeInsets.only(right: 5),
            child: RichLinkText(
              text: comment,
              style: const TextStyle(fontSize: 16),
              onOpen: (link) => ref.read(appLinksServiceProvider).onLinkifyOpen(context, link),
            ),
          ),
        ),
      ),
    );
  }
}

class const _Hint({required final StudyOptions options, required final double bottomPadding})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Hint> createState() => _HintState();
}

class _HintState() extends ConsumerState<_Hint> {
  bool showHint = false;

  void _hideHint() {
    setState(() {
      showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      studyControllerProvider(widget.options).select((state) => state.value?.gamebookState),
      (prev, next) {
        if (prev == GamebookState.correctMove && next == GamebookState.findTheMove) {
          _hideHint();
        }
      },
    );

    ref.listen(
      studyControllerProvider(widget.options).select((state) => state.value?.currentChapter.id),
      (prev, next) {
        if (prev != next) {
          _hideHint();
        }
      },
    );

    final hint = ref.watch(studyControllerProvider(widget.options)).requireValue.gamebookHint;
    if (hint == null) {
      return const SizedBox.shrink();
    }
    final colorScheme = ColorScheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomPadding),
      child: showHint
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: Styles.cardBorderRadius,
              ),
              child: Text(hint, style: TextStyle(color: colorScheme.onPrimary, fontSize: 16.0)),
            )
          : SizedBox(
              height: 40.0,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    showHint = true;
                  });
                },
                child: Text(context.l10n.getAHint),
              ),
            ),
    );
  }
}
