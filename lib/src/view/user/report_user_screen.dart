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
import 'package:material_ui/material_ui.dart';

// Lila accepts 3000 characters but only includes the first 1000 in the report.
const _maxReportLength = 1000;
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
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final UserId? _reporter;
  ReportReason? _reason;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reporter = ref.read(authControllerProvider)?.user.id;
    _description = TextEditingController(
      text: switch (widget.gameId) {
        final gameId? => '${lichessGameUri(gameId)}\n\n',
        null => null,
      },
    );
    _description.selection = TextSelection.collapsed(offset: _description.text.length);
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reporter = ref.read(authControllerProvider)?.user.id;
    if (_submitting ||
        reporter != _reporter ||
        !ReportUserScreen.canReport(reporter, widget.user.id) ||
        !_formKey.currentState!.validate()) {
      return;
    }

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
          _ => 'Could not submit the report. Try again.',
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reporter = ref.watch(authControllerProvider.select((auth) => auth?.user.id));
    final canSubmit = reporter == _reporter && ReportUserScreen.canReport(reporter, widget.user.id);
    final guidance = switch (_reason) {
      .cheat || .boost => l10n.reportCheatBoostHelp,
      .stall => _provideGameLink,
      .username => l10n.reportUsernameHelp,
      _ => null,
    };

    return PopScope(
      canPop: !_submitting,
      child: PlatformScaffold(
        appBar: PlatformAppBar(title: Text(l10n.reportAUser)),
        body: Builder(
          builder: (context) => Form(
            key: _formKey,
            child: SingleChildScrollView(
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
                    onChanged: _submitting ? null : (reason) => setState(() => _reason = reason),
                    validator: (reason) => reason == null ? 'Choose a reason.' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    readOnly: _submitting,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: _maxReportLength,
                    textCapitalization: .sentences,
                    decoration: InputDecoration(
                      labelText: l10n.description,
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.length < 5) return 'Enter at least 5 characters.';
                      if (text.length > _maxReportLength) return 'Enter at most 1000 characters.';
                      if (_reason?.requiresGameLink == true && !_gameLink.hasMatch(text)) {
                        return _provideGameLink;
                      }
                      return null;
                    },
                  ),
                  if (guidance != null) Text(guidance, style: TextTheme.of(context).bodySmall),
                  if (!canSubmit || _error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        canSubmit ? _error! : 'Reopen the report to submit it from your account.',
                        style: TextStyle(color: ColorScheme.of(context).error),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: canSubmit && !_submitting ? _submit : null,
                    child: Text(_submitting ? 'Submitting report…' : 'Submit report'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
