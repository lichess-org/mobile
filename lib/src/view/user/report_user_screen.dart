import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/message/conversation_controller.dart';
import 'package:lichess_mobile/src/model/relation/relation_repository.dart';
import 'package:lichess_mobile/src/model/user/report_reason.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository.dart';
import 'package:lichess_mobile/src/model/user/user_repository_providers.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

const _maxReportLength = 3000;
const _minReportLength = 5;
const _provideGameLink = 'Please provide at least one link to a game for review.';
final _gameLink = RegExp(
  '(?:^|[^a-zA-Z0-9_.-])${RegExp.escape(lichessUri('/').authority)}'
  r'/(?:game/)?(?:\w{12}|\w{8})(?![\w-])',
);

class const ReportUserScreen({required final LightUser user, final GameId? gameId, super.key})
    extends ConsumerStatefulWidget {
  static Route<bool> buildRoute(LightUser user, {GameId? gameId}) {
    return buildScreenRoute<bool>(
      screen: ReportUserScreen(user: user, gameId: gameId),
    );
  }

  static bool canReport(UserId? reporter, UserId target) {
    return reporter != null &&
        reporter != target &&
        target.value != 'lichess' &&
        target.value != 'broadcaster';
  }

  @override
  ConsumerState<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState() extends ConsumerState<ReportUserScreen> {
  late final TextEditingController _description;
  late final String _initialDescription;
  late final UserId? _reporter;
  ReportReason? _reason;
  bool _submitting = false;
  bool _confirmingDiscard = false;
  String? _error;

  bool get _hasEdits => _reason != null || _description.text != _initialDescription;

  String? get _descriptionError {
    final text = _description.text.trim();
    if (text.length < _minReportLength) return 'Enter at least $_minReportLength characters.';
    if (_description.text.length > _maxReportLength) {
      return 'Enter at most $_maxReportLength characters.';
    }
    if (_reason?.requiresGameLink == true && !_gameLink.hasMatch(text)) return _provideGameLink;
    return null;
  }

  bool _canSubmit(UserId? reporter) =>
      !_submitting &&
      !_confirmingDiscard &&
      reporter == _reporter &&
      ReportUserScreen.canReport(reporter, widget.user.id) &&
      _reason != null &&
      _descriptionError == null;

  @override
  void initState() {
    super.initState();
    _reporter = ref.read(authControllerProvider)?.user.id;
    _initialDescription = switch (widget.gameId) {
      final gameId? => '${lichessGameUri(gameId)}\n\n',
      null => '',
    };
    _description = TextEditingController(text: _initialDescription);
    _description.selection = TextSelection.collapsed(offset: _description.text.length);
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_canSubmit(ref.read(authControllerProvider)?.user.id)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(userRepositoryProvider)
          .reportUser(widget.user.id, reason: _reason!, text: _description.text.trim());
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = switch (error) {
          ServerException(statusCode: 400) => 'Lichess rejected this report. Check the details.',
          ServerException(statusCode: 401 || 403) => 'Sign in again to submit a report.',
          ServerException(statusCode: 429) => 'Too many reports. Try again later.',
          _ =>
            'Couldn’t confirm whether your report was sent. Sending again may submit a duplicate.',
        };
      });
      return;
    }

    if (!mounted) return;
    ref.invalidate(userProvider(widget.user.id));
    ref.invalidate(conversationControllerProvider(widget.user.id));
    ref.invalidate(followingProvider);
    showSnackBar(context, 'Thanks for the report', type: .success);
    Navigator.of(context).pop(true);
  }

  Future<void> _cancel() async {
    if (_submitting || _confirmingDiscard) return;
    final navigator = Navigator.of(context);
    if (!_hasEdits) {
      navigator.pop();
      return;
    }
    setState(() => _confirmingDiscard = true);
    FocusScope.of(context).unfocus();
    final discard = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => YesNoDialog(
        title: const Text('Discard report?'),
        content: const Text('Your draft will be lost.'),
        onNo: () => Navigator.of(context).pop(false),
        onYes: () => Navigator.of(context).pop(true),
      ),
    );
    if (!mounted) return;
    if (discard == true) {
      navigator.pop();
    } else {
      setState(() => _confirmingDiscard = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reporter = ref.watch(authControllerProvider.select((auth) => auth?.user.id));
    final sameReporter =
        reporter == _reporter && ReportUserScreen.canReport(reporter, widget.user.id);
    final guidance = switch (_reason) {
      .cheat || .boost => l10n.reportCheatBoostHelp,
      .username => l10n.reportUsernameHelp,
      _ => 'Include as much detail as possible, such as relevant game links, posts, and messages.',
    };

    return PopScope<bool>(
      canPop: !_submitting && !_hasEdits,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: PlatformScaffold(
        appBar: PlatformAppBar(title: Text(l10n.reportAUser)),
        body: Builder(
          builder: (context) => SingleChildScrollView(
            padding: Styles.bodyPadding.add(MediaQuery.paddingOf(context)),
            keyboardDismissBehavior: .onDrag,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Text(l10n.user, style: TextTheme.of(context).titleSmall),
                UserFullNameWidget(user: widget.user),
                const SizedBox(height: 20),
                DropdownButtonFormField<ReportReason>(
                  isExpanded: true,
                  itemHeight: null,
                  decoration: InputDecoration(labelText: l10n.reason),
                  hint: const Text("What's the matter?"),
                  items: [
                    for (final reason in ReportReason.values)
                      DropdownMenuItem(
                        value: reason,
                        child: Text(switch (reason) {
                          .cheat => l10n.cheat,
                          .stall => 'Stalling / Leaving Games',
                          .boost => 'Sandbagging / Boosting / Match fixing',
                          .verbalAbuse => 'Verbal abuse / Cursing / Trolling',
                          .violence => 'Violence / Threats',
                          .harass => 'Harassment / Bullying / Stalking',
                          .selfHarm => 'Suicide / Self-Injury',
                          .hate => 'Hate Speech / Sexism',
                          .spam => 'Spamming',
                          .username => l10n.username,
                          .other => l10n.other,
                        }),
                      ),
                  ],
                  onChanged: _submitting
                      ? null
                      : (reason) => setState(() {
                          _reason = reason;
                          _error = null;
                        }),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  readOnly: _submitting,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: _maxReportLength,
                  maxLengthEnforcement: .none,
                  textCapitalization: .sentences,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                    labelText: l10n.description,
                    alignLabelWithHint: true,
                    counterText: '${_description.text.length}/$_maxReportLength',
                    errorText: _description.text.isEmpty && _reason?.requiresGameLink != true
                        ? null
                        : _descriptionError,
                    errorMaxLines: 2,
                  ),
                ),
                Text(
                  '$guidance ${l10n.processReportFasterInEnglish} '
                  'Maximum $_maxReportLength characters.',
                  style: TextTheme.of(context).bodySmall,
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _submitting
                        ? null
                        : () => launchUrl(Uri.https('lichess.org', '/page/report-faq')),
                    icon: const Icon(Icons.info_outline),
                    label: const Text('Read more about Lichess reports'),
                  ),
                ),
                if (!sameReporter || _error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error ?? 'Reopen the report to submit it from your account.',
                        style: TextStyle(color: ColorScheme.of(context).error),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _canSubmit(reporter) ? _submit : null,
                  child: _submitting
                      ? Semantics(label: 'Submitting report', child: const ButtonLoadingIndicator())
                      : const Text('Submit report'),
                ),
                TextButton(onPressed: _submitting ? null : _cancel, child: Text(l10n.cancel)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
