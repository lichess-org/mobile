// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get mobileAcceptDraw => '接受和棋？';

  @override
  String get mobileAccount => '账户';

  @override
  String get mobileAccountPreferences => '账户设置';

  @override
  String get mobileAccountPreferencesHelp => '这些设置将应用于您的 Lichess 账户，并在所有设备上生效。';

  @override
  String get mobileAddToStudy => '添加到研习';

  @override
  String get mobileAllGames => '所有对局';

  @override
  String get mobileAllowTakebacksAndHints => '允许悔棋和提示';

  @override
  String get mobileAppLogs => '应用日志';

  @override
  String get mobileAmoledBlack => 'Amoled 纯黑';

  @override
  String get mobileAreYouSure => '您确定吗？';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return '您确定要下载 NNUE 文件 ($param) 吗？';
  }

  @override
  String get mobileBoardPositionLandscape => '横屏模式下的棋盘位置';

  @override
  String get mobileBoardSettings => '棋盘设置';

  @override
  String get mobileBronsteinDelay => 'Bronstein 延时';

  @override
  String get mobileCancelTakebackOffer => '取消悔棋请求';

  @override
  String get mobileChallengeCreated => '挑战已创建：对局开始时您将收到通知。\n您可以在首页选项卡中访问它。';

  @override
  String get mobileChallengeFromPosition => '从局面发起挑战';

  @override
  String get mobileChapterName => '章节名称';

  @override
  String get mobileChessEngine => '国际象棋引擎';

  @override
  String get mobileChooseCustomBackground => '选择自定义背景';

  @override
  String get mobileClearButton => '清空';

  @override
  String get mobileClearMoves => '清空着法记录';

  @override
  String get mobileCodeExpiresMessage => '验证码 5 分钟后过期，且只能使用一次。';

  @override
  String get mobileCodeFieldLabel => '验证码';

  @override
  String mobileCodeLengthMessage(String param) {
    return '验证码长度为 $param 个字符。';
  }

  @override
  String get mobileCopied => '复制成功！';

  @override
  String get mobileCorrespondenceClearSavedMove => '清除已保存的着法';

  @override
  String get mobileCustomizeButton => '自定义';

  @override
  String get mobileCustomizeHomeTip => '提示：您可以在主屏幕上添加更多小组件，或移除不需要的！';

  @override
  String get mobileCustomizeHomeTipDismiss => '取消';

  @override
  String get mobileDeleteAllLogsConfirmation => '您确定要删除所有日志吗？';

  @override
  String get mobileDangerZone => '危险操作';

  @override
  String get mobileDeleteYourAccount => '删除您的账户';

  @override
  String get mobileDisplayModeCompact => '简洁模式';

  @override
  String get mobileDisplayModeDetailed => '详细模式';

  @override
  String get mobileDoYouAcceptChallenge => '您接受挑战吗？';

  @override
  String get mobileDownloadMyGames => '下载我的对局';

  @override
  String get mobileFeedbackButton => '问题反馈';

  @override
  String get mobileFilters => '筛选';

  @override
  String get mobileFlipClock => '翻转计时器';

  @override
  String get mobileFlipPiecesAfterMove => '走棋后翻转棋子和对手信息';

  @override
  String get mobileGetFeedbackOnMoves => '获取着法反馈';

  @override
  String mobileGoodDay(String param) {
    return '日安，$param';
  }

  @override
  String get mobileGoodDayWithoutName => '日安';

  @override
  String mobileGoodEvening(String param) {
    return '晚上好，$param';
  }

  @override
  String get mobileGoodEveningWithoutName => '晚上好';

  @override
  String get mobileGoodMoveButThereIsBetter => '好着，但有更好的着法';

  @override
  String get mobileHello => '您好';

  @override
  String get mobileHomeTab => '首页';

  @override
  String get mobileHttpLogs => '网络日志';

  @override
  String mobileIfAccountMatchesCodeSent(String param1, String param2) {
    return '如果账户与 $param1 匹配，系统已向该账户发送了一个 $param2 位验证码。请检查您的收件箱并在下方输入验证码。';
  }

  @override
  String get mobileInvalidOrExpiredLoginCode => '验证码无效或已过期！';

  @override
  String get mobileLocalDatabaseSize => '本地数据库大小';

  @override
  String get mobileMoveOnRelease => '松开时走棋';

  @override
  String get mobileMoveOnReleaseSubtitle => '通过点击移动棋子时，抬起手指即完成走棋，您可以滑动以更改目标棋格。';

  @override
  String get mobileMustBeLoggedIn => '您需要登录才能浏览此页面';

  @override
  String get mobileNbOfflinePuzzles => '离线谜题';

  @override
  String get mobileNewGame => '新的对局';

  @override
  String get mobileNextMistake => '下一个错着';

  @override
  String get mobileNoSearchResults => '无结果';

  @override
  String get mobileNotFollowingAnyUser => '您尚未关注任何用户';

  @override
  String get mobileOkButton => '确定';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => '离线状态下无法使用开局探索器';

  @override
  String get mobileOrImportPgnFile => '或者导入 PGN 文件';

  @override
  String get mobileOverTheBoard => '离线棋盘';

  @override
  String get mobilePasteFromClipboard => '从剪贴板粘贴';

  @override
  String get mobilePerfShortAntichess => '弃子棋';

  @override
  String get mobilePerfShortAtomic => '原子棋';

  @override
  String get mobilePerfShortBlitz => '超快棋';

  @override
  String get mobilePerfShortBullet => '子弹棋';

  @override
  String get mobilePerfShortChess960 => 'Chess960';

  @override
  String get mobilePerfShortClassical => '慢棋';

  @override
  String get mobilePerfShortCorrespondence => '通讯棋';

  @override
  String get mobilePerfShortCrazyhouse => 'Crazy';

  @override
  String get mobilePerfShortFromPosition => '来自局面';

  @override
  String get mobilePerfShortHorde => '部落棋';

  @override
  String get mobilePerfShortKingOfTheHill => '山丘之王';

  @override
  String get mobilePerfShortPuzzle => '谜题';

  @override
  String get mobilePerfShortRacingKings => '竞王棋';

  @override
  String get mobilePerfShortRapid => '快棋';

  @override
  String get mobilePerfShortThreeCheck => '三次将军';

  @override
  String get mobilePerfShortUltraBullet => '超子弹棋';

  @override
  String get mobilePgnCopied => 'PGN 复制成功！';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return '用户名包含“$param”的棋手';
  }

  @override
  String get mobilePositionLeft => '左侧';

  @override
  String get mobilePositionRight => '右侧';

  @override
  String get mobilePracticeMode => '练习模式';

  @override
  String get mobilePrefMagnifyDraggedPiece => '放大拖动的棋子';

  @override
  String get mobilePreviousPage => '上一页';

  @override
  String get mobilePuzzleHistoryDescription => '回顾您的历史解题记录';

  @override
  String get mobilePuzzleStormConfirmEndRun => '您想结束本轮挑战吗？';

  @override
  String get mobilePuzzleStormFilterNothingToShow => '暂无内容，请调整筛选条件';

  @override
  String get mobilePuzzleStormNothingToShow => '暂无内容，请先进行几轮 Puzzle Storm 挑战。';

  @override
  String get mobilePuzzleStormSubtitle => '在 3 分钟内尽可能多地解答谜题';

  @override
  String get mobilePuzzleThemesSubtitle => '解答您喜爱的开局谜题，或选择特定主题';

  @override
  String get mobilePuzzlesTab => '谜题';

  @override
  String get mobileRateThisApp => '为此应用评分';

  @override
  String get mobileRecentSearches => '最近搜索';

  @override
  String get mobileRemoveBookmark => '移除书签';

  @override
  String get mobileSelectAStudy => '选择研习';

  @override
  String get mobileSendMeACode => '向我发送验证码';

  @override
  String get mobileServerAnalysis => '服务器分析';

  @override
  String get mobileSettingsClockPosition => '棋钟位置';

  @override
  String get mobileSettingsCustomBackgroundPresets => '预设方案';

  @override
  String get mobileSettingsDraggedPieceTarget => '拖动棋子落点标记';

  @override
  String get mobileSettingsDraggedTargetCircle => '圆形';

  @override
  String get mobileSettingsDraggedTargetSquare => '方形';

  @override
  String get mobileSettingsDrawnShapeColor => '绘制图形颜色';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '该颜色将用于通过双指绘制的图形。';

  @override
  String get mobileSettingsHomeWidgets => '首页小组件';

  @override
  String get mobileSettingsImmersiveMode => '沉浸模式';

  @override
  String get mobileSettingsImmersiveModeSubtitle => '在对局时隐藏系统界面。如果屏幕边缘的系统导航手势打扰到您，则可使用此选项。适用于对局和谜题界面。';

  @override
  String get mobileSettingsMaterialDifferenceCapturedPieces => '被吃的棋子';

  @override
  String get mobileSettingsPickAnImage => '选择图像';

  @override
  String get mobileSettingsPickAnImageBlur => '模糊图像';

  @override
  String get mobileSettingsPickAnImageHelp => '自定义背景仅在深色模式下生效，建议使用深色图像。';

  @override
  String get mobileSettingsPickAnImageHideBoard => '隐藏棋盘';

  @override
  String get mobileSettingsPickAnImageShowBoard => '显示棋盘';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '滑动切换其他背景';

  @override
  String get mobileSettingsPieceShiftMethodEither => '点击或拖动';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '点击两个棋格';

  @override
  String get mobileSettingsPreferencesSaved => '您的偏好设置已保存到您的 Lichess 账户中，它们将在您的所有设备上同步。';

  @override
  String get mobileSettingsShapeDrawing => '棋盘标记';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '使用双指绘制图形：一指按住空白格，另一指拖动即可绘制。';

  @override
  String get mobileSettingsShowBorder => '显示边框';

  @override
  String get mobileSettingsTouchFeedback => '触控反馈';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '启用后，移动或吃子时设备将短暂振动。';

  @override
  String get mobileShare => '分享';

  @override
  String get mobileShareChallengeUrl => '分享挑战链接';

  @override
  String get mobileShareGamePGN => '分享 PGN';

  @override
  String get mobileShareGameURL => '分享对局链接';

  @override
  String get mobileShareLocalAnalysisPgn => '分享本地分析 PGN';

  @override
  String get mobileSharePositionAsFEN => '分享 FEN 对局代码';

  @override
  String get mobileSharePuzzle => '分享此谜题';

  @override
  String get mobileShowComments => '显示评论';

  @override
  String get mobileShowEngineLines => '显示引擎线路';

  @override
  String get mobileShowEvaluationGauge => '显示局面评估';

  @override
  String get mobileShowResult => '显示结果';

  @override
  String get mobileSignInWithBrowser => '使用浏览器登录';

  @override
  String get mobileSignInWithEmail => '使用邮箱登录';

  @override
  String get mobileSimpleDelay => '简单延时';

  @override
  String get mobileSmallBoard => '小棋盘';

  @override
  String get mobileSomethingWentWrong => '出现错误';

  @override
  String get mobileSortFriends => '好友排序';

  @override
  String get mobileStopShowingThreat => '停止显示威胁';

  @override
  String get mobileSystemColors => '跟随系统';

  @override
  String get mobileTablebaseOffline => '残局库在离线状态下不可用！';

  @override
  String get mobileTheme => '主题';

  @override
  String get mobileToBeAnnounced => '待公布';

  @override
  String get mobileTooManyLoginAttempts => '尝试次数过多，请稍后重试。';

  @override
  String get mobileTournamentCompleted => '已完成';

  @override
  String get mobileTournamentJumpToMyPage => '跳转到我的页面';

  @override
  String mobileUnsupportedVariant(String param) {
    return '此版本不支持 $param 变体';
  }

  @override
  String get mobileUseSymmetricPieces => '使用对称的棋子';

  @override
  String get mobileViewGame => '查看对局';

  @override
  String get mobileViewLicenses => '查看许可';

  @override
  String get mobileWaitingForOpponentToJoin => '等待对手加入...';

  @override
  String get mobileWatchTab => '观看';

  @override
  String get mobileWeWillEmailYouCode => '我们将通过邮件向您发送用于登录的验证码。';

  @override
  String get mobileYouCannotChallengeYourself => '您无法向自己发起挑战';

  @override
  String get activityActivity => '动态';

  @override
  String get activityHostedALiveStream => '主持了直播';

  @override
  String activityRankedInSwissTournament(String param1, String param2) {
    return '在 $param2 中排名第 #$param1 位';
  }

  @override
  String get activitySignedUp => '注册了 lichess.org 账户';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '该用户作为 $param2 已赞助 lichess.org 共 $count 个月',
    );
    return '$_temp0';
  }

  @override
  String activityPracticedNbPositions(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $param2 中解决了 $count 道习题',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解答了 $count 道谜题',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了 $count 盘 $param2 对局',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $param2 中发布了 $count 条留言',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '走了 $count 步棋',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 盘通讯棋中',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了 $count 盘通讯棋',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbVariantGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了 $count 盘 $param2 通讯棋',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新关注 $count 位棋手',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新增 $count 位关注者',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '主持了 $count 场车轮战',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '参与了 $count 场车轮战',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '创建了 $count 个新研习',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '参加了 $count 场竞技场锦标赛',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param2, String param3, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $param4 中排名第 #$count 位（前 $param2%），对局数 $param3',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbSwissTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '参加了 $count 场瑞士制锦标赛',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入了 $count 支团队',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => '竞技场';

  @override
  String get arenaArenaTournaments => '竞技场锦标赛';

  @override
  String get arenaIsItRated => '会影响等级分吗？';

  @override
  String get arenaWillBeNotified => '锦标赛开始时您会收到通知，所以请放心让此标签页保持闲置。';

  @override
  String get arenaIsRated => '本锦标赛为排位赛，会影响您的等级分。';

  @override
  String get arenaIsNotRated => '本锦标赛为休闲赛，不会影响您的等级分。';

  @override
  String get arenaSomeRated => '部分锦标赛是排位赛，会影响您的等级分。';

  @override
  String get arenaHowAreScoresCalculated => '分数如何计算？';

  @override
  String get arenaHowAreScoresCalculatedAnswer => '胜局基础得分为 2 分，和局为 1 分，负局不得分。\n如果您连续赢得两局对局，将开启双倍得分连胜，并用火焰图标表示。\n接下来的对局将继续获得双倍分数，直到您未能赢得对局为止。\n即，胜局得 4 分，和局得 2 分，负局仍不得分。\n\n例如，两场胜局后接一场和局将获得 6 分：2 + 2 + (2 x 1)';

  @override
  String get arenaBerserk => '竞技场狂暴模式';

  @override
  String get arenaBerserkAnswer => '当棋手在对局开始时点击狂暴按钮，他们将损失一半的棋钟时间，但胜局将额外获得 1 点锦标赛分数。\n\n在带有加时的时限设置中使用狂暴模式，也会取消加时（1+2 是例外，它变为 1+0）。\n\n初始时间为零的对局（0+1，0+2）无法使用狂暴模式。\n\n只有在对局中至少走满 7 步，狂暴模式才会授予额外分数。';

  @override
  String get arenaHowIsTheWinnerDecided => '获胜者如何决定？';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => '在锦标赛设定的时限结束后，得分最高的棋手将被宣布为获胜者。\n\n当两名或多名棋手得分相同时，以锦标赛表现分作为破同分依据。';

  @override
  String get arenaHowArePlayersPaired => '棋手之间如何配对？';

  @override
  String get arenaHowDoesPairingWorkAnswer => '锦标赛开始时，棋手根据其等级分进行配对。\n一旦您结束一局对局，请返回锦标赛大厅：您将被与排名相近的棋手配对。这确保了最短的等待时间，但您可能不会遇到锦标赛中的所有其他棋手。\n快速对弈并返回大厅，以进行更多对局并赢得更多分数。';

  @override
  String get arenaHowDoesItEnd => '锦标赛如何结束？';

  @override
  String get arenaHowDoesItEndAnswer => '锦标赛有一个倒计时时钟。当它归零时，锦标赛排名将冻结，并宣布获胜者。进行中的对局必须完成，但它们不计入锦标赛成绩。';

  @override
  String get arenaOtherRules => '其他重要规则';

  @override
  String get arenaThereIsACountdown => '您走第一步棋有时间限制。未在此时间内走棋将判您负于对手。';

  @override
  String get arenaThisIsPrivate => '这是私人锦标赛';

  @override
  String arenaShareUrl(String param) {
    return '分享此链接以允许他人加入：$param';
  }

  @override
  String arenaDrawStreakStandard(String param) {
    return '和棋连胜：当棋手在竞技场中连续和棋时，只有第一次和棋会获得分数，或者在标准对局中和棋步数超过 $param 步时才会得分。和棋连胜只能通过胜局来终结，负局或和局不能。';
  }

  @override
  String get arenaDrawStreakVariants => '和棋对局需达到最短步数限制才能获得分数，此限制因变体而异。下表列出了各变体的阈值。';

  @override
  String get arenaVariant => '变体';

  @override
  String get arenaMinimumGameLength => '最短对局步数';

  @override
  String get arenaHistory => '竞技场历史记录';

  @override
  String get arenaNewTeamBattle => '新建团队战';

  @override
  String get arenaStartDate => '开始日期';

  @override
  String get arenaEntryConditions => '参赛条件';

  @override
  String get arenaCustomStartDate => '自定义开始日期';

  @override
  String get arenaCustomStartDateHelp => '使用您自己的本地时区。这将覆盖“锦标赛开始前等待时间”设置';

  @override
  String get arenaAllowBerserk => '允许狂暴模式';

  @override
  String get arenaAllowBerserkHelp => '允许棋手减半其棋钟时间以获得额外得分';

  @override
  String get arenaAllowChatHelp => '允许棋手在聊天室讨论';

  @override
  String get arenaArenaStreaks => '竞技场连胜';

  @override
  String get arenaArenaStreaksHelp => '在 2 场胜局后，连续胜局授予 4 分而非 2 分。';

  @override
  String get arenaNoBerserkAllowed => '禁止狂暴模式';

  @override
  String get arenaNoArenaStreaks => '无竞技场连胜';

  @override
  String get arenaAveragePerformance => '平均表现分';

  @override
  String get arenaAverageScore => '平均得分';

  @override
  String get arenaMyTournaments => '我的锦标赛';

  @override
  String get arenaEditTournament => '编辑锦标赛';

  @override
  String get arenaEditTeamBattle => '编辑团队战';

  @override
  String get arenaDefenderLabel => '防守方：';

  @override
  String get arenaPickYourTeam => '请选择您的团队';

  @override
  String get arenaWhichTeamWillYouRepresentInThisBattle => '您将在此战中代表哪支团队？';

  @override
  String get arenaYouMustJoinOneOfTheseTeamsToParticipate => '您必须加入其中一支团队才能参与！';

  @override
  String get arenaCreated => '创建于';

  @override
  String get arenaRecentlyPlayed => '最近参与';

  @override
  String get arenaBestResults => '最佳成绩';

  @override
  String get arenaTournamentStats => '锦标赛统计';

  @override
  String get arenaRankAverageHelp => '您的排名平均值代表您在每场锦标赛中相对于总参赛人数的典型最终名次。\n这是衡量您在锦标赛中的排名表现，而非您的通用等级分。\n\n例如，排名平均值 3% 意味着您通常处于前 3% 的位置（例如在 1,000 名选手中排名第 30）。';

  @override
  String get arenaMedians => '中位数';

  @override
  String arenaAllAveragesAreX(String param) {
    return '本页所有平均值均为 $param。';
  }

  @override
  String get arenaTotal => '总计';

  @override
  String get arenaPointsAvg => '平均得分';

  @override
  String get arenaPointsSum => '总得分';

  @override
  String get arenaRankAvg => '平均排名';

  @override
  String get arenaTournamentWinners => '锦标赛获胜者';

  @override
  String get arenaTournamentShields => '锦标赛盾牌';

  @override
  String get arenaOnlyTitled => '仅限有头衔棋手';

  @override
  String get arenaOnlyTitledHelp => '需要官方头衔才能加入锦标赛';

  @override
  String get arenaTournamentPairingsAreNowClosed => '锦标赛配对现已关闭。';

  @override
  String get arenaBerserkRate => '狂暴率';

  @override
  String get arenaLeaguesAndStreamerBattles => '联赛和主播对战';

  @override
  String get arenaAllowBotAccounts => '允许机器人账户';

  @override
  String arenaAllowBotAccountsDescription(String param) {
    return '允许<a href=\'$param\' target=\'_blank\'>机器人</a>加入锦标赛并使用其引擎对弈。这通常会劝退人类棋手。';
  }

  @override
  String arenaDrawingWithinNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在前 $count 步内和棋，双方棋手均不得分。',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看全部 $count 支团队',
    );
    return '$_temp0';
  }

  @override
  String get broadcastBroadcasts => '转播';

  @override
  String get broadcastMyBroadcasts => '我的转播';

  @override
  String get broadcastLiveBroadcasts => '赛事转播';

  @override
  String get broadcastBroadcastCalendar => '转播日程表';

  @override
  String get broadcastNewBroadcast => '新建实况转播';

  @override
  String get broadcastSubscribedBroadcasts => '订阅的转播';

  @override
  String get broadcastAboutBroadcasts => '关于转播';

  @override
  String get broadcastHowToUseLichessBroadcasts => '如何使用 Lichess 转播。';

  @override
  String get broadcastTheNewRoundHelp => '新轮次将继承上一轮次的成员与贡献者。';

  @override
  String get broadcastAddRound => '添加轮次';

  @override
  String get broadcastOngoing => '进行中';

  @override
  String get broadcastUpcoming => '即将开始';

  @override
  String get broadcastRoundName => '轮次名称';

  @override
  String get broadcastTournamentName => '锦标赛名称';

  @override
  String get broadcastTournamentDescription => '锦标赛简短描述';

  @override
  String get broadcastFullDescription => '锦标赛完整描述';

  @override
  String broadcastFullDescriptionHelp(String param1, String param2) {
    return '锦标赛的详细描述（可选）。可使用 $param1 格式。长度必须少于 $param2 个字符。';
  }

  @override
  String get broadcastSourceSingleUrl => 'PGN 源文件链接';

  @override
  String get broadcastSourceUrlHelp => 'Lichess 将检查此链接以获取 PGN 更新。它必须能在互联网上公开访问。';

  @override
  String get broadcastSourceGameIds => '最多 64 个 Lichess 对局 ID，以空格分隔。';

  @override
  String broadcastStartDateTimeZone(String param) {
    return '锦标赛本地时区的开始日期：$param';
  }

  @override
  String get broadcastStartDateHelp => '如果您知道赛事开始时间（可选）';

  @override
  String get broadcastCurrentGameUrl => '当前对局链接';

  @override
  String get broadcastDownloadAllRounds => '下载所有轮次';

  @override
  String get broadcastShareThisBroadcastByUrl => '通过 URL 分享转播';

  @override
  String get broadcastDownloadPgn => '下载 PGN';

  @override
  String get broadcastResetRound => '重置此轮次';

  @override
  String get broadcastDeleteRound => '删除此轮次';

  @override
  String get broadcastPermanentlyDeleteRound => '永久删除此轮次及其所有对局？';

  @override
  String get broadcastDeleteAllGamesOfThisRound => '删除此轮次的所有对局。需要源文件处于活动状态才能重新创建它们。';

  @override
  String get broadcastEditRoundStudy => '编辑轮次研习';

  @override
  String get broadcastDeleteTournament => '删除此锦标赛';

  @override
  String get broadcastPermanentlyDeleteTournament => '永久删除该锦标赛，包括所有轮次和对局？';

  @override
  String get broadcastShowScores => '根据对局结果显示棋手得分';

  @override
  String get broadcastReplacePlayerTags => '可选：替换棋手姓名、等级分和头衔';

  @override
  String get broadcastFideFederations => 'FIDE 成员国/地区';

  @override
  String get broadcastTop10Rating => '前 10 名等级分';

  @override
  String get broadcastFidePlayers => 'FIDE 棋手';

  @override
  String get broadcastFidePlayerNotFound => '未找到 FIDE 棋手';

  @override
  String get broadcastFideProfile => 'FIDE 档案';

  @override
  String get broadcastFederation => '所属协会';

  @override
  String get broadcastAge => '年龄';

  @override
  String get broadcastUnrated => '无等级分';

  @override
  String get broadcastRecentTournaments => '近期锦标赛';

  @override
  String get broadcastOpenLichess => '在 Lichess 中打开';

  @override
  String get broadcastTeams => '团队';

  @override
  String get broadcastBoards => '棋盘';

  @override
  String get broadcastOverview => '概览';

  @override
  String get broadcastSubscribeTitle => '订阅以便在每个轮次开始时收到通知。您可以在账户设置中开启或关闭转播的铃声/推送通知。';

  @override
  String get broadcastUploadImage => '上传锦标赛图像';

  @override
  String get broadcastNoBoardsYet => '尚无棋盘。上传对局后，棋盘将在此显示。';

  @override
  String get broadcastNoPlayersYet => '尚无棋手。上传对局后，棋手将在此显示。';

  @override
  String broadcastBoardsCanBeLoaded(String param) {
    return '可通过源文件或 $param 加载棋盘。';
  }

  @override
  String broadcastStartsAfter(String param) {
    return '在 $param 后开始';
  }

  @override
  String get broadcastStartVerySoon => '转播即将开始。';

  @override
  String get broadcastNotYetStarted => '转播尚未开始。';

  @override
  String get broadcastOfficialWebsite => '官方网站';

  @override
  String get broadcastOfficialStandings => '官方排名';

  @override
  String get broadcastRegulations => '规定';

  @override
  String broadcastIframeHelp(String param) {
    return '更多选项位于 $param';
  }

  @override
  String get broadcastWebmastersPage => '站长页面';

  @override
  String get broadcastEmbedThisBroadcast => '将此转播嵌入您的网站';

  @override
  String get broadcastRatingDiff => '等级分差';

  @override
  String get broadcastGamesThisTournament => '本锦标赛对局';

  @override
  String get broadcastScore => '得分';

  @override
  String get broadcastStandingsDisclaimer => '数据统计基于赛事转播画面计算，可能与官方结果存在出入';

  @override
  String get broadcastAllTeams => '所有团队';

  @override
  String get broadcastTournamentFormat => '锦标赛赛制';

  @override
  String get broadcastTournamentLocation => '锦标赛地点';

  @override
  String get broadcastTopPlayers => '顶尖棋手';

  @override
  String get broadcastTimezone => '时区';

  @override
  String get broadcastFideRatingCategory => 'FIDE 等级分类别';

  @override
  String get broadcastOptionalDetails => '可选详细信息';

  @override
  String get broadcastPastBroadcasts => '往期转播';

  @override
  String get broadcastAllBroadcastsByMonth => '按月查看所有转播';

  @override
  String get broadcastBackToLiveMove => '返回实时着法';

  @override
  String get broadcastSinceHideResults => '由于您选择隐藏结果，为避免剧透，所有预览棋盘均为空。';

  @override
  String get broadcastLiveboard => '实时棋盘';

  @override
  String get broadcastCommunityBroadcast => '社区转播';

  @override
  String broadcastCreatedAndManagedBy(String param) {
    return '由 $param 创建和管理。';
  }

  @override
  String get broadcastMatchPoints => '赛事分数';

  @override
  String get broadcastGamePoints => '对局分数';

  @override
  String get broadcastMatches => '场次';

  @override
  String get broadcastMatchHistory => '赛事历史';

  @override
  String get broadcastTeamResults => '战队成绩';

  @override
  String broadcastTermsAutomaticallyTranslated(String param) {
    return '以下词语将被自动翻译：$param。';
  }

  @override
  String broadcastRoundX(String param) {
    return '第 $param 轮';
  }

  @override
  String get broadcastDefaultRoundNameHelp => '保留默认名称会将其自动翻译为其他语言。';

  @override
  String get broadcastOpenTournament => '公开组';

  @override
  String get broadcastWomenTournament => '女子组';

  @override
  String get broadcastMenTournament => '男子组';

  @override
  String get broadcastGirlsTournament => '女子组';

  @override
  String get broadcastBoysTournament => '男子组';

  @override
  String broadcastOpenUnderXAgeTournament(String param) {
    return '公开U$param';
  }

  @override
  String broadcastGirlsUnderXAgeTournament(String param) {
    return '女子U$param';
  }

  @override
  String broadcastBoysUnderXAgeTournament(String param) {
    return '男子U$param';
  }

  @override
  String get broadcastQuarterfinals => '四分之一决赛';

  @override
  String get broadcastSemifinals => '半决赛';

  @override
  String get broadcastFinals => '决赛';

  @override
  String get broadcastTiebreaks => '加赛';

  @override
  String broadcastGameX(String param) {
    return '第 $param 局';
  }

  @override
  String get broadcastKnockouts => '淘汰赛';

  @override
  String get broadcastPinPlayer => '固定棋手';

  @override
  String broadcastUnderXAgeTournament(String param) {
    return 'U$param';
  }

  @override
  String broadcastUnderXEloTournament(String param) {
    return 'U$param';
  }

  @override
  String get broadcastMentionPositionInChat => '在聊天中提及该局面';

  @override
  String broadcastNbBroadcasts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 转播',
    );
    return '$_temp0';
  }

  @override
  String broadcastNbViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 名观众',
    );
    return '$_temp0';
  }

  @override
  String challengeChallengesX(String param1) {
    return '挑战：$param1';
  }

  @override
  String get challengeChallengeToPlay => '发起挑战';

  @override
  String get challengeChallengeDeclined => '挑战已拒绝';

  @override
  String get challengeChallengeAccepted => '挑战已接受';

  @override
  String get challengeChallengeCanceled => '挑战已取消';

  @override
  String get challengeRegisterToSendChallenges => '请注册后再向此用户发送挑战';

  @override
  String challengeYouCannotChallengeX(String param) {
    return '您不能挑战 $param';
  }

  @override
  String challengeXDoesNotAcceptChallenges(String param) {
    return '$param 不接受挑战';
  }

  @override
  String challengeYourXRatingIsTooFarFromY(String param1, String param2) {
    return '您的 $param1 等级分与 $param2 相差太远';
  }

  @override
  String challengeCannotChallengeDueToProvisionalXRating(String param) {
    return '由于您的 $param 等级分不稳定，无法发起挑战';
  }

  @override
  String challengeXOnlyAcceptsChallengesFromFriends(String param) {
    return '$param 只接受来自好友的挑战';
  }

  @override
  String get challengeDeclineGeneric => '我目前不接受挑战';

  @override
  String get challengeDeclineLater => '我现在不方便对弈，请稍后再邀请';

  @override
  String get challengeDeclineTooFast => '这个时限对我来说太快了，请发起一个更慢的对局挑战';

  @override
  String get challengeDeclineTooSlow => '这个时限对我来说太慢了，请发起一个更快的对局挑战';

  @override
  String get challengeDeclineTimeControl => '我不接受此时限设置的挑战';

  @override
  String get challengeDeclineRated => '请向我发起排位挑战';

  @override
  String get challengeDeclineCasual => '请向我发起休闲挑战';

  @override
  String get challengeDeclineStandard => '我目前不接受变体挑战';

  @override
  String get challengeDeclineVariant => '我现在不愿意下这个变体';

  @override
  String get challengeDeclineNoBot => '我不接受来自机器人的挑战';

  @override
  String get challengeDeclineOnlyBot => '我只接受来自机器人的挑战';

  @override
  String get challengeInviteLichessUser => '或邀请一位 Lichess 用户：';

  @override
  String get coachLichessCoaches => 'Lichess 教练';

  @override
  String get coachLocation => '所在地区';

  @override
  String get coachLanguages => '语言';

  @override
  String get coachRating => '等级分';

  @override
  String get coachHourlyRate => '每小时费用';

  @override
  String get coachAvailability => '是否接受新学生';

  @override
  String get coachAccepting => '接收学生';

  @override
  String get coachNotAccepting => '目前不接收学生';

  @override
  String get coachSendPM => '发送私信';

  @override
  String get coachAboutMe => '自我介绍';

  @override
  String get coachPlayingExperience => '对弈经验';

  @override
  String get coachTeachingExperience => '教学经验';

  @override
  String get coachOtherExperiences => '其他经验';

  @override
  String get coachBestSkills => '最擅长的技能';

  @override
  String get coachTeachingMethod => '教学方法';

  @override
  String get coachPublicStudies => '公开研习';

  @override
  String get coachYoutubeVideos => 'YouTube 视频';

  @override
  String get coachAllCountries => '所有国家/地区';

  @override
  String get coachLastLogin => '最后登录';

  @override
  String get coachLichessRating => 'Lichess 等级分';

  @override
  String get contactContact => '联系我们';

  @override
  String get contactContactLichess => '联系 Lichess';

  @override
  String get coordinatesCoordinates => '坐标';

  @override
  String get coordinatesCoordinateTraining => '坐标训练';

  @override
  String coordinatesAverageScoreAsWhiteX(String param) {
    return '白方平均得分：$param';
  }

  @override
  String coordinatesAverageScoreAsBlackX(String param) {
    return '黑方平均得分：$param';
  }

  @override
  String get coordinatesKnowingTheChessBoard => '掌握国际象棋棋盘坐标是一项非常重要的技能，原因如下：';

  @override
  String get coordinatesMostChessCourses => '大多数国际象棋课程和练习都广泛使用代数记谱法。';

  @override
  String get coordinatesTalkToYourChessFriends => '这能让您与棋手交流更容易，因为你们都理解“国际象棋的语言”。';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => '如果您能快速识别坐标，就能更有效地分析对局。';

  @override
  String get coordinatesACoordinateAppears => '坐标将在棋盘上出现，您必须点击对应的棋格。';

  @override
  String get coordinatesASquareIsHighlightedExplanation => '棋格将在棋盘上高亮显示，您必须输入其坐标（例如“e4”）。';

  @override
  String get coordinatesYouHaveThirtySeconds => '您有 30 秒时间来尽可能多地正确匹配棋格！';

  @override
  String get coordinatesGoAsLongAsYouWant => '没有时间限制，尽情练习吧！';

  @override
  String get coordinatesShowCoordinates => '显示坐标';

  @override
  String get coordinatesShowCoordsOnAllSquares => '在每个棋格上显示坐标';

  @override
  String get coordinatesShowPieces => '显示棋子';

  @override
  String get coordinatesStartTraining => '开始训练';

  @override
  String get coordinatesFindSquare => '寻找棋格';

  @override
  String get coordinatesNameSquare => '棋格坐标';

  @override
  String get coordinatesPracticeOnlySomeFilesAndRanks => '仅练习特定横线与纵线';

  @override
  String get coordinatesEnterTheCoordinate => '输入坐标';

  @override
  String coordinatesPressEnterToStart(String param) {
    return '按 $param 开始';
  }

  @override
  String get learnLearnChess => '学习国象';

  @override
  String get learnByPlaying => '边学边玩！';

  @override
  String learnProgressX(String param) {
    return '进度：$param';
  }

  @override
  String get learnResetMyProgress => '重置我的进度';

  @override
  String get learnYouWillLoseAllYourProgress => '您将丢失所有进度！';

  @override
  String get learnPlay => '开始玩！';

  @override
  String get learnChessPieces => '棋子';

  @override
  String get learnTheRook => '车';

  @override
  String get learnItMovesInStraightLines => '它沿直线移动';

  @override
  String get learnRookIntro => '车是威力强大的棋子。准备好指挥它了吗？';

  @override
  String get learnRookGoal => '点击车\n将它移动到星星上！';

  @override
  String get learnGrabAllTheStars => '吃掉所有的星星！';

  @override
  String get learnTheFewerMoves => '移动的次数越少，\n获得的分数越高！';

  @override
  String get learnUseTwoRooks => '使用双车，\n加快速度！';

  @override
  String get learnRookComplete => '恭喜！您已成功掌握了车。';

  @override
  String get learnTheBishop => '象';

  @override
  String get learnItMovesDiagonally => '它沿斜线移动';

  @override
  String get learnBishopIntro => '接下来我们将学习如何操纵象！';

  @override
  String get learnYouNeedBothBishops => '一个白格象，\n一个黑格象，\n两者您都需要！';

  @override
  String get learnBishopComplete => '恭喜！您可以指挥象了。';

  @override
  String get learnTheQueen => '后';

  @override
  String get learnQueenCombinesRookAndBishop => '后 = 车 + 象';

  @override
  String get learnQueenIntro => '最强大的棋子登场。女皇陛下——后！';

  @override
  String get learnQueenComplete => '恭喜！后对您已无秘密可言。';

  @override
  String get learnTheKing => '王';

  @override
  String get learnTheMostImportantPiece => '最重要的棋子';

  @override
  String get learnKingIntro => '您就是王。若您在战斗中倒下，对局就输了。';

  @override
  String get learnTheKingIsSlow => '王移动缓慢';

  @override
  String get learnLastOne => '最后一关！';

  @override
  String get learnKingComplete => '您现在已是位合格的指挥官啦！';

  @override
  String get learnTheKnight => '马';

  @override
  String get learnItMovesInAnLShape => '它沿 L 字形移动';

  @override
  String get learnKnightIntro => '这里有个挑战等着您。马…是一种难以捉摸的棋子。';

  @override
  String get learnKnightsHaveAFancyWay => '马以华丽的方式四处跳动！';

  @override
  String get learnKnightsCanJumpOverObstacles => '马可以跳过障碍！\n逃脱并征服所有星星！';

  @override
  String get learnKnightComplete => '恭喜！您已是位专业的驯马师啦。';

  @override
  String get learnThePawn => '兵';

  @override
  String get learnItMovesForwardOnly => '它只能向前移动';

  @override
  String get learnPawnIntro => '兵很弱小，但它们蕴含着巨大的潜力。';

  @override
  String get learnPawnsMoveOneSquareOnly => '兵一次只能走一格。\n但当它们到达棋盘的另一端时，会升变成更强的棋子！';

  @override
  String get learnMostOfTheTimePromotingToAQueenIsBest => '大多数时候升变为后是最好的。\n但有时升变为马会很管用！';

  @override
  String get learnPawnsMoveForward => '兵向前直行，\n但斜着吃子！';

  @override
  String get learnCaptureThenPromote => '吃子，然后升变！';

  @override
  String get learnUseAllThePawns => '使用所有的兵！\n无需升变。';

  @override
  String get learnAPawnOnTheSecondRank => '位于第二横线的兵可以一次移动两格！';

  @override
  String get learnGrabAllTheStarsNoNeedToPromote => '获取所有星星！\n无需升变。';

  @override
  String get learnPawnComplete => '恭喜！兵对您已无秘密可言。';

  @override
  String get learnPawnPromotion => '兵升变';

  @override
  String get learnYourPawnReachedTheEndOfTheBoard => '您的兵到达了棋盘底线！';

  @override
  String get learnItNowPromotesToAStrongerPiece => '现在它将升变为一个更强的棋子。';

  @override
  String get learnSelectThePieceYouWant => '请选择您想要升变为的棋子。';

  @override
  String get learnFundamentals => '基础';

  @override
  String get learnCapture => '吃子';

  @override
  String get learnTakeTheEnemyPieces => '吃掉对方的棋子';

  @override
  String get learnCaptureIntro => '找出对方未被保护的棋子，并吃掉它们！';

  @override
  String get learnTakeTheBlackPieces => '吃掉黑方的棋子！';

  @override
  String get learnTakeTheBlackPiecesAndDontLoseYours => '吃掉黑棋，\n保住白棋！';

  @override
  String get learnCaptureComplete => '恭喜！您知道如何用棋子战斗了！';

  @override
  String get learnProtection => '保护';

  @override
  String get learnKeepYourPiecesSafe => '确保己方棋子安全';

  @override
  String get learnProtectionIntro => '找出对方正在攻击的棋子，并保护它们！';

  @override
  String get learnProtectionComplete => '恭喜！没有丢失的棋子就是您赢得的棋子！';

  @override
  String get learnEscape => '您正被攻击！\n避开威胁！';

  @override
  String get learnNoEscape => '无法避开，\n但您可以防守！';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => '别让对方吃掉，\n任何无保护的棋子！';

  @override
  String get learnCombat => '攻防';

  @override
  String get learnCaptureAndDefendPieces => '吃子与保护';

  @override
  String get learnCombatIntro => '优秀的战士懂得攻守兼备！';

  @override
  String get learnCombatComplete => '恭喜！您知道如何用棋子战斗了！';

  @override
  String get learnCheckInOne => '一步将';

  @override
  String get learnAttackTheOpponentsKing => '攻击对方的王';

  @override
  String get learnCheckInOneIntro => '要将军对方，就得攻击对方的王。他们必须应将！';

  @override
  String get learnCheckInOneGoal => '一步之内，\n瞄准对方的王！';

  @override
  String get learnCheckInOneComplete => '恭喜！您将军了对方，迫使他们应将！';

  @override
  String get learnOutOfCheck => '应将';

  @override
  String get learnDefendYourKing => '保护您的王';

  @override
  String get learnOutOfCheckIntro => '您被将军了！您必须逃跑或应将。';

  @override
  String get learnEscapeWithTheKing => '请将王移开！';

  @override
  String get learnTheKingCannotEscapeButBlock => '王无法逃跑，\n但您可以挡住攻击！';

  @override
  String get learnYouCanGetOutOfCheckByTaking => '您可以通过吃掉攻击的棋子来应将。';

  @override
  String get learnThisKnightIsCheckingThroughYourDefenses => '这匹马正穿过您的防线对您将军！';

  @override
  String get learnEscapeOrBlock => '请将王移开或应将！';

  @override
  String get learnOutOfCheckComplete => '恭喜！您的王永远不会被吃掉，确保您能应将！';

  @override
  String get learnMateInOne => '一步杀';

  @override
  String get learnDefeatTheOpponentsKing => '击败对方的王';

  @override
  String get learnMateInOneIntro => '当对方无法应将时，您就赢了。';

  @override
  String get learnAttackYourOpponentsKing => '以无法被应将的方式，\n攻击对方的王！';

  @override
  String get learnMateInOneComplete => '恭喜！这就是您赢得国际象棋对局的方式！';

  @override
  String get learnIntermediate => '进阶';

  @override
  String get learnBoardSetup => '棋盘布置';

  @override
  String get learnHowTheGameStarts => '对局如何开始';

  @override
  String get learnBoardSetupIntro => '两军对峙，准备战斗';

  @override
  String get learnThisIsTheInitialPosition => '这是每盘国际象棋对局的起始局面！\n走任意一步以继续。';

  @override
  String get learnFirstPlaceTheRooks => '首先是车！\n放在棋盘角落里';

  @override
  String get learnThenPlaceTheKnights => '然后是马！\n放在车的内侧';

  @override
  String get learnPlaceTheBishops => '接下来是象！\n放在马的内侧';

  @override
  String get learnPlaceTheQueen => '其次是后！\n黑后在黑格，白后在白格';

  @override
  String get learnPlaceTheKing => '最后是王！\n放在后的旁边';

  @override
  String get learnPawnsFormTheFrontLine => '兵构成前线，\n请走任意棋子继续';

  @override
  String get learnBoardSetupComplete => '恭喜！您知道如何布置棋盘了。';

  @override
  String get learnCastling => '王车易位';

  @override
  String get learnEnPassant => '吃过路兵';

  @override
  String get learnTheSpecialKingMove => '王的特殊走法';

  @override
  String get learnCastlingIntro => '将您的王带到安全地带，并调动您的车用于进攻！';

  @override
  String get learnCastleKingSide => '请将您的王移动两格\n进行王翼易位！';

  @override
  String get learnCastleQueenSide => '请将您的王移动两格\n进行后翼易位！';

  @override
  String get learnTheKnightIsInTheWay => '马挡在路上！\n移开它，然后进行王翼易位。';

  @override
  String get learnCastleKingSideMovePiecesFirst => '进行王翼易位！\n您需要先移开其他棋子。';

  @override
  String get learnCastleQueenSideMovePiecesFirst => '进行后翼易位！\n您需要先移开其他棋子。';

  @override
  String get learnYouCannotCastleIfMoved => '如果王或车已经移动过，\n您就不能易位啦。';

  @override
  String get learnYouCannotCastleIfAttacked => '如果王在移动路径上被攻击，您就不能易位。\n请先挡住将军，然后易位！';

  @override
  String get learnFindAWayToCastleKingSide => '请设法进行王翼易位！';

  @override
  String get learnFindAWayToCastleQueenSide => '请设法进行后翼易位！';

  @override
  String get learnCastlingComplete => '恭喜！在对局中，您几乎总是应该进行易位。';

  @override
  String get learnTheSpecialPawnMove => '兵的特殊走法';

  @override
  String get learnEnPassantIntro => '当对方的兵移动了两格时，您可以像它只移动了一格那样吃掉它。';

  @override
  String get learnBlackJustMovedThePawnByTwoSquares => '黑方刚刚将兵移动了两格！\n请吃过路兵。';

  @override
  String get learnEnPassantOnlyWorksImmediately => '吃过路兵仅在对方刚移动兵之后立即有效。';

  @override
  String get learnEnPassantOnlyWorksOnFifthRank => '只有当您的兵位于第 5 横线时，吃过路兵才有效。';

  @override
  String get learnTakeAllThePawnsEnPassant => '通过吃过路兵吃掉所有敌兵！';

  @override
  String get learnEnPassantComplete => '恭喜！您已经学会吃过路兵。';

  @override
  String get learnStalemate => '逼和';

  @override
  String get learnTheGameIsADraw => '对局为和棋';

  @override
  String get learnStalemateIntro => '当一方未被将军且没有合法着法可走时，即为逼和。\n对局和棋：无人获胜，无人落败。';

  @override
  String get learnStalemateGoal => '达成黑方逼和：\n- 黑方无处可走\n- 且没有将军';

  @override
  String get learnStalemateComplete => '恭喜！逼和总比被将杀好！';

  @override
  String get learnAdvanced => '高级';

  @override
  String get learnPieceValue => '子力价值';

  @override
  String get learnEvaluatePieceStrength => '评估棋子价值';

  @override
  String get learnPieceValueIntro => '机动性高的棋子价值更高！\n后 = 9 分\n车 = 5 分\n象 = 3 分\n马 = 3 分\n兵 = 1 分\n王是无价的！失去它就意味着输掉对局。';

  @override
  String get learnQueenOverBishop => '吃掉价值最高的棋子！\n后 > 象';

  @override
  String get learnPieceValueExchange => '吃掉价值最高的棋子！\n但请不要用高价值棋子兑换低价值棋子。';

  @override
  String get learnPieceValueLegal => '吃掉价值最高的棋子！\n请确保您的着法是合法的！';

  @override
  String get learnTakeThePieceWithTheHighestValue => '吃掉价值最高的棋子！';

  @override
  String get learnPieceValueComplete => '恭喜！您知道了子力价值！\n后 = 9 分\n车 = 5 分\n象 = 3 分\n马 = 3 分\n兵 = 1 分';

  @override
  String get learnCheckInTwo => '两步将';

  @override
  String get learnTwoMovesToGiveCheck => '两步棋将军对方';

  @override
  String get learnCheckInTwoIntro => '找出正确的两步棋组合，来将军对方的王！';

  @override
  String get learnCheckInTwoGoal => '两步之内威胁对方的王！';

  @override
  String get learnCheckInTwoComplete => '恭喜！您将军了对方，迫使他们保护自己的王！';

  @override
  String get learnWhatNext => '接下来呢？';

  @override
  String get learnYouKnowHowToPlayChess => '您已经学会如何下国际象棋了，恭喜！您想成为更强的棋手吗？';

  @override
  String get learnRegister => '注册';

  @override
  String get learnGetAFreeLichessAccount => '获取免费的 Lichess 账户';

  @override
  String get learnPractice => '练习';

  @override
  String get learnLearnCommonChessPositions => '学习常见的国际象棋局面';

  @override
  String get learnPuzzles => '谜题';

  @override
  String get learnExerciseYourTacticalSkills => '锻炼您的战术技巧';

  @override
  String get learnVideos => '视频';

  @override
  String get learnWatchInstructiveChessVideos => '观看有教学意义的国际象棋视频';

  @override
  String get learnPlayPeople => '与他人对弈';

  @override
  String get learnOpponentsFromAroundTheWorld => '来自世界各地的棋手';

  @override
  String get learnPlayMachine => '与电脑对弈';

  @override
  String get learnTestYourSkillsWithTheComputer => '和不同等级的电脑对弈';

  @override
  String get learnLetsGo => '开始！';

  @override
  String learnStageX(String param) {
    return '阶段 $param';
  }

  @override
  String get learnAwesome => '太棒了！';

  @override
  String get learnExcellent => '优秀！';

  @override
  String get learnGreatJob => '做得好！';

  @override
  String get learnPerfect => '完美！';

  @override
  String get learnOutstanding => '出类拔萃！';

  @override
  String get learnWayToGo => '干得漂亮！';

  @override
  String get learnYesYesYes => '好，好，非常好！';

  @override
  String get learnYoureGoodAtThis => '您很有潜力！';

  @override
  String get learnNailedIt => '漂亮！';

  @override
  String get learnRightOn => '完全正确！';

  @override
  String learnStageXComplete(String param) {
    return '阶段 $param 完成';
  }

  @override
  String get learnNext => '继续';

  @override
  String learnNextX(String param) {
    return '下一项：$param';
  }

  @override
  String get learnBackToMenu => '返回菜单';

  @override
  String get learnPuzzleFailed => '解题失败！';

  @override
  String get learnRetry => '重试';

  @override
  String get patronDonate => '赞助';

  @override
  String get patronLichessPatron => 'Lichess 赞助者';

  @override
  String get patronBecomePatron => '成为 Lichess 赞助者';

  @override
  String perfStatPerfStats(String param) {
    return '$param 战绩';
  }

  @override
  String get perfStatViewTheGames => '查看对局';

  @override
  String get perfStatProvisional => '暂定';

  @override
  String get perfStatNotEnoughRatedGames => '已进行的排位对局数量不足，无法建立可靠的等级分。';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return '最近 $param 局后的变化：';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return '等级分偏差值：$param';
  }

  @override
  String perfStatRatingDeviationTooltip(String param1, String param2, String param3) {
    return '该数值越低，表示等级分越稳定。若高于 $param1，则等级分被视为暂定状态。若想被纳入排行榜，此数值需低于 $param2（标准）或 $param3（变体）。';
  }

  @override
  String get perfStatTotalGames => '对局总数';

  @override
  String get perfStatRatedGames => '排位对局数';

  @override
  String get perfStatTournamentGames => '锦标赛对局数';

  @override
  String get perfStatBerserkedGames => '狂暴对局数';

  @override
  String get perfStatTimeSpentPlaying => '对局总时长';

  @override
  String get perfStatAverageOpponent => '对手平均等级分';

  @override
  String get perfStatVictories => '胜局';

  @override
  String get perfStatDefeats => '负局';

  @override
  String get perfStatDisconnections => '断线';

  @override
  String get perfStatNotEnoughGames => '对局数量不足';

  @override
  String perfStatHighestRating(String param) {
    return '最高等级分：$param';
  }

  @override
  String perfStatLowestRating(String param) {
    return '最低等级分：$param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '自 $param1 至 $param2';
  }

  @override
  String get perfStatWinningStreak => '连胜';

  @override
  String get perfStatLosingStreak => '连败';

  @override
  String perfStatLongestStreak(String param) {
    return '最长连胜/连败：$param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return '当前连胜/连败：$param';
  }

  @override
  String get perfStatBestRated => '最佳胜利';

  @override
  String get perfStatGamesInARow => '连续对局';

  @override
  String get perfStatLessThanOneHour => '对局间隔小于一小时';

  @override
  String get perfStatMaxTimePlaying => '单次最长对局时长';

  @override
  String get perfStatNow => '现在';

  @override
  String get practiceMakesPerfect => '让棋艺臻于完美';

  @override
  String get practiceSignUpToSaveYourProgress => '注册以保存您的进度';

  @override
  String get practiceSecHeadCheckmates => '将杀';

  @override
  String get practiceSecHeadFundamentalTactics => '基础战术';

  @override
  String get practiceSecHeadAdvancedTactics => '高级战术';

  @override
  String get practiceSecHeadPawnEndgames => '兵残局';

  @override
  String get practiceSecHeadRookEndgames => '车残局';

  @override
  String get practiceStNamPieceCheckmatesI => '棋子将杀 I';

  @override
  String get practiceStNamCheckmatePatternsI => '将杀模式 I';

  @override
  String get practiceStNamCheckmatePatternsII => '将杀模式 II';

  @override
  String get practiceStNamCheckmatePatternsIII => '将杀模式 III';

  @override
  String get practiceStNamCheckmatePatternsIV => '将杀模式 IV';

  @override
  String get practiceStNamPieceCheckmatesII => '棋子将杀 II';

  @override
  String get practiceStNamKnightAndBishopMate => '马象将杀';

  @override
  String get practiceStNamThePin => '牵制';

  @override
  String get practiceStNamTheSkewer => '串击';

  @override
  String get practiceStNamTheFork => '捉双';

  @override
  String get practiceStNamDiscoveredAttacks => '闪击';

  @override
  String get practiceStNamDoubleCheck => '双将';

  @override
  String get practiceStNamOverloadedPieces => '子力超载';

  @override
  String get practiceStNamZwischenzug => '过渡着';

  @override
  String get practiceStNamXRay => '透视';

  @override
  String get practiceStNamZugzwang => '楚茨文格';

  @override
  String get practiceStNamInterference => '拦截';

  @override
  String get practiceStNamGreekGift => '希腊礼物';

  @override
  String get practiceStNamDeflection => '引离';

  @override
  String get practiceStNamAttraction => '引入';

  @override
  String get practiceStNamUnderpromotion => '低升变';

  @override
  String get practiceStNamDesperado => '亡命着法';

  @override
  String get practiceStNamCounterCheck => '反将';

  @override
  String get practiceStNamUndermining => '削弱';

  @override
  String get practiceStNamClearance => '腾挪';

  @override
  String get practiceStNamKeySquares => '关键格';

  @override
  String get practiceStNamOpposition => '对王';

  @override
  String get practiceStNam7thRankRookPawn => '车占七线';

  @override
  String get practiceStNamBasicRookEndgames => '基础车残局';

  @override
  String get practiceStNamIntermediateRookEndings => '进阶车残局';

  @override
  String get practiceStNamPracticalRookEndings => '实战车残局';

  @override
  String get practiceStDesBasicCheckmates => '基础将杀';

  @override
  String get practiceStDesRecognizeThePatterns => '识别模式';

  @override
  String get practiceStDesChallengingCheckmates => '高难将杀';

  @override
  String get practiceStDesInteractiveLesson => '互动课程';

  @override
  String get practiceStDesPinItToWinIt => '牵制制胜';

  @override
  String get practiceStDesYumSkewers => '美味 - 串击！';

  @override
  String get practiceStDesUseTheForkLuke => '用叉子（捉双）吧，卢克';

  @override
  String get practiceStDesIncludingDiscoveredChecks => '包括闪将';

  @override
  String get practiceStDesAVeryPowerfulTactic => '非常强大的战术';

  @override
  String get practiceStDesTheyHaveTooMuchWork => '棋子负担过重';

  @override
  String get practiceStDesInBetweenMoves => '中间着';

  @override
  String get practiceStDesAttackingThroughAnEnemyPiece => '穿透敌方棋子发动攻击';

  @override
  String get practiceStDesBeingForcedToMove => '被迫行棋';

  @override
  String get practiceStDesInterposeAPieceToGreatEffect => '有效拦截';

  @override
  String get practiceStDesStudyTheGreekGiftSacrifice => '研究希腊礼物弃子（古典弃象）';

  @override
  String get practiceStDesDistractingADefender => '引离防守子力';

  @override
  String get practiceStDesLureAPieceToABadSquare => '引诱棋子至劣格';

  @override
  String get practiceStDesPromoteButNotToAQueen => '升变 - 但不要升为后！';

  @override
  String get practiceStDesAPieceIsLostButItCanStillHelp => '棋子虽失，仍能发挥作用';

  @override
  String get practiceStDesRespondToACheckWithACheck => '以将军回应将军';

  @override
  String get practiceStDesRemoveTheDefendingPiece => '消除防守子力';

  @override
  String get practiceStDesGetOutOfTheWay => '让开道路！';

  @override
  String get practiceStDesReachAKeySquare => '抵达关键格';

  @override
  String get practiceStDesTakeTheOpposition => '夺取对王';

  @override
  String get practiceStDesVersusAQueen => '对抗王后';

  @override
  String get practiceStDesAndPassiveRookVsRook => '消极车对车';

  @override
  String get practiceStDesLucenaAndPhilidor => '卢塞纳与菲利多尔局面';

  @override
  String get practiceStDesBroadenYourKnowledge => '拓展您的知识';

  @override
  String get practiceStDesRookEndingsWithSeveralPawns => '多兵车残局';

  @override
  String get preferencesPreferences => '偏好设置';

  @override
  String get preferencesDisplay => '界面设置';

  @override
  String get preferencesPrivacy => '隐私设置';

  @override
  String get preferencesNotifications => '通知';

  @override
  String get preferencesPieceAnimation => '棋子动画';

  @override
  String get preferencesMaterialDifference => '子力差距';

  @override
  String get preferencesBoardHighlights => '棋盘高亮（最后一步与将军）';

  @override
  String get preferencesPieceDestinations => '棋子落点（有效着法及预走棋）';

  @override
  String get preferencesBoardCoordinates => '棋盘坐标 (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => '对局时显示可走着法';

  @override
  String get preferencesPgnPieceNotation => '记谱方式';

  @override
  String get preferencesChessPieceSymbol => '棋子符号';

  @override
  String get preferencesPgnLetter => '字母 (K, Q, R, B, N)';

  @override
  String get preferencesZenMode => '禅意模式';

  @override
  String get preferencesShowPlayerRatings => '显示等级分';

  @override
  String get preferencesShowFlairs => '显示棋手图标';

  @override
  String get preferencesExplainShowPlayerRatings => '此功能将隐藏 Lichess 上的所有等级分，以帮助您专注于对局。排位对局仍会影响您的等级分，这只是关于您所看到的内容。';

  @override
  String get preferencesDisplayBoardResizeHandle => '调整棋盘大小';

  @override
  String get preferencesOnlyOnInitialPosition => '仅初始局面';

  @override
  String get preferencesInGameOnly => '仅在对局中';

  @override
  String get preferencesExceptInGame => '除对局外';

  @override
  String get preferencesChessClock => '棋钟';

  @override
  String get preferencesTenthsOfSeconds => '显示十分之一秒';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => '当剩余时间小于 10 秒时';

  @override
  String get preferencesHorizontalGreenProgressBars => '显示绿色进度条';

  @override
  String get preferencesSoundWhenTimeGetsCritical => '时间不足时声音提醒';

  @override
  String get preferencesGiveMoreTime => '给对方更多时间';

  @override
  String get preferencesGameBehavior => '对局行为';

  @override
  String get preferencesHowDoYouMovePieces => '您想如何移动棋子？';

  @override
  String get preferencesClickTwoSquares => '点起始位置和终止位置';

  @override
  String get preferencesDragPiece => '拖动棋子';

  @override
  String get preferencesBothClicksAndDrag => '两者都行';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => '预走棋（在对手回合时走棋）';

  @override
  String get preferencesTakebacksWithOpponentApproval => '悔棋（需对手同意）';

  @override
  String get preferencesInCasualGamesOnly => '仅限休闲对局';

  @override
  String get preferencesPromoteToQueenAutomatically => '自动升变为后';

  @override
  String get preferencesExplainPromoteToQueenAutomatically => '按住 Ctrl 键以临时禁用自动升变';

  @override
  String get preferencesWhenPremoving => '预走棋時';

  @override
  String get preferencesClaimDrawOnThreefoldRepetitionAutomatically => '在三次重复局面时自动提和';

  @override
  String get preferencesWhenTimeRemainingLessThanThirtySeconds => '当剩余时间小于 30 秒时';

  @override
  String get preferencesMoveConfirmation => '着法确认';

  @override
  String get preferencesExplainCanThenBeTemporarilyDisabled => '可在对局中通过棋盘菜单禁用';

  @override
  String get preferencesInCorrespondenceGames => '通讯棋';

  @override
  String get preferencesCorrespondenceAndUnlimited => '通讯棋和无时限对局';

  @override
  String get preferencesConfirmResignationAndDrawOffers => '确认认输和提和请求';

  @override
  String get preferencesCastleByMovingTheKingTwoSquaresOrOntoTheRook => '王车易位方式';

  @override
  String get preferencesCastleByMovingTwoSquares => '将王移动两格';

  @override
  String get preferencesCastleByMovingOntoTheRook => '将王移到车上';

  @override
  String get preferencesInputMovesWithTheKeyboard => '使用键盘输入着法';

  @override
  String get preferencesInputMovesWithVoice => '使用语音输入着法';

  @override
  String get preferencesSnapArrowsToValidMoves => '箭头吸附至有效着法';

  @override
  String get preferencesSayGgWpAfterLosingOrDrawing => '输棋、和棋后自动发送：“厉害，玩得不错！”';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => '您的偏好设置已保存。';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => '在棋盘上滚动以复盘着法';

  @override
  String get preferencesCorrespondenceEmailNotification => '每日发送邮件通知您正在进行的通讯棋';

  @override
  String get preferencesNotifyStreamStart => '主播开播';

  @override
  String get preferencesNotifyDirectMessage => '新的私信';

  @override
  String get preferencesNotifyForumMentions => '论坛提及';

  @override
  String get preferencesNotifyStudyInvites => '研习邀请';

  @override
  String get preferencesNotifyGameEvent => '通信棋更新';

  @override
  String get preferencesNotifyChallenge => '挑战';

  @override
  String get preferencesNotifyTournamentStartReminders => '锦标赛开始提醒';

  @override
  String get preferencesNotifyBroadcasts => '转播';

  @override
  String get preferencesNotifyTimeAlarm => '通讯棋即将超时';

  @override
  String get preferencesNotifyBell => 'Lichess 内的铃声通知';

  @override
  String get preferencesNotifyPush => 'Lichess 外的设备通知';

  @override
  String get preferencesNotifyWeb => '浏览器通知';

  @override
  String get preferencesNotifyDevice => '设备通知';

  @override
  String get preferencesBellNotificationSound => '通知铃声';

  @override
  String get preferencesBlindfold => '盲棋';

  @override
  String get preferencesShowClockOnTheLeft => '在移动设备上左侧显示';

  @override
  String get preferencesInlineNotation => '紧凑棋谱';

  @override
  String get preferencesShowMainlineAnalysis => '显示主线分析';

  @override
  String get preferencesShowBestMoveArrows => '显示最佳着法箭头';

  @override
  String get preferencesShowManeuverArrows => '显示战术组合箭头';

  @override
  String get preferencesShowGauge => '显示局面评估';

  @override
  String get preferencesShowMoveAnnotationsOnBoard => '显示着法评注';

  @override
  String get preferencesShowVariationArrows => '显示变着指示';

  @override
  String get preferencesShowLiveGlyphs => '实时引擎评注';

  @override
  String get preferencesShowUndefendedPieces => '显示无保护的棋子';

  @override
  String get preferencesShowPinnedPieces => '显示被牵制的棋子';

  @override
  String get preferencesShowCheckableKing => '显示可将军的王';

  @override
  String get preferencesShowTrappedPieces => '显示被困的棋子';

  @override
  String get preferencesDisclosureMode => '启用变着隐藏';

  @override
  String get preferencesGeneralSettings => '常规';

  @override
  String get preferencesMoveListSettings => '着法列表';

  @override
  String get preferencesBoardSettings => '棋盘';

  @override
  String get preferencesAnalysisSettings => '分析设置';

  @override
  String get preferencesManeuverArrowsHelp => '单个棋子的引擎着法序列';

  @override
  String get preferencesHoverOverSettingLabelsForHelp => '悬停至设置标签以获取帮助';

  @override
  String get preferencesNetwork => '网络';

  @override
  String get preferencesYouAreCurrentlyUsingDirectRouting => '您当前正在使用直接路由。';

  @override
  String get preferencesYouAreCurrentlyUsingCdnRouting => '您当前正在使用内容分发网络 (CDN) 路由。';

  @override
  String get preferencesFrequentDisconnectsAdvice => '如果您频繁断开连接，请尝试更改路由。';

  @override
  String get preferencesUseDirectRouting => '使用直接路由';

  @override
  String get preferencesUseCdnRouting => '使用 CDN 路由';

  @override
  String get puzzlePuzzles => '谜题';

  @override
  String get puzzlePuzzleThemes => '训练主题';

  @override
  String get puzzleRecommended => '我们推荐：';

  @override
  String get puzzlePhases => '对局阶段';

  @override
  String get puzzleMotifs => '战术主题';

  @override
  String get puzzleAdvanced => '高级主题';

  @override
  String get puzzleLengths => '题目长度';

  @override
  String get puzzleMates => '将杀';

  @override
  String get puzzleMateThemes => '将杀主题';

  @override
  String get puzzleGoals => '战略目的';

  @override
  String get puzzleOrigin => '来源';

  @override
  String get puzzleSpecialMoves => '特殊着法';

  @override
  String get puzzleDidYouLikeThisPuzzle => '您喜欢这道谜题吗？';

  @override
  String get puzzleUpVote => '赞';

  @override
  String get puzzleDownVote => '踩';

  @override
  String get puzzleYourPuzzleRatingWillNotChange => '您的谜题等级分不会改变。请注意，谜题并非竞赛。您的等级分有助于根据您当前水平筛选最佳题目。';

  @override
  String get puzzleFindTheBestMoveForWhite => '找出白方的最佳着法';

  @override
  String get puzzleFindTheBestMoveForBlack => '找出黑方的最佳着法';

  @override
  String get puzzleToGetPersonalizedPuzzles => '获取个性化谜题';

  @override
  String puzzlePuzzleId(String param) {
    return '谜题编号：$param';
  }

  @override
  String get puzzlePuzzleOfTheDay => '每日棋谜';

  @override
  String get puzzleDailyPuzzle => '每日棋谜';

  @override
  String get puzzleClickToSolve => '点击解题';

  @override
  String get puzzleGoodMove => '好着';

  @override
  String get puzzleBestMove => '最佳着法！';

  @override
  String get puzzleKeepGoing => '请继续…';

  @override
  String get puzzlePuzzleSuccess => '解题成功！';

  @override
  String get puzzlePuzzleComplete => '解题完成！';

  @override
  String get puzzleByOpenings => '按开局分类';

  @override
  String get puzzlePuzzlesByOpenings => '按开局分类的谜题';

  @override
  String get puzzleOpeningsYouPlayedTheMost => '您在排位对局中最常使用的开局';

  @override
  String get puzzleUseFindInPage => '使用浏览器菜单中的“在页面中查找”功能来定位您喜欢的开局！';

  @override
  String get puzzleUseCtrlF => '使用 Ctrl + F 查找您最爱的开局！';

  @override
  String get puzzleNotTheMove => '不是最佳着法';

  @override
  String get puzzleTrySomethingElse => '试试其他着法';

  @override
  String puzzleRatingX(String param) {
    return '等级分：$param';
  }

  @override
  String get puzzleHidden => '已隐藏';

  @override
  String puzzleFromGameLink(String param) {
    return '来自对局：$param';
  }

  @override
  String get puzzleContinueTraining => '继续训练';

  @override
  String get puzzleDifficultyLevel => '难度级别';

  @override
  String get puzzleNormal => '普通';

  @override
  String get puzzleEasier => '较易';

  @override
  String get puzzleEasiest => '最易';

  @override
  String get puzzleHarder => '较难';

  @override
  String get puzzleHardest => '最难';

  @override
  String get puzzleExample => '示例';

  @override
  String get puzzleAddAnotherTheme => '添加新的主题';

  @override
  String get puzzleNextPuzzle => '下一道谜题';

  @override
  String get puzzleJumpToNextPuzzleImmediately => '解题后立即跳至下一个';

  @override
  String get puzzlePuzzleDashboard => '数据统计';

  @override
  String get puzzleImprovementAreas => '有待提升';

  @override
  String get puzzleStrengths => '强项';

  @override
  String get puzzleHistory => '解题历史';

  @override
  String get puzzleSolved => '已解答';

  @override
  String get puzzleFailed => '失败';

  @override
  String get puzzleStreakDescription => '逐步挑战更难的谜题，构建您的连胜纪录。没有时间限制，请从容思考。一步走错，挑战即告结束！每次挑战，均可跳过一步棋。';

  @override
  String puzzleYourStreakX(String param) {
    return '您的连胜纪录：$param';
  }

  @override
  String get puzzleStreakSkipExplanation => '跳过此步以保持您的连胜！每次挑战只能使用一次。';

  @override
  String get puzzleContinueTheStreak => '继续连胜';

  @override
  String get puzzleNewStreak => '新的连胜';

  @override
  String get puzzleFromMyGames => '来自我的对局';

  @override
  String get puzzleLookupOfPlayer => '查找特定棋手对局中的谜题';

  @override
  String get puzzleSearchPuzzles => '搜索谜题';

  @override
  String get puzzleFromMyGamesNone => '您的对局数据库中暂无谜题，但 Lichess 依然记得您走过的每一着。\n\n多进行快棋和慢棋对局，会增加您的对局被收录为谜题的机会！';

  @override
  String get puzzlePuzzleDashboardDescription => '训练、分析、进步';

  @override
  String puzzlePercentSolved(String param) {
    return '$param 已解决';
  }

  @override
  String get puzzleNoPuzzlesToShow => '暂无数据显示，请先去解决一些谜题吧！';

  @override
  String get puzzleImprovementAreasDescription => '训练这些主题以提升您的棋艺！';

  @override
  String get puzzleStrengthDescription => '您在这些主题中表现最佳';

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 次尝试',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsBelowYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比您的谜题等级分低 $count 分',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsAboveYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比您的谜题等级分高 $count 分',
    );
    return '$_temp0';
  }

  @override
  String puzzlePuzzlesFoundInUserGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $param2 的对局中找到了 $count 道谜题',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 已尝试',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 可重新尝试',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvancedPawn => '高兵';

  @override
  String get puzzleThemeAdvancedPawnDescription => '您的其中一个兵已深入对方阵地，可能威胁升变。';

  @override
  String get puzzleThemeAdvantage => '优势';

  @override
  String get puzzleThemeAdvantageDescription => '抓住机会获得决定性优势（200 厘兵 ≤ 评估 ≤ 600 厘兵）';

  @override
  String get puzzleThemeAnastasiaMate => '阿纳斯塔西娅将杀';

  @override
  String get puzzleThemeAnastasiaMateDescription => '马与车或后配合，将对方的王困在棋盘边线与己方棋子之间。';

  @override
  String get puzzleThemeArabianMate => '阿拉伯将杀';

  @override
  String get puzzleThemeArabianMateDescription => '马与车配合，将对方的王困在棋盘角落。';

  @override
  String get puzzleThemeAttackingF2F7 => '攻击 f2 或 f7 兵';

  @override
  String get puzzleThemeAttackingF2F7Description => '针对 f2 或 f7 兵展开的攻击，例如在“煎肝进攻”开局中。';

  @override
  String get puzzleThemeAttraction => '引入';

  @override
  String get puzzleThemeAttractionDescription => '通过兑子或弃子，引诱或迫使对方棋子走到一个允许后续战术展开的棋格。';

  @override
  String get puzzleThemeBackRankMate => '底线杀王';

  @override
  String get puzzleThemeBackRankMateDescription => '在王被己方棋子困在底线时将其将杀。';

  @override
  String get puzzleThemeBalestraMate => '巴莱斯特拉将杀';

  @override
  String get puzzleThemeBalestraMateDescription => '由象执行将杀，而后负责封锁其余逃逸格。';

  @override
  String get puzzleThemeBlindSwineMate => '盲猪将杀';

  @override
  String get puzzleThemeBlindSwineMateDescription => '两车在 2x2 的区域内配合将杀对方的王。';

  @override
  String get puzzleThemeBishopEndgame => '象残局';

  @override
  String get puzzleThemeBishopEndgameDescription => '只有象和兵的残局。';

  @override
  String get puzzleThemeBodenMate => '博登将杀';

  @override
  String get puzzleThemeBodenMateDescription => '两条交叉斜线上的两个进攻象，在己方棋子阻挡下将杀对方的王。';

  @override
  String get puzzleThemeCastling => '王车易位';

  @override
  String get puzzleThemeCastlingDescription => '将王转移到安全位置，并出动车参与进攻。';

  @override
  String get puzzleThemeCapturingDefender => '消除保护';

  @override
  String get puzzleThemeCapturingDefenderDescription => '消除保护另一个棋子的防御子，使得接下来可以吃掉那个失去保护的棋子。';

  @override
  String get puzzleThemeCollinearMove => '共线移动';

  @override
  String get puzzleThemeCollinearMoveDescription => '两枚对立的棋子彼此面对，其中一枚棋子沿攻击线移动但不吃子。';

  @override
  String get puzzleThemeCornerMate => '角落将杀';

  @override
  String get puzzleThemeCornerMateKnightDeliversDescription => '用车或后把对方的王逼到角落，再用马将其将杀。';

  @override
  String get puzzleThemeCrushing => '压倒性优势';

  @override
  String get puzzleThemeCrushingDescription => '利用对手失误以获得压倒性优势（评估 ≥ 600 厘兵）';

  @override
  String get puzzleThemeDiscoveredCheck => '闪将';

  @override
  String get puzzleThemeDiscoveredCheckDescription => '移动一个棋子，露出隐藏的攻击性子力进行将军，这通常能带来决定性的优势。';

  @override
  String get puzzleThemeDoubleBishopMate => '双象杀王';

  @override
  String get puzzleThemeDoubleBishopMateDescription => '两条相邻斜线上的两个进攻象，在己方棋子阻挡下将杀对方的王。';

  @override
  String get puzzleThemeDovetailMate => '鸽尾杀王';

  @override
  String get puzzleThemeDovetailMateDescription => '后将军紧邻的对方王，而对方王仅有的两个逃跑格被己方棋子阻挡。';

  @override
  String get puzzleThemeEquality => '均势';

  @override
  String get puzzleThemeEqualityDescription => '从劣势局面回到和棋或平衡局面（评估 ≤ 200 厘兵）';

  @override
  String get puzzleThemeKingsideAttack => '王翼进攻';

  @override
  String get puzzleThemeKingsideAttackDescription => '在对手进行短易位后，对其王展开的进攻。';

  @override
  String get puzzleThemeClearance => '腾挪';

  @override
  String get puzzleThemeClearanceDescription => '通常带有先手的着法，为一个后续战术构想腾出棋格、直线或斜线。';

  @override
  String get puzzleThemeDefensiveMove => '防守着法';

  @override
  String get puzzleThemeDefensiveMoveDescription => '为避免失子或失去其他优势所必需的精确着法或着法序列。';

  @override
  String get puzzleThemeDeflection => '引离';

  @override
  String get puzzleThemeDeflectionDescription => '将对方棋子从其承担的某项职责（例如守卫关键格）上引开的着法。有时也称为“过载”。';

  @override
  String get puzzleThemeDiscoveredAttack => '闪击';

  @override
  String get puzzleThemeDiscoveredAttackDescription => '移动一枚棋子（例如马），该棋子之前阻挡了己方远射程棋子（例如车）的攻击线路，从而解除阻挡。';

  @override
  String get puzzleThemeDoubleCheck => '双将';

  @override
  String get puzzleThemeDoubleCheckDescription => '由于闪击导致移动的棋子和露出的棋子同时攻击对方的王，从而形成用两个棋子同时将军的局面。';

  @override
  String get puzzleThemeEndgame => '残局';

  @override
  String get puzzleThemeEndgameDescription => '对局最后阶段的战术。';

  @override
  String get puzzleThemeEnPassant => '吃过路兵';

  @override
  String get puzzleThemeEnPassantAdjacentCaptureDescription => '一种涉及吃过路兵规则的战术，即当对方兵以初始两步着法移动到己方兵旁边时，己方兵可以将其吃掉。';

  @override
  String get puzzleThemeEpauletteMate => '肩章将杀';

  @override
  String get puzzleThemeEpauletteMateDescription => '被将杀的王有两个相邻的逃逸格，但均被其他棋子占据。';

  @override
  String get puzzleThemeExposedKing => '暴露的王';

  @override
  String get puzzleThemeExposedKingDescription => '针对周围防御子稀少的王的战术，通常会导致将杀。';

  @override
  String get puzzleThemeFork => '捉双';

  @override
  String get puzzleThemeForkOpposingPiecesDescription => '一步同时攻击两个或多个对方棋子的着法。';

  @override
  String get puzzleThemeHangingPiece => '悬子';

  @override
  String get puzzleThemeHangingPieceDescription => '针对对方未被保护或保护不足、可以免费吃掉的棋子的战术。';

  @override
  String get puzzleThemeHookMate => '钩形将杀';

  @override
  String get puzzleThemeHookMateOpposingPawnDescription => '使用车、马和兵进行将杀，其中对方兵阻挡了其王的逃逸。';

  @override
  String get puzzleThemeInterference => '拦截';

  @override
  String get puzzleThemeInterferenceDescription => '将己方棋子走到对方两个棋子之间，使得其中一个或两个对方棋子失去保护，例如将一个马走到被保护的两个车之间的格子上。';

  @override
  String get puzzleThemeIntermezzo => '过渡着';

  @override
  String get puzzleThemeIntermezzoDescription => '不走出预期的着法，而是先插入一步构成直接威胁的着法，迫使对方必须应对。也称为“中间着”或“过渡着”。';

  @override
  String get puzzleThemeKillBoxMate => '杀箱将杀';

  @override
  String get puzzleThemeKillBoxMateDescription => '车紧邻对方王，并得到后的支持，后也同时封锁了王的逃逸格。车和后将对方王困在一个 3x3 的“杀王箱”中。';

  @override
  String get puzzleThemePillsburysMate => '皮尔斯伯里将杀';

  @override
  String get puzzleThemePillsburyMateRookAndBishopDescription => '车执行将杀，同时象协助限制王移动。';

  @override
  String get puzzleThemeMorphysMate => '摩菲将杀';

  @override
  String get puzzleThemeMorphyMateBishopAndRookDescription => '象执行将杀，同时车协助限制王移动。';

  @override
  String get puzzleThemeSwallowstailMate => '燕尾杀王';

  @override
  String get puzzleThemeSwallowstailMateDescription => '一种呈 V 字形、视觉上形似燕尾的将杀模式。';

  @override
  String get puzzleThemeTriangleMate => '三角将杀';

  @override
  String get puzzleThemeTriangleMateDescription => '后和车距离对方王一格，且位于同一横线或直线，中间相隔一格，形成一个三角形。';

  @override
  String get puzzleThemeVukovicMate => '瓦科维奇将杀';

  @override
  String get puzzleThemeVukovicMateDescription => '车和马配合将杀对方的王。车在第三个棋子的支持下执行将杀，而马则用于封锁对方王的逃逸格。';

  @override
  String get puzzleThemeKnightEndgame => '马残局';

  @override
  String get puzzleThemeKnightEndgameDescription => '只有马和兵的残局。';

  @override
  String get puzzleThemeLong => '长谜题';

  @override
  String get puzzleThemeLongDescription => '需要三步棋取胜。';

  @override
  String get puzzleThemeMaster => '大师对局';

  @override
  String get puzzleThemeMasterDescription => '来自有头衔棋手对局的谜题。';

  @override
  String get puzzleThemeMasterVsMaster => '大师对战大师';

  @override
  String get puzzleThemeMasterVsMasterDescription => '来自两位有头衔棋手之间对局的谜题。';

  @override
  String get puzzleThemeMate => '将杀';

  @override
  String get puzzleThemeMateDescription => '漂亮地赢得对局。';

  @override
  String get puzzleThemeMateIn1 => '一步杀';

  @override
  String get puzzleThemeMateIn1Description => '一步之内将杀。';

  @override
  String get puzzleThemeMateIn2 => '两步杀';

  @override
  String get puzzleThemeMateIn2Description => '两步之内将杀。';

  @override
  String get puzzleThemeMateIn3 => '三步杀';

  @override
  String get puzzleThemeMateIn3Description => '三步之内将杀。';

  @override
  String get puzzleThemeMateIn4 => '四步杀';

  @override
  String get puzzleThemeMateIn4Description => '四步之内将杀。';

  @override
  String get puzzleThemeMateIn5 => '五步或更多步杀';

  @override
  String get puzzleThemeMateIn5Description => '找出较长的将杀序列。';

  @override
  String get puzzleThemeMiddlegame => '中局';

  @override
  String get puzzleThemeMiddlegameDescription => '对局第二阶段的战术。';

  @override
  String get puzzleThemeOneMove => '一步棋谜题';

  @override
  String get puzzleThemeOneMoveDescription => '仅包含一步棋的谜题。';

  @override
  String get puzzleThemeOpening => '开局';

  @override
  String get puzzleThemeOpeningDescription => '对局第一阶段的战术。';

  @override
  String get puzzleThemeOperaMate => '歌剧将杀';

  @override
  String get puzzleThemeOperaMateDescription => '用车将军，并用象来保护车。';

  @override
  String get puzzleThemePawnEndgame => '兵残局';

  @override
  String get puzzleThemePawnEndgameDescription => '只有兵的残局。';

  @override
  String get puzzleThemePin => '牵制';

  @override
  String get puzzleThemePinDescription => '涉及牵制的战术，即一个棋子若移动，会暴露对其后方更高价值棋子的攻击。';

  @override
  String get puzzleThemePromotion => '升变';

  @override
  String get puzzleThemePromotePawnToQueenRookOrMinor => '兵升变或威胁升变是战术的关键。';

  @override
  String get puzzleThemeQueenEndgame => '后残局';

  @override
  String get puzzleThemeQueenEndgameDescription => '只有后和兵的残局。';

  @override
  String get puzzleThemeQueenRookEndgame => '后车残局';

  @override
  String get puzzleThemeQueenRookEndgameDescription => '只有后、车与兵的残局。';

  @override
  String get puzzleThemeQueensideAttack => '后翼进攻';

  @override
  String get puzzleThemeQueensideAttackDescription => '在对手进行长易位后，对其王展开的进攻。';

  @override
  String get puzzleThemeQuietMove => '静着';

  @override
  String get puzzleThemeQuietMoveDescription => '一步棋既不将军也不吃子，也不构成直接的吃子威胁，但它为后续着法中更隐蔽且无法避免的威胁做好了准备。';

  @override
  String get puzzleThemeRookEndgame => '车残局';

  @override
  String get puzzleThemeRookEndgameDescription => '只有车和兵的残局。';

  @override
  String get puzzleThemeSacrifice => '弃子';

  @override
  String get puzzleThemeSacrificeDescription => '涉及短期内舍弃子力，以在强制性的着法序列后重新获得优势的战术。';

  @override
  String get puzzleThemeShort => '短谜题';

  @override
  String get puzzleThemeShortDescription => '需要两步棋取胜。';

  @override
  String get puzzleThemeSkewer => '串击';

  @override
  String get puzzleThemeSkewerDescription => '高价值棋子受到攻击，当其移开后，暴露出其后方一个价值较低的棋子可以被吃掉或攻击，这是牵制的反向操作。';

  @override
  String get puzzleThemeSmotheredMate => '闷杀';

  @override
  String get puzzleThemeSmotheredMateDescription => '由马执行的将杀，被将杀的王因被己方棋子完全包围（或“困住”）而无法移动。';

  @override
  String get puzzleThemeSuperGM => '超级大师对局';

  @override
  String get puzzleThemeSuperGMDescription => '来自世界顶尖棋手对局的谜题。';

  @override
  String get puzzleThemeTrappedPiece => '受困子力';

  @override
  String get puzzleThemeTrappedPieceDescription => '一枚棋子因其可走法有限而无法逃脱被吃。';

  @override
  String get puzzleThemeUnderPromotion => '低升变';

  @override
  String get puzzleThemeUnderPromotionDescription => '升变为马、象或车。';

  @override
  String get puzzleThemeVeryLong => '超长谜题';

  @override
  String get puzzleThemeVeryLongDescription => '需要四步或更多步棋取胜。';

  @override
  String get puzzleThemeXRayAttack => '透视攻击';

  @override
  String get puzzleThemeXRayAttackDescription => '一枚棋子透过对方棋子攻击或保护一个棋格。';

  @override
  String get puzzleThemeZugzwang => '楚茨文格';

  @override
  String get puzzleThemeZugzwangDescription => '对手可走的着法受到限制，并且所有着法都会恶化其局面。';

  @override
  String get puzzleThemeMix => '健康搭配';

  @override
  String get puzzleThemeMixDescription => '每个主题中选取一些。你不知道会出现什么，因此得时刻打起精神！ 就像在真实对局中一样。';

  @override
  String get puzzleThemePlayerGames => '棋手对局';

  @override
  String get puzzleThemePlayerGamesDescription => '查找由您的对局或其他棋手对局生成的谜题。';

  @override
  String puzzleThemePuzzleDownloadInformation(String param) {
    return '这些谜题都是公开的，可以在 $param 下载。';
  }

  @override
  String get recapAwaitQuestion => '今年您都下了哪些棋？';

  @override
  String recapRecapReady(String param) {
    return '您的 $param 年度回顾已就绪！';
  }

  @override
  String get searchSearch => '搜索';

  @override
  String get searchSortBy => '排序方式';

  @override
  String get settingsSettings => '设置';

  @override
  String get settingsCloseAccount => '关闭账户';

  @override
  String get settingsManagedAccountCannotBeClosed => '您的账户已被托管，无法被关闭。';

  @override
  String get settingsCantOpenSimilarAccount => '此用户名将不可再次用于注册。';

  @override
  String get settingsCancelKeepAccount => '取消并保留我的账户';

  @override
  String get settingsCloseAccountAreYouSure => '您确定要关闭此账户吗？';

  @override
  String get settingsThisAccountIsClosed => '此账户已被关闭。';

  @override
  String get settingsWereSorryToSeeYouGo => '我们很遗憾看到您的离开。';

  @override
  String get settingsCloseAccountForeverLabel => '永久关闭：使其无法重新打开';

  @override
  String get settingsCloseAccountForeverWarning => '防止以后重新打开账户。如果勾选此框，即使是管理员也无法应您的要求重新打开您的账户！';

  @override
  String get settingsDeleteYourAccount => '删除您的账户';

  @override
  String get settingsDeleteAccountWarning => '一旦您删除账户，它将从 Lichess 中移除，且我们的管理员将无法为您恢复。';

  @override
  String settingsWouldYouLikeToXInstead(String param) {
    return '您是否想改为$param？';
  }

  @override
  String get settingsCloseYourAccount => '关闭您的账户';

  @override
  String get settingsDeleteAccountConfirmText => '我了解已删除的账户无法恢复';

  @override
  String get challengeAFriend => '双人对弈';

  @override
  String get playAgainstComputer => '人机对弈';

  @override
  String get gameMode => '对局模式';

  @override
  String get createLobbyGame => '创建对局';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => '请分享此链接以邀请好友对弈：';

  @override
  String get gameOver => '对局结束';

  @override
  String get waitingForOpponent => '正在等待对手';

  @override
  String get orLetYourOpponentScanQrCode => '或让对方扫描此二维码';

  @override
  String get reusableChallengeUrl => '可重复使用的挑战链接';

  @override
  String get permanentLinkForAnyoneToChallengeYou => '任何人都可以通过该永久链接，按当前设置向您发起挑战。';

  @override
  String get waiting => '等待中';

  @override
  String get yourTurn => '轮到您走棋';

  @override
  String aiNameLevelAiLevel(String param1, String param2) {
    return '$param1 级别 $param2';
  }

  @override
  String get level => '级别';

  @override
  String get strength => '强度';

  @override
  String get toggleTheChat => '聊天开关';

  @override
  String get chat => '聊天';

  @override
  String get resign => '认输';

  @override
  String get checkmate => '将杀';

  @override
  String get stalemate => '逼和';

  @override
  String get white => '白方';

  @override
  String get black => '黑方';

  @override
  String get asWhite => '执白';

  @override
  String get asBlack => '执黑';

  @override
  String get randomColor => '随机';

  @override
  String get createAGame => '创建对局';

  @override
  String get createTheGame => '创建对局';

  @override
  String get whiteIsVictorious => '白方胜局';

  @override
  String get blackIsVictorious => '黑方胜局';

  @override
  String get youPlayTheWhitePieces => '您执白棋';

  @override
  String get youPlayTheBlackPieces => '您执黑棋';

  @override
  String get itsYourTurn => '该您走棋了！';

  @override
  String get cheatDetected => '检测到作弊';

  @override
  String get kingInTheCenter => '王占中央';

  @override
  String get threeChecks => '三次将军';

  @override
  String get raceFinished => '竞王结束';

  @override
  String get variantEnding => '变体终局';

  @override
  String get newOpponent => '新对手';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => '您的对手想与您重赛';

  @override
  String get joinTheGame => '加入对局';

  @override
  String get whitePlays => '白方走棋';

  @override
  String get blackPlays => '黑方走棋';

  @override
  String get opponentLeftChoices => '您的对手可能已离开对局。您可以宣布胜利、和棋或继续等待。';

  @override
  String get forceResignation => '宣布胜利';

  @override
  String get forceDraw => '宣布和棋';

  @override
  String get talkInChat => '聊天时请注意文明用语！';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => '首个访问此链接的人将与您对弈。';

  @override
  String get whiteResigned => '白方认输';

  @override
  String get blackResigned => '黑方认输';

  @override
  String get whiteLeftTheGame => '白方离开对局';

  @override
  String get blackLeftTheGame => '黑方离开对局';

  @override
  String get whiteDidntMove => '白方未走棋';

  @override
  String get blackDidntMove => '黑方未走棋';

  @override
  String get whiteAborted => '白方终止对局';

  @override
  String get blackAborted => '黑方终止对局';

  @override
  String get requestAComputerAnalysis => '请求电脑分析';

  @override
  String get computerAnalysis => '电脑分析';

  @override
  String get computerAnalysisAvailable => '电脑分析可用';

  @override
  String get computerAnalysisDisabled => '电脑分析已禁用';

  @override
  String get analysis => '分析面板';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get usingServerAnalysis => '正在使用服务器分析';

  @override
  String get loadingEngine => '正在加载引擎...';

  @override
  String get calculatingMoves => '正在计算着法...';

  @override
  String get engineFailed => '加载引擎时出错';

  @override
  String get cloudAnalysis => '云分析';

  @override
  String get goDeeper => '深度分析';

  @override
  String get showThreat => '显示威胁';

  @override
  String get inLocalBrowser => '本地分析';

  @override
  String get toggleLocalEvaluation => '切换到本地分析';

  @override
  String get promoteVariation => '提升变着';

  @override
  String get makeMainLine => '设为主线';

  @override
  String get deleteFromHere => '从此处开始删除';

  @override
  String get collapseVariations => '折叠变着';

  @override
  String get expandVariations => '展开变着';

  @override
  String get forceVariation => '强制作为变着';

  @override
  String get copyVariationPgn => '复制变着 PGN';

  @override
  String get copyMainLinePgn => '复制主线 PGN';

  @override
  String get move => '着法';

  @override
  String get variantLoss => '变体负局';

  @override
  String get variantWin => '变体胜局';

  @override
  String get insufficientMaterial => '子力不足';

  @override
  String get pawnMove => '走兵';

  @override
  String get capture => '吃子';

  @override
  String get close => '关闭';

  @override
  String get winning => '胜势';

  @override
  String get losing => '败势';

  @override
  String get drawn => '均势';

  @override
  String get unknown => '未知';

  @override
  String get database => '数据库';

  @override
  String get whiteDrawBlack => '白胜 / 和棋 / 黑胜';

  @override
  String averageRatingX(String param) {
    return '平均等级分：$param';
  }

  @override
  String minRatingX(String param) {
    return '$param 的最低等级分';
  }

  @override
  String maxRatingX(String param) {
    return '$param 的最高等级分';
  }

  @override
  String get recentGames => '最近对局';

  @override
  String get topGames => '名局';

  @override
  String masterDbExplanation(String param1, String param2, String param3) {
    return '$param2-$param3 年国际棋联等级分 $param1 以上棋手的棋谱';
  }

  @override
  String get dtzWithRounding => '基于 DTZ50\'\' 的舍入值，计算至下次吃子、走兵或将杀前的半回合数';

  @override
  String get noGameFound => '未找到对局';

  @override
  String get maxDepthReached => '已达最大深度！';

  @override
  String get maybeIncludeMoreGamesFromThePreferencesMenu => '请尝试在选项里包含更多对局';

  @override
  String get openings => '开局';

  @override
  String get openingExplorer => '开局探索器';

  @override
  String get openingEndgameExplorer => '开局/残局探索器';

  @override
  String xOpeningExplorer(String param) {
    return '$param 开局探索器';
  }

  @override
  String get playFirstOpeningEndgameExplorerMove => '走开局/残局探索器的推荐首着';

  @override
  String get winPreventedBy50MoveRule => '因 50 步规则而阻止的胜局';

  @override
  String get lossSavedBy50MoveRule => '因 50 步规则而避免的负局';

  @override
  String get winOr50MovesByPriorMistake => '因先前失误导致的胜局或 50 步规则和棋';

  @override
  String get lossOr50MovesByPriorMistake => '因先前失误导致的负局或 50 步规则和棋';

  @override
  String get unknownDueToRounding => '仅在自上次吃子或走兵以来遵循了推荐的残局库着法时，才能保证胜负结果，因为 Syzygy 残局库中的 DTZ 值可能存在舍入。';

  @override
  String get allSet => '好了！';

  @override
  String get importPgn => '导入 PGN';

  @override
  String get delete => '删除';

  @override
  String get deleteThisImportedGame => '删除此导入的对局？';

  @override
  String get replayMode => '回放模式';

  @override
  String get realtimeReplay => '实时';

  @override
  String get byCPL => '按厘兵损失';

  @override
  String get enable => '启用';

  @override
  String get bestMoveArrow => '最佳着法指示';

  @override
  String get showVariationArrows => '显示变着指示';

  @override
  String get visualMotifs => '可视化模式';

  @override
  String get undefendedPieces => '无保护的棋子';

  @override
  String get pinnedPieces => '被牵制的棋子';

  @override
  String get checkableKing => '可将军的王';

  @override
  String get multipleLines => '多线分析';

  @override
  String get multipleLinesDescription => '设置棋盘上评估线路的数量并移动箭头';

  @override
  String get searchTime => '搜索时间';

  @override
  String get searchTimeDescription => '设置评估新局面的时间';

  @override
  String get threads => '线程数';

  @override
  String get threadsDescription => '请将该值设置为低于 CPU 线程数，勾选标记处为安全选择';

  @override
  String get threadsDescriptionMobile => '更多线程将消耗更多电量以提升分析能力';

  @override
  String get cpus => 'CPU';

  @override
  String get memory => '内存';

  @override
  String get memoryDescription => '较高的数值可能提升性能';

  @override
  String get infiniteAnalysis => '无限分析';

  @override
  String get removesTheDepthLimit => '移除深度限制（暂时增加电脑能耗）';

  @override
  String get blunder => '败着';

  @override
  String get mistake => '错着';

  @override
  String get inaccuracy => '失准';

  @override
  String get moveTimes => '走棋用时';

  @override
  String get flipBoard => '翻转棋盘';

  @override
  String get toggleLocalEngine => '切换本地引擎';

  @override
  String get engineSettings => '引擎设置';

  @override
  String get engine => '引擎';

  @override
  String get enginesFromStrongestToWeakest => '引擎从强到弱';

  @override
  String get illegalPosition => '非法局面';

  @override
  String get threefoldRepetition => '三次重复局面';

  @override
  String get claimADraw => '宣布和棋';

  @override
  String get drawClaimed => '平局声明';

  @override
  String get offerDraw => '提出和棋';

  @override
  String get draw => '平局';

  @override
  String get drawByMutualAgreement => '双方同意和棋';

  @override
  String get fiftyMovesWithoutProgress => '五十步规则';

  @override
  String get currentGames => '正在对局';

  @override
  String joinedX(String param) {
    return '于 $param 加入';
  }

  @override
  String get viewInFullSize => '查看完整尺寸';

  @override
  String get logOut => '登出';

  @override
  String get signIn => '登录';

  @override
  String get rememberMe => '保持登录状态';

  @override
  String get youNeedAnAccountToDoThat => '请登录以完成该操作';

  @override
  String get signUp => '注册';

  @override
  String get computersAreNotAllowedToPlay => '禁止使用电脑或借助电脑程序进行对弈。对弈时，请勿使用国际象棋引擎、对局数据库或向其他棋手寻求协助。另外，强烈建议您不要创建备用账户，滥用账户行为将导致账户被封禁。';

  @override
  String get games => '对局';

  @override
  String get forum => '论坛';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 在话题 $param2 中发表回复';
  }

  @override
  String get latestForumPosts => '最新论坛帖子';

  @override
  String get players => '棋手';

  @override
  String get friends => '好友';

  @override
  String get otherPlayers => '其他棋手';

  @override
  String get discussions => '对话';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get minutesPerSide => '各方限时（分钟）';

  @override
  String get variant => '变体';

  @override
  String get variants => '变体';

  @override
  String get variantsDescription => '更多玩法';

  @override
  String get timeControl => '时间限制';

  @override
  String get realTime => '实时对局';

  @override
  String get correspondence => '通讯棋';

  @override
  String get daysPerTurn => '每步允许天数';

  @override
  String get oneDay => '1 天';

  @override
  String get time => '时间';

  @override
  String get rating => '等级分';

  @override
  String get ratingStats => '等级分统计';

  @override
  String get username => '用户名';

  @override
  String get usernameOrEmail => '用户名/邮箱';

  @override
  String get changeUsername => '更改用户名';

  @override
  String get changeUsernameNotSame => '只能更改字母大小写。例如，将“johndoe”改为“JohnDoe”。';

  @override
  String get changeUsernameDescription => '更改用户名。注意只能更改一次，且只能更改用户名字母的大小写。';

  @override
  String get signupUsernameHint => '请务必选择一个和谐的用户名，用户名设置后无法更改，并且不合规的用户名会导致账户被封禁！';

  @override
  String get signupEmailPromise => '我们只会向您发送与您账户相关的邮件，绝不会将您的邮箱共享给第三方。';

  @override
  String get password => '密码';

  @override
  String get showPassword => '显示密码';

  @override
  String get changePassword => '更改密码';

  @override
  String get changeEmail => '更改邮箱';

  @override
  String get email => '邮箱';

  @override
  String get passwordReset => '密码重置';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get error_weakPassword => '此密码极为常见，且极易被猜到。';

  @override
  String get error_namePassword => '请不要使用您的用户名作为密码。';

  @override
  String get blankedPassword => '您在另一个网站上使用了相同的密码，而该网站已遭泄露。为确保您 Lichess 账户的安全，我们需要您设置一个新密码。感谢您的理解。';

  @override
  String get youAreLeavingLichess => '您正在离开 Lichess';

  @override
  String get neverTypeYourPassword => '切勿在其他网站上输入您的 Lichess 密码！';

  @override
  String proceedToX(String param) {
    return '继续前往 $param';
  }

  @override
  String get passwordSuggestion => '切勿使用他人提供的密码，以防账户被盗。';

  @override
  String get emailSuggestion => '切勿使用他人提供的邮箱地址，以防账户被盗。';

  @override
  String get emailConfirmHelp => '邮箱验证帮助';

  @override
  String get emailConfirmNotReceived => '注册后未收到确认邮件？';

  @override
  String get whatSignupUsername => '您注册时使用的用户名是什么？';

  @override
  String usernameNotFound(String param) {
    return '我们未能找到名为 $param 的用户。';
  }

  @override
  String get usernameCanBeUsedForNewAccount => '您可以使用此用户名创建一个新账户';

  @override
  String emailSent(String param) {
    return '我们已向 $param 发送了一封邮件。';
  }

  @override
  String get emailCanTakeSomeTime => '邮件可能需要一些时间才能送达。';

  @override
  String get refreshInboxAfterFiveMinutes => '请等待 5 分钟并刷新您的收件箱。';

  @override
  String get checkSpamOrJunkFolder => '如果您没有收到确认邮件，请检查您的垃圾邮件文件夹。请务必将来自 lichess.org 的邮件标记为安全且“非垃圾邮件”，以便您能及时收到重要通知。';

  @override
  String sendEmailForAccountVerification(String param) {
    return '若您无法找到确认邮件，那么请发送邮件至 $param，我们将协助您完成账户确认。';
  }

  @override
  String accountConfirmed(String param) {
    return '用户 $param 已成功确认。';
  }

  @override
  String accountCanLogin(String param) {
    return '您现在可以立即以 $param 的身份登录。';
  }

  @override
  String get accountConfirmationEmailNotNeeded => '您不需要确认邮件。';

  @override
  String accountClosed(String param) {
    return '账户 $param 已被关闭。';
  }

  @override
  String accountRegisteredWithoutEmail(String param) {
    return '账户 $param 在注册时未提供邮箱。';
  }

  @override
  String get rank => '排名';

  @override
  String rankX(String param) {
    return '排名：$param';
  }

  @override
  String get gamesPlayed => '已进行对局数';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get whiteRanOutOfTime => '白方超时';

  @override
  String get blackRanOutOfTime => '黑方超时';

  @override
  String get drawOfferSent => '和棋请求已发送';

  @override
  String get drawOfferAccepted => '对方同意和棋';

  @override
  String get whiteOffersDraw => '白方提出和棋';

  @override
  String get blackOffersDraw => '黑方提出和棋';

  @override
  String get whiteDeclinesDraw => '白方拒绝和棋';

  @override
  String get blackDeclinesDraw => '黑方拒绝和棋';

  @override
  String get yourOpponentOffersADraw => '对方请求和棋';

  @override
  String get accept => '接受';

  @override
  String get decline => '拒绝';

  @override
  String get playingRightNow => '正在对局';

  @override
  String get eventInProgress => '正在进行';

  @override
  String get finished => '已结束';

  @override
  String get abortGame => '终止对局';

  @override
  String get gameAborted => '对局已终止';

  @override
  String get standard => '标准棋';

  @override
  String get customPosition => '自定义局面';

  @override
  String get unlimited => '无限制';

  @override
  String get unlimitedDescription => '请随意安排时间';

  @override
  String get mode => '模式';

  @override
  String get casual => '休闲';

  @override
  String get rated => '排位';

  @override
  String get casualTournament => '休闲';

  @override
  String get ratedTournament => '排位';

  @override
  String get thisGameIsRated => '本局为排位对局';

  @override
  String get rematch => '重赛';

  @override
  String get rematchOfferSent => '重赛请求已发送';

  @override
  String get rematchOfferAccepted => '重赛请求被接受';

  @override
  String get rematchOfferCanceled => '重赛请求已取消';

  @override
  String get rematchOfferDeclined => '重赛请求被拒绝';

  @override
  String get cancelRematchOffer => '取消重赛请求';

  @override
  String get viewRematch => '观看重赛';

  @override
  String get confirmMove => '确认走棋';

  @override
  String get play => '对弈';

  @override
  String get inbox => '收件箱';

  @override
  String get chatRoom => '聊天室';

  @override
  String get loginToChat => '登录以使用聊天';

  @override
  String get youHaveBeenTimedOut => '您已被暂时禁言。';

  @override
  String get spectatorRoom => '观众室';

  @override
  String get composeMessage => '消息';

  @override
  String get subject => '主题';

  @override
  String get send => '发送';

  @override
  String get incrementInSeconds => '每步加时（秒）';

  @override
  String get freeOnlineChess => '免费在线国际象棋';

  @override
  String get exportGames => '导出对局';

  @override
  String get ratingFilter => '等级分筛选';

  @override
  String get thisAccountViolatedTos => '该账户违反了 Lichess 服务条款';

  @override
  String get openingExplorerAndTablebase => '开局探索器和残局数据库';

  @override
  String get takeback => '悔棋';

  @override
  String get proposeATakeback => '请求悔棋';

  @override
  String get whiteProposesTakeback => '白方请求悔棋';

  @override
  String get blackProposesTakeback => '黑方请求悔棋';

  @override
  String get takebackPropositionSent => '悔棋请求已发送';

  @override
  String get whiteDeclinesTakeback => '白方拒绝悔棋';

  @override
  String get blackDeclinesTakeback => '黑方拒绝悔棋';

  @override
  String get whiteAcceptsTakeback => '白方接受悔棋';

  @override
  String get blackAcceptsTakeback => '黑方接受悔棋';

  @override
  String get whiteCancelsTakeback => '白方取消悔棋';

  @override
  String get blackCancelsTakeback => '黑方取消悔棋';

  @override
  String get yourOpponentProposesATakeback => '对方请求悔棋';

  @override
  String get bookmarkThisGame => '收藏此对局';

  @override
  String get tournament => '锦标赛';

  @override
  String get tournaments => '锦标赛';

  @override
  String get tournamentPoints => '锦标赛得分';

  @override
  String get viewTournament => '观看锦标赛';

  @override
  String get backToTournament => '返回锦标赛';

  @override
  String get noDrawBeforeSwissLimit => '在瑞士制锦标赛中，对局未满 30 步不能提和。';

  @override
  String get thematic => '主题';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return '您的 $param 等级分为暂定状态';
  }

  @override
  String get cannotFilterByUnstableRating => '由于您的等级分尚不稳定，暂时无法按等级分进行筛选。\n进行排位对局将提高稳定性。';

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return '您的 $param1 等级分 ($param2) 过高';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return '您本周最高 $param1 等级分 ($param2) 过高';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return '您的 $param1 等级分 ($param2) 过低';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '$param2 等级分不低于 $param1';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '上周的 $param2 等级分不超过 $param1';
  }

  @override
  String mustBeInTeam(String param) {
    return '必须在团队 $param 中';
  }

  @override
  String youAreNotInTeam(String param) {
    return '您不在团队 $param 中';
  }

  @override
  String get backToGame => '返回对局';

  @override
  String get siteDescription => '免费在线国际象棋平台。在简洁的界面中对弈。免注册，无广告，无插件。与电脑、好友或随机对手对弈吧。';

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 加入了团队 $param2';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 创建了团队 $param2';
  }

  @override
  String get startedStreaming => '开始直播';

  @override
  String xStartedStreaming(String param) {
    return '$param 开始直播';
  }

  @override
  String get averageElo => '平均等级分';

  @override
  String get location => '所在地';

  @override
  String get filterGames => '筛选对局';

  @override
  String get reset => '重置';

  @override
  String get apply => '应用';

  @override
  String get save => '保存';

  @override
  String get leaderboard => '排行榜';

  @override
  String get positionAsImage => '将局面导出为图像';

  @override
  String get gameAsGIF => '保存对局为 GIF';

  @override
  String get playerNames => '棋手名称';

  @override
  String get moveAnnotations => '着法评注';

  @override
  String get pasteTheFenStringHere => '在此处粘贴 FEN 文本';

  @override
  String get pasteThePgnStringHere => '在此处粘贴 PGN 文本';

  @override
  String get orUploadPgnFile => '或者上传 PGN 文件';

  @override
  String get selectImage => '选择图像';

  @override
  String get continueFromHere => '从此处继续';

  @override
  String get toStudy => '研习';

  @override
  String get importGame => '导入对局';

  @override
  String get importGameExplanation => '粘贴对局 PGN 以获得可浏览的主线复盘、电脑分析、对局聊天和可公开分享的链接。';

  @override
  String get importGameDataPrivacyWarning => '此 PGN 可被公开访问。要私密导入对局，请使用研习功能。';

  @override
  String get thisIsAChessCaptcha => '这是一个国际象棋验证码。';

  @override
  String get clickOnTheBoardToMakeYourMove => '点击棋盘走棋，以证明您是人类。';

  @override
  String get captcha_fail => '请完成国际象棋验证码。';

  @override
  String get notACheckmate => '并非将杀';

  @override
  String get whiteCheckmatesInOneMove => '白方一步将杀';

  @override
  String get blackCheckmatesInOneMove => '黑方一步将杀';

  @override
  String get retry => '重试';

  @override
  String get reconnecting => '重新连接中';

  @override
  String get noNetwork => '离线';

  @override
  String friendsOnlineAndPlaying(String param1, String param2) {
    return '在线好友：$param1\n在弈好友：$param2';
  }

  @override
  String get favoriteOpponents => '最常对阵的棋手';

  @override
  String get follow => '关注';

  @override
  String get following => '已关注';

  @override
  String get unfollow => '取消关注';

  @override
  String followX(String param) {
    return '关注 $param';
  }

  @override
  String unfollowX(String param) {
    return '取消关注 $param';
  }

  @override
  String get block => '屏蔽';

  @override
  String get blocked => '已屏蔽';

  @override
  String get unblock => '取消屏蔽';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1 开始关注 $param2';
  }

  @override
  String get less => '收起';

  @override
  String get more => '更多';

  @override
  String get memberSince => '加入日期';

  @override
  String lastSeenActive(String param) {
    return '最近登录 $param';
  }

  @override
  String get player => '棋手';

  @override
  String get list => '列表';

  @override
  String get graph => '图表';

  @override
  String get required => '必填项目';

  @override
  String get openTournaments => '公开锦标赛';

  @override
  String get duration => '时长';

  @override
  String get winner => '获胜者';

  @override
  String get standings => '排名';

  @override
  String get createANewTournament => '创建新锦标赛';

  @override
  String get tournamentCalendar => '锦标赛日程表';

  @override
  String get conditionOfEntry => '参赛条件：';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get safeTournamentName => '锦标赛名称应无任何争议。';

  @override
  String get inappropriateNameWarning => '任何具有争议性的名称将可能导致您的账号被封禁。';

  @override
  String get emptyTournamentName => '若留空，系统将会随机选取著名大师的姓名作为锦标赛名称。';

  @override
  String get makePrivateTournament => '将锦标赛设为私有，并使用密码限制访问权限';

  @override
  String get join => '参与';

  @override
  String get withdraw => '退出';

  @override
  String get points => '分数';

  @override
  String get wins => '胜局';

  @override
  String get losses => '负局';

  @override
  String get startingIn => '即将开始';

  @override
  String standByX(String param) {
    return '请稍候，$param 正在配对棋手，做好准备！';
  }

  @override
  String get pause => '暂停';

  @override
  String get resume => '继续';

  @override
  String get stop => '停止';

  @override
  String get youArePlaying => '正在对局中！';

  @override
  String get winRate => '胜率';

  @override
  String get performance => '表现分';

  @override
  String get tournamentComplete => '锦标赛结束';

  @override
  String get movesPlayed => '已走棋步数';

  @override
  String get whiteWins => '白方胜率';

  @override
  String get blackWins => '黑方胜率';

  @override
  String get drawRate => '和局率';

  @override
  String get draws => '和局';

  @override
  String get averageOpponent => '对手平均等级分';

  @override
  String get boardEditor => '棋盘编辑器';

  @override
  String get setTheBoard => '设置棋盘';

  @override
  String get popularOpenings => '常见开局';

  @override
  String get endgamePositions => '残局局面';

  @override
  String chess960StartPosition(String param) {
    return 'Chess960 起始局面：$param';
  }

  @override
  String get randomChess960Position => '随机 Chess960 局面';

  @override
  String get startPosition => '起始局面';

  @override
  String get clearBoard => '清空棋盘';

  @override
  String get loadPosition => '载入局面';

  @override
  String get isPrivate => '私密';

  @override
  String reportXToModerators(String param) {
    return '举报 $param';
  }

  @override
  String profileCompletion(String param) {
    return '资料完成度：$param';
  }

  @override
  String xRating(String param) {
    return '$param 等级分';
  }

  @override
  String get ifNoneLeaveEmpty => '如果没有，请留空';

  @override
  String get profile => '个人资料';

  @override
  String get editProfile => '编辑资料';

  @override
  String get realName => '真实姓名';

  @override
  String get setFlair => '设置您的徽章';

  @override
  String get flair => '徽章';

  @override
  String get youCanHideFlair => '网站有一个设置可以隐藏所有用户的徽章。';

  @override
  String get biography => '个人简介';

  @override
  String get countryRegion => '国家或地区';

  @override
  String get thankYou => '致谢！';

  @override
  String get socialMediaLinks => '社交媒体链接';

  @override
  String get oneUrlPerLine => '每行一个链接。';

  @override
  String get inlineNotation => '紧凑棋谱';

  @override
  String get makeAStudy => '如果要保管和分享，请考虑创建一个研习。';

  @override
  String get clearLocalData => '清除本地数据';

  @override
  String get previouslyOnLichessTV => 'Lichess TV 近期对局';

  @override
  String get onlinePlayers => '在线棋手';

  @override
  String get activePlayers => '活跃棋手';

  @override
  String get bewareTheGameIsRatedButHasNoClock => '注意，这是排位对局但没有计时！';

  @override
  String get success => '操作成功';

  @override
  String get automaticallyProceedToNextGameAfterMoving => '走棋后自动进入下一对局';

  @override
  String get autoSwitch => '自动切换';

  @override
  String get puzzles => '谜题';

  @override
  String get onlineBots => '在线机器人';

  @override
  String get aboutBotsOnLichess => '关于 Lichess 上的机器人';

  @override
  String get featuredBots => '精选机器人';

  @override
  String get tryPlayingTheseInnovativeChessEngines => '试试与这些有创意性的国际象棋引擎对弈吧！它们是我们的最爱。';

  @override
  String get communityBots => '社区机器人';

  @override
  String get moreChessEnginesCreatedByTheLichessCommunity => '更多由 Lichess 社区创建的国际象棋引擎。它们由其创建者托管，可能不会始终在线。';

  @override
  String get name => '名称';

  @override
  String get description => '描述';

  @override
  String get descPrivate => '私密描述';

  @override
  String get descPrivateHelp => '仅团队成员可见，设置后将覆盖公开简介为团队成员展示。';

  @override
  String get no => '否';

  @override
  String get yes => '是';

  @override
  String get website => '网站';

  @override
  String get mobile => '移动端';

  @override
  String get help => '帮助：';

  @override
  String get createANewTopic => '创建新话题';

  @override
  String get topics => '话题';

  @override
  String get posts => '帖子';

  @override
  String get lastPost => '最后回复';

  @override
  String get views => '浏览';

  @override
  String get replies => '回复';

  @override
  String get replyToThisTopic => '回复此话题';

  @override
  String get reply => '回复';

  @override
  String get reopen => '重新打开';

  @override
  String get quote => '引用';

  @override
  String get postEdited => '已编辑';

  @override
  String get message => '信息';

  @override
  String get createTheTopic => '创建话题';

  @override
  String get reportAUser => '举报用户';

  @override
  String get user => '用户';

  @override
  String get reason => '原因';

  @override
  String get cheat => '作弊';

  @override
  String get troll => '捣乱';

  @override
  String get other => '其他';

  @override
  String get reportCheatBoostHelp => '请附上对局链接解释该用户的行为问题。请不要只说“对手作弊”，而是解释为什么您认为对手作弊。';

  @override
  String get reportUsernameHelp => '解释此用户名有何冒犯之处。不要只说“冒犯/不当”，请告诉我们您是如何得出这个结论的，特别是当侮辱是隐晦的、非英语的、俚语或涉及历史/文化指涉时。';

  @override
  String get processReportFasterInEnglish => '如果您用英文撰写报告，我们可以更快地处理您的举报。';

  @override
  String by(String param) {
    return '由 $param 发布';
  }

  @override
  String importedByX(String param) {
    return '由 $param 导入';
  }

  @override
  String get thisTopicIsNowClosed => '此话题现已关闭。';

  @override
  String get blog => '博客';

  @override
  String get notes => '备注';

  @override
  String get typePrivateNotesHere => '请在此处撰写个人备注';

  @override
  String get writeAPrivateNoteAboutThisUser => '为此用户撰写个人备注';

  @override
  String get noNoteYet => '暂无备注';

  @override
  String get invalidUsernameOrPassword => '用户名或密码错误';

  @override
  String get incorrectPassword => '密码错误';

  @override
  String get invalidAuthenticationCode => '无效的验证码';

  @override
  String get clearField => '清除字段';

  @override
  String get orSeparator => '或';

  @override
  String get logInByEmail => '通过邮件登录';

  @override
  String get emailLoginInstructions => '我们将向您发送一封包含登录链接的邮件。';

  @override
  String get emailMeALink => '将链接发送到我的邮箱';

  @override
  String get currentPassword => '当前密码';

  @override
  String get newPassword => '新密码';

  @override
  String get newPasswordAgain => '新密码（再次输入）';

  @override
  String get newPasswordsDontMatch => '两次输入的新密码不匹配';

  @override
  String get newPasswordStrength => '密码强度';

  @override
  String get clockInitialTime => '起始时限';

  @override
  String get clockIncrement => '加秒';

  @override
  String get privacy => '隐私政策';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get letOtherPlayersFollowYou => '允许其他棋手关注您';

  @override
  String get letOtherPlayersChallengeYou => '允许其他棋手向您发起挑战';

  @override
  String get letOtherPlayersInviteYouToStudy => '允许其他棋手邀请您加入研习';

  @override
  String get sound => '音效';

  @override
  String get none => '无';

  @override
  String get fast => '快';

  @override
  String get normal => '普通';

  @override
  String get slow => '慢';

  @override
  String get insideTheBoard => '棋盘内';

  @override
  String get outsideTheBoard => '棋盘外';

  @override
  String get allSquaresOfTheBoard => '棋盘所有棋格';

  @override
  String get onSlowGames => '慢棋对局中';

  @override
  String get always => '总是';

  @override
  String get never => '从不';

  @override
  String get defeatOnly => '仅输棋';

  @override
  String get drawAndDefeat => '和棋与输棋';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 参加了 $param2';
  }

  @override
  String get victory => '胜局';

  @override
  String get defeat => '负局';

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1，与 $param2 进行的 $param3 对局';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1，与 $param2 进行的 $param3 对局';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1，与 $param2 进行的 $param3 对局';
  }

  @override
  String get timeline => '时间线';

  @override
  String get starting => '开始时间：';

  @override
  String get allInformationIsPublicAndOptional => '所有资料是公开且可选填的。';

  @override
  String get biographyDescription => '谈谈您自己、您的兴趣、您在国际象棋中的喜好、您最爱的开局、棋手等等。';

  @override
  String get listBlockedPlayers => '列出您已屏蔽的棋手';

  @override
  String get human => '人类';

  @override
  String get computer => '电脑';

  @override
  String get side => '执棋方';

  @override
  String get clock => '棋钟';

  @override
  String get opponent => '对手';

  @override
  String get learnMenu => '学棋';

  @override
  String get studyMenu => '研习';

  @override
  String get practice => '练习';

  @override
  String get community => '社区';

  @override
  String get tools => '工具';

  @override
  String get increment => '每步加秒';

  @override
  String get error_unknown => '无效值';

  @override
  String get error_required => '此字段为必填项';

  @override
  String get error_email => '此邮箱地址无效';

  @override
  String get error_email_acceptable => '此邮箱地址不可接受，请仔细检查后重试。';

  @override
  String get error_email_unique => '邮箱地址无效或已被占用';

  @override
  String get error_email_different => '这已经是您的邮箱地址';

  @override
  String error_minLength(String param) {
    return '至少 $param 个字符';
  }

  @override
  String error_maxLength(String param) {
    return '最多 $param 个字符';
  }

  @override
  String error_min(String param) {
    return '必须至少为 $param';
  }

  @override
  String error_max(String param) {
    return '必须最多为 $param';
  }

  @override
  String ifRatingIsPlusMinusX(String param) {
    return '允许等级分范围 ± $param';
  }

  @override
  String get ifRegistered => '仅注册用户';

  @override
  String get onlyExistingConversations => '仅现有的对话';

  @override
  String get onlyFriends => '仅限好友';

  @override
  String get menu => '菜单';

  @override
  String get castling => '王车易位';

  @override
  String get whiteCastlingKingside => '白方 O-O';

  @override
  String get blackCastlingKingside => '黑方 O-O';

  @override
  String tpTimeSpentPlaying(String param) {
    return '对局总时长：$param';
  }

  @override
  String get watchGames => '观看对局';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'Lichess TV：$param';
  }

  @override
  String get watch => '观看';

  @override
  String get videoLibrary => '视频库';

  @override
  String get streamersMenu => '主播';

  @override
  String get mobileApp => '移动应用';

  @override
  String get webmasters => '网站管理员';

  @override
  String get about => '关于';

  @override
  String aboutX(String param) {
    return '关于 $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceChessServer(String param1, String param2) {
    return '$param1 是一个$param2免费、开源共享、绝无广告的国际象棋平台。';
  }

  @override
  String get really => '完全';

  @override
  String get lichessUpdates => 'Lichess 动态';

  @override
  String get contribute => '协助我们';

  @override
  String get changelog => '更新日志';

  @override
  String get termsOfService => '服务条款';

  @override
  String get titleVerification => '头衔认证';

  @override
  String get sourceCode => '源代码';

  @override
  String get blockAds => '屏蔽广告';

  @override
  String get simultaneousExhibitions => '车轮战';

  @override
  String get host => '主持人';

  @override
  String hostColorX(String param) {
    return '主持人执棋方：$param';
  }

  @override
  String get yourPendingSimuls => '您待办的车轮战';

  @override
  String get createdSimuls => '新创建的车轮战';

  @override
  String get hostANewSimul => '主持新的车轮战';

  @override
  String get signUpToHostOrJoinASimul => '注册以主持或加入车轮战';

  @override
  String get noSimulFound => '未找到车轮战';

  @override
  String get noSimulExplanation => '该车轮战不存在。';

  @override
  String get returnToSimulHomepage => '返回车轮战主页';

  @override
  String get aboutSimul => '车轮战涉及一名棋手同时与多名棋手对局。';

  @override
  String get aboutSimulImage => '菲舍尔同时挑战 50 个对手，胜 47 局，和 2 局，负 1 局。';

  @override
  String get aboutSimulRealLife => '此概念取自真实的国际比赛。现实中，这需要主持人在各个棋桌间移动来走棋。';

  @override
  String get aboutSimulRules => '当车轮战开始时，每位棋手都与主持人开始一盘对局。当所有对局完成时，车轮战结束。';

  @override
  String get aboutSimulSettings => '车轮战始终是休闲对局。重赛、悔棋和加时功能均被禁用。';

  @override
  String get create => '创建';

  @override
  String get creatingASimul => '创建车轮战让您可以同时与多名棋手对弈。';

  @override
  String get simulVariantsHint => '如果您选择了多个变体，每位棋手可以选择他们更擅长的变体。';

  @override
  String get simulClockHint => '菲舍尔制时钟设置。您接受的对手越多，您可能需要的时间就越多。';

  @override
  String get simulAddExtraTime => '您可以为自己增加额外的初始时间，以帮助您应对车轮战。';

  @override
  String get extraClockTimeForHost => '主持人额外时间：';

  @override
  String get simulAddExtraTimePerPlayer => '为每位加入车轮战的棋手增加您时钟的初始时间。';

  @override
  String get simulHostExtraTimePerPlayer => '每加入位对手时获得的额外时间';

  @override
  String get lichessTournaments => 'Lichess 锦标赛';

  @override
  String get tournamentFAQ => '竞技场锦标赛常见问题';

  @override
  String get timeBeforeTournamentStarts => '锦标赛开始前等待时间';

  @override
  String get averageCentipawnLoss => '平均厘兵损失';

  @override
  String get accuracy => '准确度';

  @override
  String get keyboardShortcuts => '键盘快捷键';

  @override
  String get keyMoveBackwardOrForward => '后退/前进';

  @override
  String get keyGoToStartOrEnd => '跳到开始/结尾';

  @override
  String get keyGoToPreviousOrNextLine => '转到上一行/下一行';

  @override
  String get keyCycleSelectedVariation => '选择变着';

  @override
  String get keyShowOrHideComments => '显示/隐藏评论';

  @override
  String get keyShowOrHideCurrentVariation => '显示/隐藏当前变着';

  @override
  String get keyEnterOrExitVariation => '进入/退出变着';

  @override
  String get keyPreviousBranch => '上一个分支';

  @override
  String get keyNextBranch => '下一个分支';

  @override
  String get toggleVariationArrows => '开启变着箭头';

  @override
  String get cyclePreviousOrNextVariation => '切换上个/下个变着';

  @override
  String get toggleGlyphAnnotations => '开启着法评注';

  @override
  String get togglePositionAnnotations => '开启局面评注';

  @override
  String get toggleObservationAnnotations => '切换观战评注';

  @override
  String get variationArrowsInfo => '变着箭头让您无需使用着法列表即可导航';

  @override
  String get playSelectedMove => '走选定的着法';

  @override
  String get newTournament => '新锦标赛';

  @override
  String get tournamentHomeTitle => '提供多种时间限制和变体的国际象棋锦标赛';

  @override
  String get tournamentHomeDescription => '参加快节奏的国际象棋锦标赛！加入官方安排的锦标赛，或创建您自己的。子弹棋、超快棋、慢棋、Chess960、山丘之王、三次将军等等选项可供选择，带来无尽的国象乐趣。';

  @override
  String get tournamentNotFound => '未找到锦标赛';

  @override
  String get tournamentDoesNotExist => '此锦标赛不存在。';

  @override
  String get tournamentMayHaveBeenCanceled => '如果所有棋手在开始前都已离开，锦标赛可能已被取消。';

  @override
  String get returnToTournamentsHomepage => '返回锦标赛主页';

  @override
  String weeklyPerfTypeRatingDistribution(String param) {
    return '本周 $param 等级分分布';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return '您的 $param1 等级分是 $param2。';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return '您超过了 $param1 的 $param2 棋手。';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 超过了 $param2 的 $param3 棋手。';
  }

  @override
  String betterThanPercentPlayers(String param1, String param2) {
    return '超过了 $param1 的 $param2 棋手';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return '您尚未确立 $param 等级分。';
  }

  @override
  String get yourRating => '您的等级分';

  @override
  String get cumulative => '累积';

  @override
  String get glicko2Rating => 'Glicko-2 等级分';

  @override
  String get checkYourEmail => '请检查您的邮箱';

  @override
  String get weHaveSentYouAnEmailClickTheLink => '我们已向您发送了一封邮件。请点击邮件中的链接以激活您的账户。';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => '如果您没有收到邮件，请检查其可能存在的位置，例如您的垃圾邮件、社交或其他文件夹。';

  @override
  String get ifYouDoNotGetTheEmail => '如果 5 分钟内未收到邮件：';

  @override
  String get checkAllEmailFolders => '请检查所有垃圾邮件和其他文件夹';

  @override
  String verifyYourAddress(String param) {
    return '验证 $param 是您的邮箱地址';
  }

  @override
  String weHaveSentYouAnEmailTo(String param) {
    return '我们已向 $param 发送了一封邮件。请点击邮件中的链接以重置您的密码。';
  }

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return '注册即表示您同意$param。';
  }

  @override
  String readAboutOur(String param) {
    return '请阅读我们的$param。';
  }

  @override
  String get networkLagBetweenYouAndLichess => '您与 Lichess 之间的网络延迟';

  @override
  String get timeToProcessAMoveOnLichessServer => '在 Lichess 服务器上处理一步棋的时间';

  @override
  String get downloadAnnotated => '下载有评注的 PGN';

  @override
  String get downloadRaw => '下载无评注的 PGN';

  @override
  String get downloadImported => '下载导入的对局';

  @override
  String get downloadMyGames => '下载我的对局';

  @override
  String get downloadAllGames => '下载所有对局';

  @override
  String get downloadResults => '下载成绩';

  @override
  String get crosstable => '比分表';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => '在棋盘上滚动以浏览对局着法。';

  @override
  String get scrollOverComputerVariationsToPreviewThem => '在电脑变着上滚动以预览它们。';

  @override
  String get analysisShapesHowTo => '按右键（或 Shift+左键）在棋盘上画圈和箭头。对于其他颜色，请结合右键使用以下按键：';

  @override
  String get primaryColorArrowsHowTo => 'Ctrl 或 Shift = 红色；Command、Alt 或 Meta = 蓝色；各按一个键 = 黄色。';

  @override
  String get letOtherPlayersMessageYou => '允许其他棋手给您发送消息';

  @override
  String get receiveForumNotifications => '在论坛中被提及时接收通知';

  @override
  String get shareYourInsightsData => '分享您的对局洞察数据';

  @override
  String get withNobody => '不分享';

  @override
  String get withFriends => '仅限好友';

  @override
  String get withEverybody => '所有人';

  @override
  String get kidMode => '儿童模式';

  @override
  String get kidModeIsEnabled => '儿童模式已启用';

  @override
  String get kidModeExplanation => '安全第一。在儿童模式下，所有网站通信功能都被禁用。为您的孩子或学生启用此模式，以保护他们免受其他用户的影响。';

  @override
  String inKidModeTheLichessLogoGetsIconX(String param) {
    return '在儿童模式下，Lichess 徽标会显示一个 $param 图标，这样您就知道您的孩子是安全的。';
  }

  @override
  String get askYourChessTeacherAboutLiftingKidMode => '您的账户已被托管，请咨询您的国际象棋老师以解除儿童模式。';

  @override
  String get enableKidMode => '启用儿童模式';

  @override
  String get disableKidMode => '禁用儿童模式';

  @override
  String get security => '安全';

  @override
  String activeSessionsDescription(String param1, String param2) {
    return '这是已登录到您账户的设备和应用列表。如果您发现任何可疑活动，请务必<a href=\'$param1\'>检查您的备用邮箱地址</a>并<a href=\'$param2\'>更改密码</a>。';
  }

  @override
  String get sessions => '登录会话';

  @override
  String get revokeAllSessions => '撤销所有会话';

  @override
  String get playChessEverywhere => '在任何地方下棋！';

  @override
  String get everybodyGetsAllFeaturesForFree => '所有人均可免费使用全部功能';

  @override
  String get viewTheSolution => '查看解答';

  @override
  String get noChallenges => '暂无挑战';

  @override
  String get browserNotificationsDenied => '浏览器设置已禁用通知弹窗';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 主持了 $param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 加入了 $param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1 喜欢 $param2';
  }

  @override
  String get like => '点赞';

  @override
  String get liked => '已赞';

  @override
  String get quickPairing => '快速匹配';

  @override
  String get lobby => '大厅';

  @override
  String get anonymous => '匿名';

  @override
  String yourScore(String param) {
    return '您的得分：$param';
  }

  @override
  String get language => '语言';

  @override
  String get allLanguages => '所有语言';

  @override
  String get background => '背景';

  @override
  String get theme => '主题';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get picture => '图片';

  @override
  String get deviceTheme => '跟随系统';

  @override
  String get roundness => '圆度';

  @override
  String get backgroundImage => '背景图像';

  @override
  String get backgroundImageUrl => '背景图像链接：';

  @override
  String get imageOpacity => '图像不透明度';

  @override
  String get board => '棋盘';

  @override
  String get size => '尺寸';

  @override
  String get opacity => '不透明度';

  @override
  String get brightness => '亮度';

  @override
  String get contrast => '对比';

  @override
  String get hue => '色调';

  @override
  String get boardReset => '恢复默认';

  @override
  String get pieceSet => '棋子样式';

  @override
  String get showLess => '收起';

  @override
  String get showMore => '展开';

  @override
  String get embedInYourWebsite => '嵌入到您的网站';

  @override
  String get usernameAlreadyUsed => '此用户名已被使用，请尝试其他名称。';

  @override
  String get usernamePrefixInvalid => '用户名必须以字母开头。';

  @override
  String get usernameSuffixInvalid => '用户名必须以字母或数字结尾。';

  @override
  String get usernameCharsInvalid => '用户名只能包含字母、数字、下划线和连字符。不允许连续的下划线或连字符。';

  @override
  String get usernameUnacceptable => '此用户名不可接受。';

  @override
  String get playChessInStyle => '时尚对弈';

  @override
  String get chessBasics => '基础';

  @override
  String get coaches => '教练';

  @override
  String get invalidPgn => '无效的 PGN';

  @override
  String get invalidFen => '无效的 FEN';

  @override
  String get custom => '自定义';

  @override
  String get notifications => '通知';

  @override
  String notificationsX(String param1) {
    return '通知：$param1';
  }

  @override
  String perfRatingLabel(String param) {
    return '等级分：$param。';
  }

  @override
  String yourRatingIsX(String param) {
    return '您的等级分是 $param';
  }

  @override
  String get practiceWithComputer => '与电脑练习';

  @override
  String anotherWasX(String param) {
    return '其他着法是 $param';
  }

  @override
  String bestWasX(String param) {
    return '最佳着法是 $param';
  }

  @override
  String get youBrowsedAway => '您已浏览到别处啦';

  @override
  String get resumePractice => '继续练习';

  @override
  String get drawByFiftyMoves => '对局因 50 回合规则而和棋。';

  @override
  String get theGameIsADraw => '对局和棋。';

  @override
  String get computerThinking => '电脑正在思考...';

  @override
  String get seeBestMove => '查看最佳着法';

  @override
  String get hideBestMove => '隐藏最佳着法';

  @override
  String get getAHint => '获取提示';

  @override
  String get evaluatingYourMove => '正在评估您的着法...';

  @override
  String get whiteWinsGame => '白方获胜';

  @override
  String get blackWinsGame => '黑方获胜';

  @override
  String get learnFromYourMistakes => '从您的失误中学习';

  @override
  String get learnFromThisMistake => '从这个失误中学习';

  @override
  String get skipThisMove => '跳过此步';

  @override
  String get next => '继续';

  @override
  String xWasPlayed(String param) {
    return '走了 $param';
  }

  @override
  String get findBetterMoveForWhite => '为白方找到更好的着法';

  @override
  String get findBetterMoveForBlack => '为黑方找到更好的着法';

  @override
  String get resumeLearning => '继续学习';

  @override
  String get youCanDoBetter => '加油！有更好的一步棋！';

  @override
  String get tryAnotherMoveForWhite => '为白方另寻着法';

  @override
  String get tryAnotherMoveForBlack => '为黑方另寻着法';

  @override
  String get solution => '解法';

  @override
  String get waitingForAnalysis => '等待分析完成';

  @override
  String get noMistakesFoundForWhite => '未找到白方失误';

  @override
  String get noMistakesFoundForBlack => '未找到黑方失误';

  @override
  String get doneReviewingWhiteMistakes => '白方失误回顾完成';

  @override
  String get doneReviewingBlackMistakes => '黑方失误回顾完成';

  @override
  String get doItAgain => '再来一次';

  @override
  String get reviewWhiteMistakes => '回顾白方失误';

  @override
  String get reviewBlackMistakes => '回顾黑方失误';

  @override
  String get advantage => '优势';

  @override
  String get opening => '开局';

  @override
  String get middlegame => '中局';

  @override
  String get endgame => '残局';

  @override
  String get conditionalPremoves => '条件预走棋';

  @override
  String get addCurrentVariation => '添加当前变着';

  @override
  String get playVariationToCreateConditionalPremoves => '走一步变着以创建条件预走棋';

  @override
  String get noConditionalPremoves => '无条件预走棋';

  @override
  String playX(String param) {
    return '走 $param';
  }

  @override
  String challengeX(String param) {
    return '挑战 $param';
  }

  @override
  String get showUnreadLichessMessage => '您收到了一条来自 Lichess 的私信。';

  @override
  String get readTheMessage => '阅读消息';

  @override
  String get sorry => '抱歉 :(';

  @override
  String get weHadToTimeYouOutForAWhile => '我们不得不暂时将您封禁一段时间。';

  @override
  String get why => '为什么？';

  @override
  String get pleasantChessExperience => '我们致力于为所有人提供愉快的国际象棋体验。';

  @override
  String get goodPractice => '为此，我们必须确保每位棋手都遵循我们的规范。';

  @override
  String get potentialProblem => '当检测到潜在问题时，我们会显示此消息。';

  @override
  String get howToAvoidThis => '如何避免这种情况？';

  @override
  String get playEveryGame => '完成您开始的每一场对局。';

  @override
  String get tryToWin => '尽力赢下（或至少和棋）您参与的每一场对局。';

  @override
  String get resignLostGames => '在必输的对局中认输（不要让时钟走完）。';

  @override
  String get temporaryInconvenience => '我们对暂时的不便表示歉意，';

  @override
  String get wishYouGreatGames => '并祝您在 lichess.org 上对局愉快。';

  @override
  String get thankYouForReading => '感谢您的阅读！';

  @override
  String get lifetimeScore => '历史总战绩';

  @override
  String get currentMatchScore => '当前对局成绩';

  @override
  String get agreementAssistance => '我同意在对局中任何时刻都不会接受帮助（来自电脑引擎、书籍、数据库或其他人）。';

  @override
  String get agreementNice => '我同意我将始终尊重其他棋手。';

  @override
  String agreementMultipleAccounts(String param) {
    return '我同意我不会创建多个账户（除非出于$param中所述的原因）。';
  }

  @override
  String get searchOrStartNewDiscussion => '搜索或开始新对话';

  @override
  String get edit => '编辑';

  @override
  String get ultraBullet => '超子弹棋';

  @override
  String get bullet => '子弹棋';

  @override
  String get blitz => '超快棋';

  @override
  String get rapid => '快棋';

  @override
  String get classical => '慢棋';

  @override
  String get ultraBulletDesc => '急速对战：少于 30 秒';

  @override
  String get bulletDesc => '高速对战：少于 3 分钟';

  @override
  String get blitzDesc => '快速对战：3 到 8 分钟';

  @override
  String get rapidDesc => '普速对战：8 到 25 分钟';

  @override
  String get classicalDesc => '慢棋对局：25 分钟及以上';

  @override
  String get correspondenceDesc => '通讯棋对局：每步棋一天或数天';

  @override
  String get puzzleDesc => '战术训练';

  @override
  String get important => '重要提示';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return '您的问题可能已 $param1 有了解答';
  }

  @override
  String get inTheFAQ => '在常见问题中';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return '要举报用户作弊或不良行为，$param1';
  }

  @override
  String get useTheReportForm => '请使用举报表单';

  @override
  String toRequestSupport(String param1) {
    return '如需请求支持，$param1';
  }

  @override
  String get tryTheContactPage => '请尝试联系页面';

  @override
  String makeSureToRead(String param1) {
    return '请务必阅读 $param1';
  }

  @override
  String get theForumEtiquette => '论坛礼仪';

  @override
  String get pleaseBeNiceInTheForum => '聊天时请注意文明用语！';

  @override
  String get thisTopicIsArchived => '此话题已被归档，无法再回复。';

  @override
  String joinTheTeamXToPost(String param1) {
    return '加入 $param1，以在此论坛发帖';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 团队';
  }

  @override
  String get youCannotPostYetPlaySomeGames => '您暂时无法在论坛发帖。请先进行一些对局吧！';

  @override
  String get subscribe => '订阅';

  @override
  String get unsubscribe => '取消订阅';

  @override
  String mentionedYouInX(String param1) {
    return '在“$param1”中提到了您。';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1 在“$param2”中提到了您。';
  }

  @override
  String invitedYouToX(String param1) {
    return '邀请您加入“$param1”。';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1 邀请您加入“$param2\"。';
  }

  @override
  String get youAreNowPartOfTeam => '您现在是该团队的成员。';

  @override
  String youHaveJoinedTeamX(String param1) {
    return '您已加入“$param1”。';
  }

  @override
  String get congratsYouWon => '恭喜，您赢了！';

  @override
  String gameVsX(String param1) {
    return '与 $param1 的对局';
  }

  @override
  String resVsX(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String get lostAgainstTOSViolator => '您输给了违反 Lichess 服务条款的用户，从而失去了等级分';

  @override
  String refundXpointsTimeControlY(String param1, String param2) {
    return '补偿：$param1 点 $param2 等级分。';
  }

  @override
  String get timeAlmostUp => '时间快到了！';

  @override
  String get clickToRevealEmailAddress => '[点击显示邮箱地址]';

  @override
  String get download => '下载';

  @override
  String get coachManager => '教练管理';

  @override
  String get streamerManager => '直播管理';

  @override
  String get cancelTournament => '取消锦标赛';

  @override
  String get tournDescription => '锦标赛描述';

  @override
  String get tournDescriptionHelp => '您有什么特别想告知参与者的吗？请尽量简短描述。支持 Markdown 链接格式：[名称](网址)';

  @override
  String get ratedFormHelp => '对局为排位对局，将影响棋手等级分';

  @override
  String get onlyMembersOfTeam => '仅团队成员';

  @override
  String get noRestriction => '无限制';

  @override
  String get minimumRatedGames => '最少排位对局数';

  @override
  String get minimumAccountAge => '最短账户注册时长';

  @override
  String get titledPlayersBypassRestriction => '头衔棋手可绕过此限制';

  @override
  String get minimumRating => '最低等级分';

  @override
  String get maximumWeeklyRating => '最高周等级分';

  @override
  String positionInputHelp(String param) {
    return '粘贴一个有效的 FEN，使每场对局都从给定局面开始。\n这仅对标准对局有效，不适用于变体。\n您可以使用 $param 生成 FEN 局面，然后粘贴到这里。\n留空则从正常的初始局面开始对局。';
  }

  @override
  String get cancelSimul => '取消车轮战';

  @override
  String get simulHostcolor => '每盘对局的主持人执棋方';

  @override
  String get estimatedStart => '预计开始时间';

  @override
  String simulFeatured(String param) {
    return '在 $param 上展示';
  }

  @override
  String simulFeaturedHelp(String param) {
    return '在 $param 上向所有人展示您的车轮战。设为私有车轮战请禁用此选项。';
  }

  @override
  String get simulDescription => '车轮战描述';

  @override
  String get simulDescriptionHelp => '写下您想要告诉参与者的任何内容';

  @override
  String youCanFormatTextUsing(String param) {
    return '您可以使用 $param 来格式化文本。';
  }

  @override
  String get embedsAvailable => '粘贴对局链接或研习章节链接以将其嵌入。';

  @override
  String get inYourLocalTimezone => '使用您的本地时区';

  @override
  String get tournChat => '锦标赛聊天室';

  @override
  String get noChat => '关闭聊天';

  @override
  String get onlyTeamLeaders => '仅限团队领导';

  @override
  String get onlyTeamMembers => '仅限团队成员';

  @override
  String get moveListNavigation => '着法列表导航';

  @override
  String get mouseTricks => '鼠标使用技巧';

  @override
  String get toggleLocalAnalysis => '使用本地分析';

  @override
  String get toggleAllAnalysis => '使用本地 + 服务器分析';

  @override
  String get playComputerMove => '走电脑最佳着法';

  @override
  String get analysisOptions => '分析选项';

  @override
  String get focusChat => '聚焦聊天';

  @override
  String get showHelpDialog => '显示此帮助对话框';

  @override
  String get reopenYourAccount => '重新激活您的账户';

  @override
  String get reopenYourAccountDescription => '如果您关闭了账户，但此后又改变了主意，您可以获得一次恢复账户的机会。';

  @override
  String get emailAssociatedToaccount => '与此账户关联的邮箱地址';

  @override
  String get sentEmailWithLink => '我们已向您发送了一封包含链接的邮件。';

  @override
  String get tournamentEntryCode => '锦标赛入场码';

  @override
  String get hangOn => '请稍等！';

  @override
  String gameInProgress(String param) {
    return '您正在与 $param 进行对局。';
  }

  @override
  String get abortTheGame => '终止此对局';

  @override
  String get resignTheGame => '认输';

  @override
  String get youCantStartNewGame => '轮到您行棋时，您无法开始新的对局！';

  @override
  String get since => '自';

  @override
  String get until => '至';

  @override
  String get lichessDbExplanation => '来自 Lichess 的排位对局';

  @override
  String get switchSides => '更换所持颜色';

  @override
  String get closingAccountWithdrawAppeal => '关闭您的账户将撤销您的申诉';

  @override
  String get ourEventTips => '举办赛事的小建议';

  @override
  String get instructions => '说明';

  @override
  String get showMeEverything => '显示全部内容';

  @override
  String get lichessPatronInfo => 'Lichess 是一家慈善机构，也是完全的自由/开源软件。我们依靠用户的赞助来支持运营成本、开发和内容。如果没有慷慨的社区，我们将无法维持网站的运行。感谢您的加入！';

  @override
  String get nothingToSeeHere => '目前这里什么都没有。';

  @override
  String get stats => '统计信息';

  @override
  String get accessibility => '无障碍模式';

  @override
  String get enableBlindMode => '启用视障模式';

  @override
  String get disableBlindMode => '禁用视障模式';

  @override
  String get copyToClipboard => '复制到剪贴板';

  @override
  String get online => '在线';

  @override
  String get offline => '离线';

  @override
  String get search => '搜索';

  @override
  String get clearSearch => '清除搜索';

  @override
  String searchInX(String param) {
    return '在 \"$param\" 中搜索';
  }

  @override
  String thereAreNoResultsForX(String param) {
    return '未找到“$param”的结果';
  }

  @override
  String get tags => '标签';

  @override
  String get enPassant => '吃过路兵';

  @override
  String get settings => '设置';

  @override
  String get verifyingYourDevice => '正在验证您的设备...';

  @override
  String get chessOpenings => '国际象棋开局';

  @override
  String get boards => '棋盘';

  @override
  String get write => '撰写';

  @override
  String get preview => '预览';

  @override
  String get done => '完成';

  @override
  String opponentLeftCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您的对手已离开对局，您可以在 $count 秒后宣布胜利。',
    );
    return '$_temp0';
  }

  @override
  String mateInXHalfMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将杀（$count 步内）',
    );
    return '$_temp0';
  }

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次败着',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次错着',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次失准',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位在线棋手',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 场对局',
    );
    return '$_temp0';
  }

  @override
  String ratingXOverYGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 场对局后的 $count 等级分',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 收藏',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '排名每 $count 分钟更新一次',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 道谜题',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '与您进行了 $count 场对局',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 排位对局',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 胜',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 负',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 和',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 正在进行',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '添加对方 $count 秒',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 锦标赛得分',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 研习',
    );
    return '$_temp0';
  }

  @override
  String nbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 车轮战',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成至少 $count 场排位对局',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成至少 $count 场 $param2 排位对局',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您需要再完成 $count 场 $param2 排位对局',
    );
    return '$_temp0';
  }

  @override
  String needNbMoreGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您需要再完成 $count 场排位对局',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 场对局',
    );
    return '$_temp0';
  }

  @override
  String nbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 好友在线',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 关注者',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 正在关注',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 场对局进行中',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多 $count 个字符',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个屏蔽',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 论坛帖子',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisWeek(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本周有 $count 名 $param2 棋手。',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '支持 $count 种语言！',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 秒走首步棋',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '并保存 $count 条预走棋线路',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => '走一步棋以开始';

  @override
  String get stormYouPlayTheWhitePiecesInAllPuzzles => '所有谜题中您执白方';

  @override
  String get stormYouPlayTheBlackPiecesInAllPuzzles => '所有谜题中您执黑方';

  @override
  String get stormPuzzlesSolved => '已解决的谜题数';

  @override
  String get stormNewDailyHighscore => '新的单日最高分！';

  @override
  String get stormNewWeeklyHighscore => '新的每周最高分！';

  @override
  String get stormNewMonthlyHighscore => '新的每月最高分！';

  @override
  String get stormNewAllTimeHighscore => '新的历史最高分！';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return '之前最高分为 $param';
  }

  @override
  String get stormPlayAgain => '再玩一次';

  @override
  String stormHighscoreX(String param) {
    return '最高分：$param';
  }

  @override
  String get stormScore => '得分';

  @override
  String get stormMoves => '着法数';

  @override
  String get stormAccuracy => '准确度';

  @override
  String get stormCombo => '连击数';

  @override
  String get stormTime => '用时';

  @override
  String get stormTimePerMove => '每步用时';

  @override
  String get stormHighestSolved => '最高解决难度';

  @override
  String get stormPuzzlesPlayed => '玩过的谜题数';

  @override
  String get stormNewRun => '新挑战（快捷键：空格）';

  @override
  String get stormEndRun => '结束挑战（快捷键：回车）';

  @override
  String get stormHighscores => '最高分';

  @override
  String get stormViewBestRuns => '查看最佳挑战记录';

  @override
  String get stormBestRunOfDay => '今日最佳挑战';

  @override
  String get stormRuns => '挑战次数';

  @override
  String get stormGetReady => '准备就绪！';

  @override
  String get stormWaitingForMorePlayers => '等待更多棋手加入…';

  @override
  String get stormRaceComplete => '竞速结束！';

  @override
  String get stormSpectating => '观战中';

  @override
  String get stormJoinTheRace => '加入竞速！';

  @override
  String get stormStartTheRace => '开始竞速';

  @override
  String stormYourRankX(String param) {
    return '您的排名：$param';
  }

  @override
  String get stormWaitForRematch => '等待重赛';

  @override
  String get stormNextRace => '下一场竞速';

  @override
  String get stormJoinRematch => '加入重赛';

  @override
  String get stormWaitingToStart => '等待开始';

  @override
  String get stormCreateNewGame => '创建新对局';

  @override
  String get stormJoinPublicRace => '加入公开竞速';

  @override
  String get stormRaceYourFriends => '与好友竞速';

  @override
  String get stormSkip => '跳过';

  @override
  String get stormSkipHelp => '每场竞速可跳过一次着法：';

  @override
  String get stormSkipExplanation => '跳过此着法以保持连击！每场竞速仅限一次。';

  @override
  String get stormFailedPuzzles => '失败的谜题';

  @override
  String get stormSlowPuzzles => '慢速谜题';

  @override
  String get stormSkippedPuzzle => '跳过的谜题';

  @override
  String get stormThisWeek => '本周';

  @override
  String get stormThisMonth => '本月';

  @override
  String get stormAllTime => '历史所有';

  @override
  String get stormClickToReload => '点击重新加载';

  @override
  String get stormThisRunHasExpired => '此挑战已过期！';

  @override
  String get stormThisRunWasOpenedInAnotherTab => '此挑战已在其他标签页打开！';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次挑战',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了 $count 次 $param2 的挑战',
    );
    return '$_temp0';
  }

  @override
  String get streamerLichessStreamers => 'Lichess 主播';

  @override
  String get studyPrivate => '私人';

  @override
  String get studyMyStudies => '我的研习';

  @override
  String get studyStudiesIContributeTo => '我贡献的研习';

  @override
  String get studyMyPublicStudies => '我的公开研习';

  @override
  String get studyMyPrivateStudies => '我的私人研习';

  @override
  String get studyMyFavoriteStudies => '我收藏的研习';

  @override
  String get studyWhatAreStudies => '什么是研习？';

  @override
  String get studyAllStudies => '所有研习';

  @override
  String studyStudiesCreatedByX(String param) {
    return '由 $param 创建的研习';
  }

  @override
  String get studyNoneYet => '暂无';

  @override
  String get studyHot => '热门';

  @override
  String get studyDateAddedNewest => '添加日期（最新）';

  @override
  String get studyDateAddedOldest => '添加日期（最早）';

  @override
  String get studyRecentlyUpdated => '最近更新';

  @override
  String get studyMostPopular => '最受欢迎';

  @override
  String get studyAlphabetical => '按字母顺序';

  @override
  String get studyRelevant => '相关内容';

  @override
  String get studyAddNewChapter => '添加新章节';

  @override
  String get studyAddMembers => '添加成员';

  @override
  String get studyInviteToTheStudy => '邀请加入研习';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => '请仅邀请您认识并且确实想加入此研习的棋手。';

  @override
  String get studySearchByUsername => '按用户名搜索';

  @override
  String get studySpectator => '旁观者';

  @override
  String get studyContributor => '贡献者';

  @override
  String get studyRemove => '移除';

  @override
  String get studyLeaveTheStudy => '离开研习';

  @override
  String get studyYouAreNowAContributor => '您现在是一名贡献者';

  @override
  String get studyYouAreNowASpectator => '你现在是一位旁观者';

  @override
  String get studyPgnTags => 'PGN 标签';

  @override
  String get studyLike => '点赞';

  @override
  String get studyNewTag => '新建标签';

  @override
  String get studyCommentThisPosition => '评论此局面';

  @override
  String get studyCommentThisMove => '评论这步走法';

  @override
  String get studyAnnotateWithGlyphs => '使用符号评注';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => '章节太短，无法进行分析。';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => '只有研习贡献者可以请求电脑分析。';

  @override
  String get studyMakeSureTheChapterIsComplete => '请确保章节已完整。您只能请求一次分析。';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => '所有同步成员保持在相同局面';

  @override
  String get studyShareChanges => '与旁观者共享更改并保存到服务器';

  @override
  String get studyPlaying => '正在对局';

  @override
  String get studyShowResults => '结果';

  @override
  String get studyShowEvalBar => '评估条';

  @override
  String get studyNext => '下一页';

  @override
  String get studyShareAndExport => '分享并导出';

  @override
  String get studyCloneStudy => '复制';

  @override
  String get studyStudyPgn => '研习 PGN';

  @override
  String get studyChapterPgn => '章节 PGN';

  @override
  String get studyCopyChapterPgn => '复制 PGN';

  @override
  String get studyCopyRawChapterPgn => '复制原始 PGN';

  @override
  String get studyDownloadGame => '下载对局';

  @override
  String get studyStudyUrl => '研习链接';

  @override
  String get studyCurrentChapterUrl => '当前章节链接';

  @override
  String get studyPasteToEmbedChapterInForumOrBlog => '您可以将此链接粘贴到论坛或您的 Lichess 博客中以嵌入该章节。';

  @override
  String get studyStartAtInitialPosition => '从初始局面开始';

  @override
  String studyStartAtX(String param) {
    return '从 $param 开始';
  }

  @override
  String get studyEmbedInYourWebsite => '嵌入您的网站';

  @override
  String get studyReadMoreAboutEmbedding => '阅读更多关于嵌入的内容';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => '只有公开研习可以嵌入！';

  @override
  String get studyOpen => '打开';

  @override
  String studyXBroughtToYouByY(String param1, String param2) {
    return '$param1 由 $param2 提供';
  }

  @override
  String get studyStudyNotFound => '未找到研习';

  @override
  String get studyEditChapter => '编辑章节';

  @override
  String get studyNewChapter => '新建章节';

  @override
  String studyImportFromChapterX(String param) {
    return '从 $param 导入';
  }

  @override
  String get studyOrientation => '棋盘方向';

  @override
  String get studyAnalysisMode => '分析模式';

  @override
  String get studyPinnedChapterComment => '置顶评论';

  @override
  String get studySaveChapter => '保存章节';

  @override
  String get studyClearAnnotations => '清除注释';

  @override
  String get studyClearVariations => '清除变着';

  @override
  String get studyDeleteChapter => '删除章节';

  @override
  String get studyDeleteThisChapter => '删除本章节？本操作无法撤销！';

  @override
  String get studyClearAllCommentsInThisChapter => '清除此章节中的所有评论、符号和绘制图形';

  @override
  String get studyRightUnderTheBoard => '棋盘正下方';

  @override
  String get studyNoPinnedComment => '无';

  @override
  String get studyNormalAnalysis => '常规分析';

  @override
  String get studyHideNextMoves => '隐藏后续着法';

  @override
  String get studyInteractiveLesson => '互动课程';

  @override
  String studyChapterX(String param) {
    return '第 $param 章';
  }

  @override
  String get studyEmpty => '空';

  @override
  String get studyStartFromInitialPosition => '从初始局面开始';

  @override
  String get studyEditor => '编辑器';

  @override
  String get studyStartFromCustomPosition => '从自定义局面开始';

  @override
  String get studyLoadAGameByUrl => '通过链接加载对局';

  @override
  String get studyLoadAPositionFromFen => '从 FEN 加载局面';

  @override
  String get studyLoadAGameFromPgn => '从 PGN 加载对局';

  @override
  String get studyAutomatic => '自动';

  @override
  String get studyUrlOfTheGame => '对局的链接，每行一个';

  @override
  String get studyCreateChapter => '创建章节';

  @override
  String get studyCreateStudy => '创建研习';

  @override
  String get studyEditStudy => '编辑研习';

  @override
  String get studyVisibility => '可见性';

  @override
  String get studyPublic => '公开';

  @override
  String get studyUnlisted => '未列出';

  @override
  String get studyInviteOnly => '仅限受邀';

  @override
  String get studyAllowCloning => '允许复制';

  @override
  String get studyNobody => '无';

  @override
  String get studyOnlyMe => '仅我';

  @override
  String get studyContributors => '贡献者';

  @override
  String get studyMembers => '成员';

  @override
  String get studyEveryone => '所有人';

  @override
  String get studyEnableSync => '启用同步';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => '确认：让所有人保持在相同局面';

  @override
  String get studyNoLetPeopleBrowseFreely => '取消：让棋手自由选择';

  @override
  String get studyPinnedStudyComment => '置顶评论';

  @override
  String get studyStart => '开始';

  @override
  String get studyClearChat => '清空聊天';

  @override
  String get studyDeleteTheStudyChatHistory => '删除研习聊天记录？此操作不可撤销！';

  @override
  String get studyDeleteStudy => '删除研习';

  @override
  String studyConfirmDeleteStudy(String param) {
    return '您确定要删除整个研习？此操作不可撤销！请输入研习名称以确认：$param';
  }

  @override
  String get studyWhereDoYouWantToStudyThat => '您想在何处研习此内容？';

  @override
  String get studyGoodMove => '好着';

  @override
  String get studyBrilliantMove => '妙着';

  @override
  String get studyInterestingMove => '趣味着法';

  @override
  String get studyDubiousMove => '可疑着法';

  @override
  String get studyOnlyMove => '唯一着法';

  @override
  String get studyZugzwang => '楚茨文格';

  @override
  String get studyEqualPosition => '均势局面';

  @override
  String get studyUnclearPosition => '局面不明';

  @override
  String get studyWhiteIsSlightlyBetter => '白方稍优';

  @override
  String get studyBlackIsSlightlyBetter => '黑方稍优';

  @override
  String get studyWhiteIsBetter => '白方优势';

  @override
  String get studyBlackIsBetter => '黑方优势';

  @override
  String get studyWhiteIsWinning => '白方胜势';

  @override
  String get studyBlackIsWinning => '黑方胜势';

  @override
  String get studyNovelty => '创新着法';

  @override
  String get studyDevelopment => '子力发展';

  @override
  String get studyInitiative => '主动权';

  @override
  String get studyAttack => '进攻';

  @override
  String get studyCounterplay => '反击';

  @override
  String get studyTimeTrouble => '无暇多虑';

  @override
  String get studyWithCompensation => '优势补偿';

  @override
  String get studyWithTheIdea => '意图';

  @override
  String get studyNextChapter => '下一章';

  @override
  String get studyPrevChapter => '上一章';

  @override
  String get studyStudyActions => '研习操作';

  @override
  String get studyTopics => '主题';

  @override
  String get studyMyTopics => '我的主题';

  @override
  String get studyPopularTopics => '热门主题';

  @override
  String get studyManageTopics => '管理主题';

  @override
  String get studyBack => '返回';

  @override
  String get studyPlayAgain => '重玩';

  @override
  String get studyWhatWouldYouPlay => '在此局面下，您会走哪一步？';

  @override
  String get studyYouCompletedThisLesson => '恭喜！您已完成本课程。';

  @override
  String studyPerPage(String param) {
    return '每页 $param 条';
  }

  @override
  String get studyGetTheTour => '需要帮助？开始引导！';

  @override
  String get studyWelcomeToLichessStudyTitle => '欢迎来到 Lichess 研习！';

  @override
  String get studyWelcomeToLichessStudyText => '这是一个共享分析棋盘。<br><br>用它来分析和对局评注，<br>与朋友讨论局面，<br>当然，还可以用于象棋课程！<br><br>这是一个强大的工具，让我们花点时间看看它是如何工作的。';

  @override
  String get studySharedAndSaveTitle => '共享与保存';

  @override
  String get studySharedAndSavedText => '其他成员可以实时看到您的着法！<br>此外，所有内容都会被永久保存。';

  @override
  String get studyStudyMembersTitle => '研习成员';

  @override
  String studyStudyMembersText(String param1, String param2) {
    return '$param1 旁观者可以查看研习并在聊天中发言。<br><br>$param2 贡献者可以走棋并更新研习。';
  }

  @override
  String studyAddMembersText(String param) {
    return '点击 $param 按钮。<br>然后决定谁可以或不可以贡献。';
  }

  @override
  String get studyStudyChaptersTitle => '研习章节';

  @override
  String get studyStudyChaptersText => '一个研习可以包含多个章节。<br>每个章节都有一个独立的初始局面和着法树。';

  @override
  String get studyCommentPositionTitle => '评论某个局面';

  @override
  String studyCommentPositionText(String param) {
    return '点击 $param 按钮，或者右键点击右侧的着法列表。<br>评论是共享并保存的。';
  }

  @override
  String get studyAnnotatePositionTitle => '评注某个局面';

  @override
  String get studyAnnotatePositionText => '点击 !? 按钮，或者右键点击右侧的着法列表。<br>评注符号是共享并保存的。';

  @override
  String get studyConclusionTitle => '感谢您抽出宝贵的时间';

  @override
  String get studyConclusionText => '您可以在个人资料页找到您<a href=\'/study/mine/hot\'>之前的研习</a>。<br>还有一篇<a href=\'//lichess.org/blog/V0KrLSkAAMo3hsi4/study-chess-the-lichess-way\'>关于研习的博客文章</a>。<br>高级用户可以按\"?\"键查看键盘快捷键。<br>祝您研习愉快！';

  @override
  String get studyCreateChapterTitle => '让我们创建一个研习章节';

  @override
  String get studyCreateChapterText => '一个研习可以有多个章节。<br>每个章节都有独立的着法树，<br>并且可以通过多种方式创建。';

  @override
  String get studyFromInitialPositionTitle => '从初始局面开始';

  @override
  String get studyFromInitialPositionText => '仅为新对局设置棋盘。<br>适合探索开局。';

  @override
  String get studyCustomPositionTitle => '自定义局面';

  @override
  String get studyCustomPositionText => '按您的方式设置棋盘。<br>适合探索残局。';

  @override
  String get studyLoadGameFromTheWebTitle => '从网页加载对局';

  @override
  String get studyLoadGameFromTheWebText => '粘贴对局链接<br>（例如 lichess.org/game/7fHIU0XI）<br>以在章节中加载对局着法。';

  @override
  String get studyFromFenStringTitle => '导入 FEN 代码';

  @override
  String get studyFromFenStringText => '粘贴 FEN 格式的局面<br><i>4k3/4rb2/8/7p/8/5Q2/1PP5/1K6 w</i><br>以从某个局面开始章节。';

  @override
  String get studyFromPgnGameTitle => '导入 PGN 代码';

  @override
  String get studyFromPgnGameText => '粘贴 PGN 格式的对局。<br>以加载章节中的着法、评论和变着。';

  @override
  String get studyVariantsAreSupportedTitle => '研习支持变体';

  @override
  String get studyVariantsAreSupportedText => '是的，您可以研习 Crazyhouse<br>以及所有 Lichess 变体！';

  @override
  String get studyChapterConclusionText => '章节会被永久保存。<br>祝您愉快地组织您的象棋内容！';

  @override
  String get studyDoubleDefeat => '双方负';

  @override
  String get studyBlackDefeatWhiteCanNotWin => '黑方负，但白方无法获胜';

  @override
  String get studyWhiteDefeatBlackCanNotWin => '白方负，但黑方无法获胜';

  @override
  String get studyAnalysisEditor => '分析编辑器';

  @override
  String get studyClearLocal => '清除本地分析？';

  @override
  String get studyClearPublished => '清除已发布的分析？';

  @override
  String get studyRequestAServerAnalysis => '请求服务器分析';

  @override
  String get studyAnalyzeOnYourDevice => '本地分析';

  @override
  String get studySearchChapters => '搜索章节';

  @override
  String get studySearchGames => '搜索对局';

  @override
  String studyNbChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个章节',
    );
    return '$_temp0';
  }

  @override
  String studyNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个对局',
    );
    return '$_temp0';
  }

  @override
  String studyNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位成员',
    );
    return '$_temp0';
  }

  @override
  String studyPasteYourPgnTextHereUpToNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在此处以 PGN 文本格式粘贴对局。每个对局将创建一个新章节。研习最多可包含 $count 个章节。',
    );
    return '$_temp0';
  }

  @override
  String get teamTeam => '团队';

  @override
  String get teamTeamUpdates => '团队动态';

  @override
  String get teamIncorrectEntryCode => '准入码不正确。';

  @override
  String teamBattleOfNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个团队的对战',
    );
    return '$_temp0';
  }

  @override
  String teamNbLeadersPerTeam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每个团队 $count 名领导',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => '双重认证';

  @override
  String get tfaAuthenticationCode => '身份验证码';

  @override
  String get tfaOpenTwoFactorApp => '请在您的设备上打开双重认证应用，查看您的身份验证码以验证身份。';

  @override
  String get timeagoJustNow => '即将开始';

  @override
  String get timeagoRightNow => '正在进行';

  @override
  String get timeagoCompleted => '已完成';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 月后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年后',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 月前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 分钟',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 小时',
    );
    return '$_temp0';
  }

  @override
  String get ublogCommunity => '社区';

  @override
  String ublogXBlog(String param) {
    return '$param 的博客';
  }

  @override
  String get ublogLatestBlogPosts => '最新博客文章';

  @override
  String get variantStandard => '标准棋';

  @override
  String get variantStandardTitle => '国际象棋标准规则（国际棋联）';

  @override
  String get variantChess960 => 'Chess960';

  @override
  String get variantChess960Title => '底线棋子的起始位置随机生成';

  @override
  String get variantKingOfTheHill => '山丘之王';

  @override
  String get variantKingOfTheHillTitle => '将您的王移至中心区域即可获胜';

  @override
  String get variantThreeCheck => '三次将军';

  @override
  String get variantThreeCheckTitle => '将军对手 3 次即可获胜';

  @override
  String get variantAntichess => '弃子棋';

  @override
  String get variantAntichessTitle => '输掉所有棋子（或被逼和）即可获胜';

  @override
  String get variantAtomic => '原子棋';

  @override
  String get variantAtomicTitle => '“核爆”对手的王即可获胜';

  @override
  String get variantHorde => '部落棋';

  @override
  String get variantHordeTitle => '一方拥有大量兵，另一方拥有常规军队';

  @override
  String get variantRacingKings => '竞王棋';

  @override
  String get variantRacingKingsTitle => '将您的王移动至棋盘另一侧即可获胜';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => '被吃掉的棋子可以放回棋盘上，代替走子';

  @override
  String get variantFromPosition => '自定义局面';

  @override
  String get variantFromPositionTitle => '来自自定义局面的标准国际象棋';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw(): super('zh_TW');

  @override
  String get mobileAcceptDraw => '是否同意和棋？';

  @override
  String get mobileAccount => '帳號';

  @override
  String get mobileAccountPreferences => '帳號設定';

  @override
  String get mobileAccountPreferencesHelp => '這些設定將應用於您帳號下的所有裝置。';

  @override
  String get mobileAddToStudy => '加入學習';

  @override
  String get mobileAllGames => '所有棋局';

  @override
  String get mobileAllowTakebacksAndHints => '允許悔棋和提示';

  @override
  String get mobileAppLogs => '應用程式紀錄';

  @override
  String get mobileAmoledBlack => '黑色主題';

  @override
  String get mobileAreYouSure => '您確定嗎？';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return '您確定要下載 NNUE檔案（$param）嗎？';
  }

  @override
  String get mobileBoardPositionLandscape => '橫向模式下的棋盤位置';

  @override
  String get mobileBoardSettings => '棋盤設定';

  @override
  String get mobileCancelTakebackOffer => '取消悔棋請求';

  @override
  String get mobileChallengeCreated => '挑戰已建立：對戰開始時您將收到通知。\n您可以在首頁分頁中查看。';

  @override
  String get mobileChapterName => '章節名稱';

  @override
  String get mobileChessEngine => '象棋引擎';

  @override
  String get mobileChooseCustomBackground => '選擇背景';

  @override
  String get mobileClearButton => '清除';

  @override
  String get mobileCodeFieldLabel => '驗證碼';

  @override
  String get mobileCopied => '已複製。';

  @override
  String get mobileCorrespondenceClearSavedMove => '清除已儲存移動';

  @override
  String get mobileCustomizeButton => '自訂';

  @override
  String get mobileCustomizeHomeTip => '提示：您可以將更多小工具新增至主畫面，或移除不需要的小工具！';

  @override
  String get mobileCustomizeHomeTipDismiss => '關閉';

  @override
  String get mobileDangerZone => '危險區';

  @override
  String get mobileDeleteYourAccount => '刪除您的帳戶';

  @override
  String get mobileDisplayModeCompact => '精簡';

  @override
  String get mobileDisplayModeDetailed => '詳細';

  @override
  String get mobileDoYouAcceptChallenge => '你要接受挑戰嗎？';

  @override
  String get mobileDownloadMyGames => '下載棋局';

  @override
  String get mobileFeedbackButton => '問題反饋';

  @override
  String get mobileFilters => '篩選條件';

  @override
  String get mobileFlipClock => '翻轉計時器';

  @override
  String mobileGoodDay(String param) {
    return '你好，$param';
  }

  @override
  String get mobileGoodDayWithoutName => '你好';

  @override
  String mobileGoodEvening(String param) {
    return '晚安，$param';
  }

  @override
  String get mobileGoodEveningWithoutName => '晚安';

  @override
  String get mobileGoodMoveButThereIsBetter => '好著，但有更好的選擇';

  @override
  String get mobileHello => '您好';

  @override
  String get mobileHomeTab => '首頁';

  @override
  String mobileIfAccountMatchesCodeSent(String param1, String param2) {
    return '如果帳號與 $param1 相符，系统已發送了 $param2 位驗證碼至該電子信箱。請檢查您的收件箱並在下方輸入該驗證碼。';
  }

  @override
  String get mobileInvalidOrExpiredLoginCode => '驗證碼無效或已過期。';

  @override
  String get mobileMoveOnRelease => '在手指鬆開時移動該棋子';

  @override
  String get mobileMustBeLoggedIn => '您必須登入才能查看此頁面。';

  @override
  String get mobileNbOfflinePuzzles => '離線謎題';

  @override
  String get mobileNewGame => '開始新局';

  @override
  String get mobileNextMistake => '下一個錯著';

  @override
  String get mobileNoSearchResults => '沒有任何搜尋結果';

  @override
  String get mobileNotFollowingAnyUser => '您尚未追蹤任何使用者。';

  @override
  String get mobileOkButton => '確認';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => '開局瀏覽器無法在離線狀態下使用。';

  @override
  String get mobileOrImportPgnFile => '或匯入 PGN 檔案';

  @override
  String get mobileOverTheBoard => '實體對弈';

  @override
  String get mobilePasteFromClipboard => '從剪貼簿貼上';

  @override
  String get mobilePerfShortAntichess => '棄子棋';

  @override
  String get mobilePerfShortAtomic => '原子棋';

  @override
  String get mobilePerfShortBlitz => '超快棋';

  @override
  String get mobilePerfShortBullet => '子彈棋';

  @override
  String get mobilePerfShortChess960 => 'Chess 960';

  @override
  String get mobilePerfShortClassical => '慢棋';

  @override
  String get mobilePerfShortCorrespondence => '通訊棋。';

  @override
  String get mobilePerfShortCrazyhouse => 'Crazy';

  @override
  String get mobilePerfShortFromPosition => '自訂局面。';

  @override
  String get mobilePerfShortHorde => '部落棋';

  @override
  String get mobilePerfShortKingOfTheHill => '山丘之王';

  @override
  String get mobilePerfShortPuzzle => '謎題';

  @override
  String get mobilePerfShortRacingKings => '競速棋';

  @override
  String get mobilePerfShortRapid => '快棋';

  @override
  String get mobilePerfShortThreeCheck => '三次將軍';

  @override
  String get mobilePerfShortUltraBullet => '超子彈棋';

  @override
  String get mobilePgnCopied => '已複製 PGN。';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return '名稱包含「$param」的玩家';
  }

  @override
  String get mobilePositionLeft => '靠左';

  @override
  String get mobilePositionRight => '靠右';

  @override
  String get mobilePracticeMode => '練習模式';

  @override
  String get mobilePrefMagnifyDraggedPiece => '放大被拖曳的棋子';

  @override
  String get mobilePreviousPage => '上一頁';

  @override
  String get mobilePuzzleStormConfirmEndRun => '是否中斷？';

  @override
  String get mobilePuzzleStormFilterNothingToShow => '無內容可顯示，請更改篩選條件';

  @override
  String get mobilePuzzleStormNothingToShow => '無內容可顯示。請遊玩幾場 Puzzle Storm 。';

  @override
  String get mobilePuzzleStormSubtitle => '在 3 分鐘內盡可能解開最多的謎題。';

  @override
  String get mobilePuzzleThemesSubtitle => '從您偏好的開局開始挑戰謎題，或選擇特定主題。';

  @override
  String get mobilePuzzlesTab => '謎題';

  @override
  String get mobileRateThisApp => '為此應用程式評分';

  @override
  String get mobileRecentSearches => '搜尋紀錄';

  @override
  String get mobileRemoveBookmark => '移除書籤';

  @override
  String get mobileSelectAStudy => '選擇研究';

  @override
  String get mobileSendMeACode => '發送驗證碼';

  @override
  String get mobileServerAnalysis => '伺服器分析';

  @override
  String get mobileSettingsClockPosition => '棋鐘位置';

  @override
  String get mobileSettingsCustomBackgroundPresets => '預設集';

  @override
  String get mobileSettingsDraggedPieceTarget => '拖曳目標';

  @override
  String get mobileSettingsDraggedTargetCircle => '圓形';

  @override
  String get mobileSettingsDraggedTargetSquare => '方形';

  @override
  String get mobileSettingsHomeWidgets => '首頁配置';

  @override
  String get mobileSettingsImmersiveMode => '沉浸模式';

  @override
  String get mobileSettingsImmersiveModeSubtitle => '對弈時隱藏系統介面。若您會被螢幕邊緣的系統導覽手勢干擾，請使用此功能。將會應用到遊戲和謎題界面中。';

  @override
  String get mobileSettingsMaterialDifferenceCapturedPieces => '吃子';

  @override
  String get mobileSettingsPickAnImage => '選擇圖片';

  @override
  String get mobileSettingsPickAnImageBlur => '模糊圖片';

  @override
  String get mobileSettingsPickAnImageHelp => '自訂背景僅在深色模式下運作，建議使用深色圖片。';

  @override
  String get mobileSettingsPickAnImageHideBoard => '隱藏棋盤';

  @override
  String get mobileSettingsPickAnImageShowBoard => '顯示棋盤';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '滑動以顯示其他背景';

  @override
  String get mobileSettingsPieceShiftMethodEither => '點擊或拖曳';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '點擊方格';

  @override
  String get mobileSettingsShapeDrawing => '繪製標記';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '用雙指繪製標記：將一指按住空格，再用另一指拖曳繪製。';

  @override
  String get mobileSettingsShowBorder => '顯示邊框';

  @override
  String get mobileSettingsTouchFeedback => '震動回饋';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '啟用後，移動棋子或吃子時裝置會短暫震動。';

  @override
  String get mobileShare => '分享';

  @override
  String get mobileShareGamePGN => '分享 PGN';

  @override
  String get mobileShareGameURL => '分享對局網址';

  @override
  String get mobileSharePositionAsFEN => '以 FEN 分享棋局位置';

  @override
  String get mobileSharePuzzle => '分享這個謎題';

  @override
  String get mobileShowComments => '顯示留言';

  @override
  String get mobileShowResult => '顯示結果';

  @override
  String get mobileSomethingWentWrong => '發生了一些問題。';

  @override
  String get mobileStopShowingThreat => '停止顯示威脅';

  @override
  String get mobileSystemColors => '系統顏色';

  @override
  String get mobileTheme => '佈景主題';

  @override
  String get mobileTournamentCompleted => '已結束';

  @override
  String get mobileTournamentJumpToMyPage => '跳轉至我的頁面';

  @override
  String mobileUnsupportedVariant(String param) {
    return '此版本不支援變體 $param。';
  }

  @override
  String get mobileViewGame => '查看對局';

  @override
  String get mobileWaitingForOpponentToJoin => '正在等待對手加入...';

  @override
  String get mobileWatchTab => '觀戰';

  @override
  String get activityActivity => '活動';

  @override
  String get activityHostedALiveStream => '主持一個現場直播';

  @override
  String activityRankedInSwissTournament(String param1, String param2) {
    return '在$param2中排名 $param1';
  }

  @override
  String get activitySignedUp => '在 lichess.org 中註冊';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以 $param2 身分贊助 lichess.org $count 個月',
    );
    return '$_temp0';
  }

  @override
  String activityPracticedNbPositions(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $param2 練習了 $count 個棋局',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解決了 $count 個戰術題目',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了 $count 場$param2類型的棋局',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在「$param2」發表了 $count 則訊息',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了 $count 步',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 場通訊棋局中',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了 $count 場通信棋局',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbVariantGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了 $count $param2 場通信棋局',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '開始追蹤 $count 個玩家',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '增加了 $count 個追蹤者',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '主持了$count場車輪戰',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入了$count場車輪戰',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '創造了$count個新的研究',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了$count場錦標賽',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param2, String param3, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$param4錦標賽中下了$param3盤棋局，排名第$count(前$param2%)',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbSwissTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '參與過 $count 場瑞士制錦標賽',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入 $count 團隊',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => '競技場';

  @override
  String get arenaArenaTournaments => '錦標賽';

  @override
  String get arenaIsItRated => '這一局棋會被評分嗎？';

  @override
  String get arenaWillBeNotified => '您將會在錦標賽開始時收到通知，所以您可以放心的在錦標賽開始前下其他的棋局。';

  @override
  String get arenaIsRated => '這場錦標賽將會評分，並且影響到您的評分。';

  @override
  String get arenaIsNotRated => '這場錦標賽不會評分，並且它不會影響到您的評分。';

  @override
  String get arenaSomeRated => '一些錦標賽將會評分，並且影響到您的評分。';

  @override
  String get arenaHowAreScoresCalculated => '分數是如何計算的？';

  @override
  String get arenaHowAreScoresCalculatedAnswer => '贏家將會得到2積分，平局1積分，輸家0分。\n如果您連續贏了2場以上的棋局，您將會開始以火焰符號標示的連勝次數。\n在連勝後您將會收到兩倍的積分直到輸棋。\n換句話說：贏得 4 積分，平局得 2 積分，但是輸家依舊沒有積分。\n\n例如：連贏兩場加上一局平局，您將會得到 2 + 2 + ( 2 x 1 ) = 6 積分';

  @override
  String get arenaBerserk => '狂暴選項';

  @override
  String get arenaBerserkAnswer => '狂暴模式若開啟，玩家時間將會砍半，不過在獲勝時將會多 1 積分\n\n在狂暴模式下，加時制將會被停用（1+2 是一個例外，它將會改為 1+0）。\n\n狂暴模式將不會被允許在零初始時間模式時開啟（例如：0+1，0+2）。\n\n狂暴模式只會在您下了 7 步棋以上才會得到加成分數。';

  @override
  String get arenaHowIsTheWinnerDecided => '贏家是怎麼決定的？';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => '在錦標賽中獲得最多積分的人將獲勝，當兩位(或以上)玩家擁有相同積分時，這場錦標賽將會被視為平手';

  @override
  String get arenaHowDoesPairingWorkAnswer => '在錦標賽開始時，系統將會以您的模式評分為基礎分配對手。\n在您完成了第一場棋局後，系統將會分配與您排名相近的玩家作為對手，這會需要一點時間做分配。\n迅速完成棋局並獲勝就可以得到更多積分。';

  @override
  String get arenaHowDoesItEnd => '錦標賽何時會結束？';

  @override
  String get arenaHowDoesItEndAnswer => '每場錦標賽都會有一個倒數計時器，當它歸零時，錦標賽的排名就會固定，排名將會被顯示。如果有比賽在錦標賽結束後還沒完成，您還是得完成它，但是積分將不會被算進錦標賽的積分裡。';

  @override
  String get arenaOtherRules => '其他重要的規則';

  @override
  String get arenaThereIsACountdown => '在您開始您的第一步棋前將會有一個倒數計時器，在倒數結束前如果沒有下出您的第一步，您的對手將會直接獲勝';

  @override
  String get arenaThisIsPrivate => '這是一個私人的錦標賽';

  @override
  String arenaShareUrl(String param) {
    return '分享這個網址讓其他人加入這場錦標賽：$param';
  }

  @override
  String arenaDrawStreakStandard(String param) {
    return '連和場數：當棋手在競技場中連續和棋時，只有第一次和棋或者超過 $param 步的和局才會計分。 連和場數只能被勝利打破，不會被輸棋或和棋打破。';
  }

  @override
  String get arenaDrawStreakVariants => '計分的和局的最小步數由不同的變體而變化。 下面的表格列出了每個變體的閥值。';

  @override
  String get arenaVariant => '變體';

  @override
  String get arenaMinimumGameLength => '最少對局步數';

  @override
  String get arenaHistory => '先前的重要錦標賽';

  @override
  String get arenaNewTeamBattle => '新團隊戰';

  @override
  String get arenaCustomStartDate => '自定義開始日期';

  @override
  String get arenaCustomStartDateHelp => '在您的當地時區，這將會覆蓋在 \"比賽準備時間\" 選項';

  @override
  String get arenaAllowBerserk => '允許啟用狂暴模式';

  @override
  String get arenaAllowBerserkHelp => '讓玩家將時間減半以獲得額外積分';

  @override
  String get arenaAllowChatHelp => '讓玩家在聊天室討論';

  @override
  String get arenaArenaStreaks => '競技場連勝';

  @override
  String get arenaArenaStreaksHelp => '2次勝利後，連勝將會取得4分，而不是2分。';

  @override
  String get arenaNoBerserkAllowed => '禁止「神速」模式';

  @override
  String get arenaNoArenaStreaks => '無競技場連勝';

  @override
  String get arenaAveragePerformance => '平均表現';

  @override
  String get arenaAverageScore => '平均分數';

  @override
  String get arenaMyTournaments => '我的錦標賽';

  @override
  String get arenaEditTournament => '編輯錦標賽';

  @override
  String get arenaEditTeamBattle => '編輯團隊比賽';

  @override
  String get arenaPickYourTeam => '選擇隊伍';

  @override
  String get arenaWhichTeamWillYouRepresentInThisBattle => '你會為哪一個隊伍代表比賽？';

  @override
  String get arenaYouMustJoinOneOfTheseTeamsToParticipate => '你必須參加某個隊伍以比賽！';

  @override
  String get arenaCreated => '已建立';

  @override
  String get arenaRecentlyPlayed => '最近玩過';

  @override
  String get arenaBestResults => '最佳紀錄';

  @override
  String get arenaTournamentStats => '錦標賽得分';

  @override
  String get arenaMedians => '中位數';

  @override
  String arenaAllAveragesAreX(String param) {
    return '所有平均為$param。';
  }

  @override
  String get arenaTotal => '總計';

  @override
  String get arenaPointsAvg => '平均分數';

  @override
  String get arenaPointsSum => '總計分數';

  @override
  String get arenaRankAvg => '平均等地';

  @override
  String get arenaTournamentWinners => '錦標賽贏家';

  @override
  String get arenaTournamentShields => '錦標賽徽章';

  @override
  String get arenaOnlyTitled => '僅限頭銜玩家';

  @override
  String get arenaOnlyTitledHelp => '需要官方頭銜才能加入比賽';

  @override
  String get arenaTournamentPairingsAreNowClosed => '此錦標賽的對手配對已結束。';

  @override
  String get arenaBerserkRate => '快棋率';

  @override
  String arenaDrawingWithinNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count步內平局的棋局將不會得到積分',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看所有 $count 團隊',
    );
    return '$_temp0';
  }

  @override
  String get broadcastBroadcasts => '比賽直播';

  @override
  String get broadcastMyBroadcasts => '我的直播';

  @override
  String get broadcastLiveBroadcasts => '錦標賽直播';

  @override
  String get broadcastBroadcastCalendar => '直播時程表';

  @override
  String get broadcastNewBroadcast => '新的現場直播';

  @override
  String get broadcastSubscribedBroadcasts => '已訂閱的直播';

  @override
  String get broadcastAboutBroadcasts => '關於直播';

  @override
  String get broadcastHowToUseLichessBroadcasts => '如何使用 Lichess 比賽直播';

  @override
  String get broadcastTheNewRoundHelp => '新的一局會有跟上一局相同的成員與貢獻者';

  @override
  String get broadcastAddRound => '新增回合';

  @override
  String get broadcastOngoing => '進行中';

  @override
  String get broadcastUpcoming => '即將舉行';

  @override
  String get broadcastRoundName => '回合名稱';

  @override
  String get broadcastTournamentName => '錦標賽名稱';

  @override
  String get broadcastTournamentDescription => '簡短比賽說明';

  @override
  String get broadcastFullDescription => '完整比賽說明';

  @override
  String broadcastFullDescriptionHelp(String param1, String param2) {
    return '直播內容的詳細描述 。可以利用 $param1。字數限於$param2個字。';
  }

  @override
  String get broadcastSourceSingleUrl => 'PGN 來源網址';

  @override
  String get broadcastSourceUrlHelp => 'Lichess 將以該網址更新PGN數據，網址必須公開';

  @override
  String get broadcastSourceGameIds => '最多 64 個以空格分開的 Lichess 棋局序號。';

  @override
  String broadcastStartDateTimeZone(String param) {
    return '當地時區的錦標賽起始日期：$param';
  }

  @override
  String get broadcastStartDateHelp => '可選，如果知道比賽開始時間';

  @override
  String get broadcastCurrentGameUrl => '目前棋局連結';

  @override
  String get broadcastDownloadAllRounds => '下載所有棋局';

  @override
  String get broadcastResetRound => '重設此回合';

  @override
  String get broadcastDeleteRound => '刪除此回合';

  @override
  String get broadcastDeleteAllGamesOfThisRound => '刪除所有此輪的棋局。直播來源必須是開啟的以成功重新建立棋局。';

  @override
  String get broadcastEditRoundStudy => '編輯此輪研究';

  @override
  String get broadcastDeleteTournament => '刪除此錦標賽';

  @override
  String get broadcastShowScores => '根據比賽結果顯示玩家分數';

  @override
  String get broadcastReplacePlayerTags => '取代玩家名字、評級、以及頭銜（選填）';

  @override
  String get broadcastFideFederations => 'FIDE 國別';

  @override
  String get broadcastTop10Rating => '前 10 名平均評級';

  @override
  String get broadcastFidePlayers => 'FIDE 玩家';

  @override
  String get broadcastFidePlayerNotFound => '找不到 FIDE 玩家';

  @override
  String get broadcastFideProfile => 'FIDE 序號';

  @override
  String get broadcastFederation => '國籍';

  @override
  String get broadcastUnrated => '未評級';

  @override
  String get broadcastRecentTournaments => '最近錦標賽';

  @override
  String get broadcastOpenLichess => '在 lichess 中開啟';

  @override
  String get broadcastTeams => '團隊';

  @override
  String get broadcastBoards => '棋局';

  @override
  String get broadcastOverview => '概覽';

  @override
  String get broadcastSubscribeTitle => '訂閱以在每輪開始時獲得通知。您可以在帳戶設定中切換直播的鈴聲或推播通知。';

  @override
  String get broadcastUploadImage => '上傳錦標賽圖片';

  @override
  String get broadcastNoBoardsYet => '尚無棋局。這些棋局將在對局上傳後顯示。';

  @override
  String broadcastBoardsCanBeLoaded(String param) {
    return '棋盤能夠以輸入源投放或是利用$param';
  }

  @override
  String broadcastStartsAfter(String param) {
    return '於$param開始';
  }

  @override
  String get broadcastStartVerySoon => '直播即將開始。';

  @override
  String get broadcastNotYetStarted => '直播尚未開始。';

  @override
  String get broadcastOfficialWebsite => '官網';

  @override
  String get broadcastOfficialStandings => '官方排名';

  @override
  String broadcastIframeHelp(String param) {
    return '更多選項在$param';
  }

  @override
  String get broadcastWebmastersPage => '網頁管理員頁面';

  @override
  String get broadcastEmbedThisBroadcast => '將此直播嵌入您的網站';

  @override
  String get broadcastRatingDiff => '評級差異';

  @override
  String get broadcastGamesThisTournament => '此比賽的對局';

  @override
  String get broadcastScore => '分數';

  @override
  String get broadcastAllTeams => '所有團隊';

  @override
  String get broadcastTournamentFormat => '錦標賽格式';

  @override
  String get broadcastTournamentLocation => '錦標賽地點';

  @override
  String get broadcastTopPlayers => '頂尖玩家';

  @override
  String get broadcastTimezone => '時區';

  @override
  String get broadcastFideRatingCategory => 'FIDE 評級類別';

  @override
  String get broadcastOptionalDetails => '其他細節';

  @override
  String get broadcastPastBroadcasts => '直播紀錄';

  @override
  String get broadcastAllBroadcastsByMonth => '以月份顯示所有直播';

  @override
  String get broadcastBackToLiveMove => '返回及時走法';

  @override
  String get broadcastSinceHideResults => '由於您選擇隱藏結果，所有預覽棋盤都是空的，以避免劇透。';

  @override
  String get broadcastLiveboard => '實時棋局';

  @override
  String broadcastNbBroadcasts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個直播',
    );
    return '$_temp0';
  }

  @override
  String broadcastNbViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位觀眾',
    );
    return '$_temp0';
  }

  @override
  String challengeChallengesX(String param1) {
    return '挑戰: $param1';
  }

  @override
  String get challengeChallengeToPlay => '邀請對弈';

  @override
  String get challengeChallengeDeclined => '對弈邀請已拒絕';

  @override
  String get challengeChallengeAccepted => '對弈邀請已接受';

  @override
  String get challengeChallengeCanceled => '對弈邀請已撤銷';

  @override
  String get challengeRegisterToSendChallenges => '請登入以向其他人發出對弈邀請';

  @override
  String challengeYouCannotChallengeX(String param) {
    return '你無法向$param發出對弈邀請';
  }

  @override
  String challengeXDoesNotAcceptChallenges(String param) {
    return '$param沒有接受對弈邀請';
  }

  @override
  String challengeYourXRatingIsTooFarFromY(String param1, String param2) {
    return '您的$param1積分與$param2相差太多';
  }

  @override
  String challengeCannotChallengeDueToProvisionalXRating(String param) {
    return '由於您的$param積分不夠穩定，無法發出挑戰。';
  }

  @override
  String challengeXOnlyAcceptsChallengesFromFriends(String param) {
    return '$param只接受好友的對弈邀請';
  }

  @override
  String get challengeDeclineGeneric => '我目前不接受對弈';

  @override
  String get challengeDeclineLater => '我現在不接受對弈，請晚點再詢問';

  @override
  String get challengeDeclineTooFast => '這個時間控制對我來說太快了，請用慢一點的遊戲再次挑戰。';

  @override
  String get challengeDeclineTooSlow => '這個時間控制對我來說太慢了，請用快一點的遊戲再次挑戰。';

  @override
  String get challengeDeclineTimeControl => '我不接受這個挑戰的時間控制。';

  @override
  String get challengeDeclineRated => '請向我發送積分對弈。';

  @override
  String get challengeDeclineCasual => '請向我發送休閒對弈。';

  @override
  String get challengeDeclineStandard => '我不接受變體對弈。';

  @override
  String get challengeDeclineVariant => '我現在不想玩這個變體。';

  @override
  String get challengeDeclineNoBot => '我不接受機器人的對弈。';

  @override
  String get challengeDeclineOnlyBot => '我目前只接受機器人的對弈。';

  @override
  String get challengeInviteLichessUser => '或邀請一位 Lichess 用户：';

  @override
  String get coachLichessCoaches => 'Lichess 的教練們';

  @override
  String get coachLocation => '所在地';

  @override
  String get coachLanguages => '語言';

  @override
  String get coachRating => '評分';

  @override
  String get coachHourlyRate => '每小時費用：';

  @override
  String get coachAvailability => '忙碌狀態';

  @override
  String get coachAccepting => '接受學生';

  @override
  String get coachNotAccepting => '目前不接受新學生';

  @override
  String get coachSendPM => '發送私人訊息';

  @override
  String get coachAboutMe => '關於我';

  @override
  String get coachPlayingExperience => '奕棋經驗';

  @override
  String get coachTeachingExperience => '教學經驗';

  @override
  String get coachOtherExperiences => '其他經驗';

  @override
  String get coachBestSkills => '最佳技能';

  @override
  String get coachTeachingMethod => '教學方法';

  @override
  String get coachPublicStudies => '公開研究';

  @override
  String get coachYoutubeVideos => '在 Youtube 上的影片';

  @override
  String get coachAllCountries => '所有國家和地區';

  @override
  String get coachLichessRating => 'Lichess 評分';

  @override
  String get contactContact => '聯繫我們';

  @override
  String get contactContactLichess => '聯繫 Lichess';

  @override
  String get coordinatesCoordinates => '坐標';

  @override
  String get coordinatesCoordinateTraining => '坐標訓練';

  @override
  String coordinatesAverageScoreAsWhiteX(String param) {
    return '白方平均分數： $param';
  }

  @override
  String coordinatesAverageScoreAsBlackX(String param) {
    return '黑方平均分數： $param';
  }

  @override
  String get coordinatesKnowingTheChessBoard => '能知道棋盤上格子的坐標是一個很重要的技巧，因為：';

  @override
  String get coordinatesMostChessCourses => '大多數的西洋棋課程都會大量使用代數記譜法。';

  @override
  String get coordinatesTalkToYourChessFriends => '更容易與棋友討論，因為你們都知道「西洋棋的共同語言」。';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => '如果能夠快速辨認坐標，便可以更有效地分析一場棋局。';

  @override
  String get coordinatesACoordinateAppears => '棋盤上將出現坐標，您必須點擊對應的格子。';

  @override
  String get coordinatesASquareIsHighlightedExplanation => '輸入亮起來的格子的坐標（例如「e4」）。';

  @override
  String get coordinatesYouHaveThirtySeconds => '30秒內配對越多正確的格子越好！';

  @override
  String get coordinatesGoAsLongAsYouWant => '沒有時間限制，盡情練習吧！';

  @override
  String get coordinatesShowCoordinates => '顯示坐標';

  @override
  String get coordinatesShowCoordsOnAllSquares => '每一格皆顯示坐標';

  @override
  String get coordinatesShowPieces => '顯示棋子';

  @override
  String get coordinatesStartTraining => '開始訓練';

  @override
  String get coordinatesFindSquare => '尋找格子';

  @override
  String get coordinatesNameSquare => '說出格子的名字';

  @override
  String get coordinatesPracticeOnlySomeFilesAndRanks => '只練習部分列與行';

  @override
  String get learnLearnChess => '學棋';

  @override
  String get learnByPlaying => '邊學邊玩！';

  @override
  String learnProgressX(String param) {
    return '進度：$param';
  }

  @override
  String get learnResetMyProgress => '重設我的進度';

  @override
  String get learnYouWillLoseAllYourProgress => '您的進度將會被清空！';

  @override
  String get learnPlay => '玩！';

  @override
  String get learnChessPieces => '棋子';

  @override
  String get learnTheRook => '城堡';

  @override
  String get learnItMovesInStraightLines => '它以直線移動';

  @override
  String get learnRookIntro => '城堡是一個強大的棋子，你準備好來指揮它了嗎？';

  @override
  String get learnRookGoal => '點擊城堡\n將它移動到星星的位置';

  @override
  String get learnGrabAllTheStars => '吃掉所有的星星！';

  @override
  String get learnTheFewerMoves => '移動的步數越少，\n贏得的點數越多！';

  @override
  String get learnUseTwoRooks => '使用兩個城堡\n來加快速度！';

  @override
  String get learnRookComplete => '恭喜！你已經懂得如何使用城堡了。';

  @override
  String get learnTheBishop => '主教';

  @override
  String get learnItMovesDiagonally => '它以斜線移動';

  @override
  String get learnBishopIntro => '接下來我們來學如何控制主教的移動。';

  @override
  String get learnYouNeedBothBishops => '一個淺色主教，\n一個深色主教，\n你全都要！';

  @override
  String get learnBishopComplete => '恭喜！你現在知道如何掌握你的主教了。';

  @override
  String get learnTheQueen => '后';

  @override
  String get learnQueenCombinesRookAndBishop => '皇后 = 城堡 +主教';

  @override
  String get learnQueenIntro => '最強大的棋子 皇后登場！';

  @override
  String get learnQueenComplete => '恭喜！皇后對你來說已經毫無秘密可言了。';

  @override
  String get learnTheKing => '國王';

  @override
  String get learnTheMostImportantPiece => '最重要的棋子';

  @override
  String get learnKingIntro => '你就是國王。你若戰死沙場，就輸了這一盤棋。';

  @override
  String get learnTheKingIsSlow => '國王很慢，不是普通的慢。';

  @override
  String get learnLastOne => '最後一步!';

  @override
  String get learnKingComplete => '現在連國王都要聽令於你了！';

  @override
  String get learnTheKnight => '騎士';

  @override
  String get learnItMovesInAnLShape => '它以日字形方式移動';

  @override
  String get learnKnightIntro => '給你一個小挑戰，騎士是一個… 比較特別的棋子。';

  @override
  String get learnKnightsHaveAFancyWay => '騎士可以用華麗的方式跳來跳去！';

  @override
  String get learnKnightsCanJumpOverObstacles => '騎士可以跳過障礙物！\n逃跑並征服那些星星！';

  @override
  String get learnKnightComplete => '恭喜！你現在已經精通了騎士的用法。';

  @override
  String get learnThePawn => '士兵';

  @override
  String get learnItMovesForwardOnly => '它只能向前移動';

  @override
  String get learnPawnIntro => '士兵也許弱小，但它們的潛能比你想的高得多。';

  @override
  String get learnPawnsMoveOneSquareOnly => '士兵一次只能動一格。\n但當它們抵達棋盤的另一側，它們可以變成更強大的棋子！';

  @override
  String get learnMostOfTheTimePromotingToAQueenIsBest => '大多數的情況，升變成皇后是最好的選擇。\n但偶爾升變成騎士是個更棒的主意！';

  @override
  String get learnPawnsMoveForward => '士兵直走，\n斜著吃棋！';

  @override
  String get learnCaptureThenPromote => '吃棋，然後升變！';

  @override
  String get learnUseAllThePawns => '使用你全部的士兵！\n不需要升變。';

  @override
  String get learnAPawnOnTheSecondRank => '在第二排的士兵可以一次動兩格！';

  @override
  String get learnGrabAllTheStarsNoNeedToPromote => '取得全部的星星！\n不需要升變。';

  @override
  String get learnPawnComplete => '恭喜！士兵對你來說已經毫無秘密可言了。';

  @override
  String get learnPawnPromotion => '士兵的升變';

  @override
  String get learnYourPawnReachedTheEndOfTheBoard => '你的士兵走到了棋盤的最底端！';

  @override
  String get learnItNowPromotesToAStrongerPiece => '它將升級為更強大的棋子。';

  @override
  String get learnSelectThePieceYouWant => '選擇您要的棋子。';

  @override
  String get learnFundamentals => '基礎';

  @override
  String get learnCapture => '吃子';

  @override
  String get learnTakeTheEnemyPieces => '吃掉敵方的棋子';

  @override
  String get learnCaptureIntro => '找出對手毫無防禦的棋子，並將它吃掉！';

  @override
  String get learnTakeTheBlackPieces => '吃掉黑棋！';

  @override
  String get learnTakeTheBlackPiecesAndDontLoseYours => '吃掉黑棋！\n然後不要失去你自己的棋子。';

  @override
  String get learnCaptureComplete => '恭喜！你現在懂得使用各種棋子了！';

  @override
  String get learnProtection => '保護';

  @override
  String get learnKeepYourPiecesSafe => '保護您的棋';

  @override
  String get learnProtectionIntro => '找出被對手攻擊的棋子，並保護它們！';

  @override
  String get learnProtectionComplete => '恭喜！沒被吃掉棋子相當於賺了一個棋子！';

  @override
  String get learnEscape => '你受到攻擊了！\n逃離這個威脅！';

  @override
  String get learnNoEscape => '你逃不掉了！\n但你可以防禦！';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => '別讓對手吃掉\n任何未受保護的棋子！';

  @override
  String get learnCombat => '攻防';

  @override
  String get learnCaptureAndDefendPieces => '吃子與防禦';

  @override
  String get learnCombatIntro => '優秀的戰士會知道如何同時攻擊和防禦！';

  @override
  String get learnCombatComplete => '恭喜！你現在懂得使用棋子戰鬥了！';

  @override
  String get learnCheckInOne => '一步將';

  @override
  String get learnAttackTheOpponentsKing => '攻擊敵王';

  @override
  String get learnCheckInOneIntro => '攻擊對手的國王來將軍對方，對手一定要應將！';

  @override
  String get learnCheckInOneGoal => '只用一步來攻擊對手的國王！';

  @override
  String get learnCheckInOneComplete => '恭喜！你將軍了你的對手，迫使對手應將！';

  @override
  String get learnOutOfCheck => '應將';

  @override
  String get learnDefendYourKing => '保護您的國王';

  @override
  String get learnOutOfCheckIntro => '你被將軍了！你必須逃跑或是防禦。';

  @override
  String get learnEscapeWithTheKing => '讓你的國王逃跑！';

  @override
  String get learnTheKingCannotEscapeButBlock => '國王逃不掉了，但你可以阻擋攻擊！';

  @override
  String get learnYouCanGetOutOfCheckByTaking => '你可以藉由吃掉攻擊的棋子來應將。';

  @override
  String get learnThisKnightIsCheckingThroughYourDefenses => '騎士越過了你的防線來將你軍了！';

  @override
  String get learnEscapeOrBlock => '讓國王逃跑，或是阻擋攻擊！';

  @override
  String get learnOutOfCheckComplete => '恭喜！你的國王永遠不會被吃掉，但請確保你不會被將軍！';

  @override
  String get learnMateInOne => '一步將死';

  @override
  String get learnDefeatTheOpponentsKing => '攻擊敵方的國王';

  @override
  String get learnMateInOneIntro => '如果你的對手無法應將，這局勝利將由你拿下。';

  @override
  String get learnAttackYourOpponentsKing => '用一種對手不能防禦的方式攻擊對手！';

  @override
  String get learnMateInOneComplete => '恭喜！這就是你贏得棋局的方式！';

  @override
  String get learnIntermediate => '中級';

  @override
  String get learnBoardSetup => '開局擺設';

  @override
  String get learnHowTheGameStarts => '如何準備一場棋局';

  @override
  String get learnBoardSetupIntro => '兩方對峙，準備開戰。';

  @override
  String get learnThisIsTheInitialPosition => '這就是每一盤國際象棋開局的擺法！\n請任意走一步棋來繼續。';

  @override
  String get learnFirstPlaceTheRooks => '首先來擺城堡！\n它們待在角落。';

  @override
  String get learnThenPlaceTheKnights => '接下來是騎士！\n它們在城堡旁邊。';

  @override
  String get learnPlaceTheBishops => '換主教了！\n它們在騎士旁邊。';

  @override
  String get learnPlaceTheQueen => '再來是皇后！\n它在跟它相同顏色的格子上。';

  @override
  String get learnPlaceTheKing => '再來是國王了！\n就在皇后旁邊。';

  @override
  String get learnPawnsFormTheFrontLine => '士兵在最前線。\n請任意走一步棋來繼續。';

  @override
  String get learnBoardSetupComplete => '恭喜！你已經知道該如何準備一場國際象棋了。';

  @override
  String get learnCastling => '王車易位';

  @override
  String get learnEnPassant => '吃過路兵';

  @override
  String get learnTheSpecialKingMove => '國王特殊移動';

  @override
  String get learnCastlingIntro => '讓國王被安全的保護著，並讓城堡加入戰場。';

  @override
  String get learnCastleKingSide => '移動國王兩格來進行短易位。';

  @override
  String get learnCastleQueenSide => '移動國王兩格來進行長易位。';

  @override
  String get learnTheKnightIsInTheWay => '騎士擋住路了！移動它，然後進行短易位。';

  @override
  String get learnCastleKingSideMovePiecesFirst => '進行短易位！但你要先把擋住路的棋子移開。';

  @override
  String get learnCastleQueenSideMovePiecesFirst => '進行長易位！但你還是要先把擋住路的棋子移開。';

  @override
  String get learnYouCannotCastleIfMoved => '如果你的國王或是城堡移動過，你就不能進行王車易位。';

  @override
  String get learnYouCannotCastleIfAttacked => '如果你的國王被攻擊你就不能進行王車易位，先應將再進行王車易位！';

  @override
  String get learnFindAWayToCastleKingSide => '找出可以進行短易位的方式！';

  @override
  String get learnFindAWayToCastleQueenSide => '找出可以進行長易位的方式！';

  @override
  String get learnCastlingComplete => '恭喜！大多數的時候，你應該都要進行王車易位。';

  @override
  String get learnTheSpecialPawnMove => '士兵的特殊走法';

  @override
  String get learnEnPassantIntro => '如果對手的士兵走了兩格，你可以吃掉它，就像它只走了一格一樣。';

  @override
  String get learnBlackJustMovedThePawnByTwoSquares => '黑方的士兵剛剛走了兩格！請吃過路兵。';

  @override
  String get learnEnPassantOnlyWorksImmediately => '只有在對手移動了士兵的下一步可以吃過路兵。';

  @override
  String get learnEnPassantOnlyWorksOnFifthRank => '你的士兵必須在第五行才可以吃過路兵，';

  @override
  String get learnTakeAllThePawnsEnPassant => '以吃過路兵的方式拿下對手全部的士兵！';

  @override
  String get learnEnPassantComplete => '恭喜！你現在知道怎麼吃過路兵了。';

  @override
  String get learnStalemate => '逼和';

  @override
  String get learnTheGameIsADraw => '這是一場平局';

  @override
  String get learnStalemateIntro => '當一個人沒有被將軍，但沒有任何一步棋合法，這就是逼和。沒人贏也沒人輸。';

  @override
  String get learnStalemateGoal => '使黑方逼和：\n黑方沒有棋步合法並且沒有被將軍。';

  @override
  String get learnStalemateComplete => '恭喜！逼和比你被將死好！';

  @override
  String get learnAdvanced => '高級';

  @override
  String get learnPieceValue => '棋子的價值';

  @override
  String get learnEvaluatePieceStrength => '對棋子的價值進行評估';

  @override
  String get learnPieceValueIntro => '移動能力越強的價值越高！\n皇后 = 9\n城堡 = 5\n主教 = 3\n騎士 = 3\n士兵 = 1\n國王無價！你失去國王就輸了棋局。';

  @override
  String get learnQueenOverBishop => '吃掉價值高的棋子！\n皇后　>　主教';

  @override
  String get learnPieceValueExchange => '吃掉對手價值最高的棋子！\n不要拿價值高的棋子去換價值低的棋子';

  @override
  String get learnPieceValueLegal => '吃掉對手價值最高的棋子！\n要確定自己的走棋沒有違反規則';

  @override
  String get learnTakeThePieceWithTheHighestValue => '吃掉價值高的棋子！';

  @override
  String get learnPieceValueComplete => '恭喜！你知道各棋子的價值了！\n皇后 = 9\n城堡 = 5\n主教 = 3\n騎士 = 3\n士兵 = 1';

  @override
  String get learnCheckInTwo => '兩步將';

  @override
  String get learnTwoMovesToGiveCheck => '走兩步棋並將軍對方';

  @override
  String get learnCheckInTwoIntro => '找出可以兩步將軍對手的正確組合！';

  @override
  String get learnCheckInTwoGoal => '二步將軍敵方的王！';

  @override
  String get learnCheckInTwoComplete => '恭喜！你將軍了你的對手，迫使對手應將！';

  @override
  String get learnWhatNext => '下一步';

  @override
  String get learnYouKnowHowToPlayChess => '恭喜！你現在會玩國際象棋了！你想成為更出色的棋手嗎？';

  @override
  String get learnRegister => '註冊';

  @override
  String get learnGetAFreeLichessAccount => '獲得免費的 Lichess 賬戶';

  @override
  String get learnPractice => '練習';

  @override
  String get learnLearnCommonChessPositions => '學習常見的棋子局面';

  @override
  String get learnPuzzles => '謎題';

  @override
  String get learnExerciseYourTacticalSkills => '練習您的戰術';

  @override
  String get learnVideos => '影片';

  @override
  String get learnWatchInstructiveChessVideos => '觀看教學影片';

  @override
  String get learnPlayPeople => '與玩家對弈';

  @override
  String get learnOpponentsFromAroundTheWorld => '世界各地的對手';

  @override
  String get learnPlayMachine => '與電腦下棋';

  @override
  String get learnTestYourSkillsWithTheComputer => '用電腦挑戰你的技術';

  @override
  String get learnLetsGo => '讓我們開始吧!';

  @override
  String learnStageX(String param) {
    return '階段 $param';
  }

  @override
  String get learnAwesome => '真棒！';

  @override
  String get learnExcellent => '妙著!';

  @override
  String get learnGreatJob => '做得好！';

  @override
  String get learnPerfect => '完美!';

  @override
  String get learnOutstanding => '優秀！';

  @override
  String get learnWayToGo => '還不錯！';

  @override
  String get learnYesYesYes => '對！就是這樣！';

  @override
  String get learnYoureGoodAtThis => '你很有潛力！';

  @override
  String get learnNailedIt => '正確！';

  @override
  String get learnRightOn => '很不錯！';

  @override
  String learnStageXComplete(String param) {
    return '階段 $param 成功';
  }

  @override
  String get learnNext => '繼續';

  @override
  String learnNextX(String param) {
    return '接下來:$param';
  }

  @override
  String get learnBackToMenu => '回到選單';

  @override
  String get learnPuzzleFailed => '解題失敗！';

  @override
  String get learnRetry => '重試';

  @override
  String get patronDonate => '捐款';

  @override
  String get patronLichessPatron => 'Lichess 贊助者';

  @override
  String get patronBecomePatron => '成為 Lichess 贊助者';

  @override
  String perfStatPerfStats(String param) {
    return '$param戰績';
  }

  @override
  String get perfStatViewTheGames => '查看遊戲紀錄';

  @override
  String get perfStatProvisional => '臨時';

  @override
  String get perfStatNotEnoughRatedGames => '積分賽場次太少，無法計算準確積分。';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return '最近$param場棋局之積分變化：';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return '積分誤差: $param';
  }

  @override
  String perfStatRatingDeviationTooltip(String param1, String param2, String param3) {
    return '越低的數值代表積分越穩定。 數值高於$param1時的積分會被判定為浮動積分。\n要被列入排名之中，該數值需低於$param2(標準西洋棋) 或是$param3(西洋棋變體)。';
  }

  @override
  String get perfStatTotalGames => '總計棋局';

  @override
  String get perfStatRatedGames => '積分棋局';

  @override
  String get perfStatTournamentGames => '聯賽棋局';

  @override
  String get perfStatBerserkedGames => '狂暴模式棋局';

  @override
  String get perfStatTimeSpentPlaying => '奕棋時間';

  @override
  String get perfStatAverageOpponent => '對手平均積分';

  @override
  String get perfStatVictories => '勝場';

  @override
  String get perfStatDefeats => '敗場';

  @override
  String get perfStatDisconnections => '斷線場次';

  @override
  String get perfStatNotEnoughGames => '棋局數不夠多';

  @override
  String perfStatHighestRating(String param) {
    return '最高積分：$param';
  }

  @override
  String perfStatLowestRating(String param) {
    return '最低積分：$param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '從$param1到$param2';
  }

  @override
  String get perfStatWinningStreak => '連勝場數';

  @override
  String get perfStatLosingStreak => '連敗場數';

  @override
  String perfStatLongestStreak(String param) {
    return '最長紀錄：$param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return '目前記錄：$param';
  }

  @override
  String get perfStatBestRated => '積分賽勝場之最強對手';

  @override
  String get perfStatGamesInARow => '連續奕棋場數';

  @override
  String get perfStatLessThanOneHour => '兩場間距不到一小時';

  @override
  String get perfStatMaxTimePlaying => '最高奕棋時間';

  @override
  String get perfStatNow => '現在';

  @override
  String get practiceMakesPerfect => '精進你的棋藝';

  @override
  String get practiceSignUpToSaveYourProgress => '登入來儲存你的進度';

  @override
  String get practiceSecHeadCheckmates => '將殺';

  @override
  String get practiceSecHeadFundamentalTactics => '基本戰術';

  @override
  String get practiceSecHeadAdvancedTactics => '進階戰術';

  @override
  String get practiceSecHeadPawnEndgames => '兵殘局';

  @override
  String get practiceSecHeadRookEndgames => '城堡殘局';

  @override
  String get practiceStNamPieceCheckmatesI => '棋子將殺I';

  @override
  String get practiceStNamCheckmatePatternsI => '將殺模式I';

  @override
  String get practiceStNamCheckmatePatternsII => '將殺模式II';

  @override
  String get practiceStNamCheckmatePatternsIII => '將殺模式III';

  @override
  String get practiceStNamCheckmatePatternsIV => '將殺模式IV';

  @override
  String get practiceStNamPieceCheckmatesII => '棋子將殺II';

  @override
  String get practiceStNamKnightAndBishopMate => '騎士&主教將軍';

  @override
  String get practiceStNamThePin => '牽制';

  @override
  String get practiceStNamDoubleCheck => '雙重將軍';

  @override
  String get practiceStDesPinItToWinIt => '牽制到贏棋';

  @override
  String get preferencesPreferences => '偏好設定';

  @override
  String get preferencesDisplay => '顯示';

  @override
  String get preferencesPrivacy => '隱私';

  @override
  String get preferencesNotifications => '通知';

  @override
  String get preferencesPieceAnimation => '棋子動畫';

  @override
  String get preferencesMaterialDifference => '子力差距';

  @override
  String get preferencesBoardHighlights => '國王紅色亮光（最後一步與將軍）';

  @override
  String get preferencesPieceDestinations => '棋子目的地（有效走法與預先走棋）';

  @override
  String get preferencesBoardCoordinates => '棋盤座標（A-H, 1-8）';

  @override
  String get preferencesMoveListWhilePlaying => '遊戲進行時顯示棋譜';

  @override
  String get preferencesPgnPieceNotation => '棋譜記法';

  @override
  String get preferencesChessPieceSymbol => '棋子符號';

  @override
  String get preferencesPgnLetter => '字母 (K, Q, R, B, N)';

  @override
  String get preferencesZenMode => '專注模式';

  @override
  String get preferencesShowPlayerRatings => '顯示玩家等級分';

  @override
  String get preferencesShowFlairs => '顯示玩家身分';

  @override
  String get preferencesExplainShowPlayerRatings => '這允許隱藏本網站上的所有等級分，以輔助專心下棋。每局遊戲仍可以計算及改變等級分，這個設定只會影響到你是否看得到此分數。';

  @override
  String get preferencesDisplayBoardResizeHandle => '顯示盤面大小調整區塊';

  @override
  String get preferencesOnlyOnInitialPosition => '只在起始局面';

  @override
  String get preferencesInGameOnly => '只在遊戲中';

  @override
  String get preferencesExceptInGame => '僅適用於非評分局中';

  @override
  String get preferencesChessClock => '棋鐘';

  @override
  String get preferencesTenthsOfSeconds => '十分之一秒';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => '當剩餘時間小於10秒';

  @override
  String get preferencesHorizontalGreenProgressBars => '綠色橫進度條';

  @override
  String get preferencesSoundWhenTimeGetsCritical => '時間不足時聲音提醒';

  @override
  String get preferencesGiveMoreTime => '給對方更多時間';

  @override
  String get preferencesGameBehavior => '對局行為';

  @override
  String get preferencesHowDoYouMovePieces => '移動棋子方式？';

  @override
  String get preferencesClickTwoSquares => '點擊棋子及目標位置';

  @override
  String get preferencesDragPiece => '拖曳棋子';

  @override
  String get preferencesBothClicksAndDrag => '兩者都行';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => '預先走棋（在對手的回合走棋）';

  @override
  String get preferencesTakebacksWithOpponentApproval => '悔棋（經過對手同意）';

  @override
  String get preferencesInCasualGamesOnly => '僅限非正式遊戲';

  @override
  String get preferencesPromoteToQueenAutomatically => '兵自動升為后';

  @override
  String get preferencesWhenPremoving => '預先走棋時';

  @override
  String get preferencesClaimDrawOnThreefoldRepetitionAutomatically => '在三次重覆局面時自動要求和局';

  @override
  String get preferencesWhenTimeRemainingLessThanThirtySeconds => '當剩餘時間小於30秒';

  @override
  String get preferencesMoveConfirmation => '走棋確認';

  @override
  String get preferencesExplainCanThenBeTemporarilyDisabled => '可以在遊戲中用棋盤選單中關閉此功能';

  @override
  String get preferencesInCorrespondenceGames => '在長期對局中';

  @override
  String get preferencesCorrespondenceAndUnlimited => '通信和無限';

  @override
  String get preferencesConfirmResignationAndDrawOffers => '確認投降或和局請求';

  @override
  String get preferencesCastleByMovingTheKingTwoSquaresOrOntoTheRook => '入堡方法';

  @override
  String get preferencesCastleByMovingTwoSquares => '移動國王兩格';

  @override
  String get preferencesCastleByMovingOntoTheRook => '移動國王到城堡上';

  @override
  String get preferencesInputMovesWithTheKeyboard => '使用鍵盤輸入著法';

  @override
  String get preferencesInputMovesWithVoice => '用語音輸入著法';

  @override
  String get preferencesSnapArrowsToValidMoves => '將右鍵標示箭頭鎖定到合法棋步';

  @override
  String get preferencesSayGgWpAfterLosingOrDrawing => '輸棋或和棋後自動發送 \"Good game, well played\"。';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => '已儲存您的設定。';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => '在騎盤上使用滑鼠滾輪以重新顯示過去棋步';

  @override
  String get preferencesCorrespondenceEmailNotification => '每日以電郵列出您當前的長期對局';

  @override
  String get preferencesNotifyStreamStart => '追蹤的直播主開始直播';

  @override
  String get preferencesNotifyGameEvent => '長期對局更新訊息';

  @override
  String get preferencesNotifyChallenge => '挑戰';

  @override
  String get preferencesNotifyTimeAlarm => '長期對局的時間即將耗盡';

  @override
  String get preferencesNotifyBell => 'Lichess 內的鈴聲通知';

  @override
  String get preferencesNotifyPush => 'Lichess 外的設備通知';

  @override
  String get preferencesNotifyWeb => '瀏覽器通知';

  @override
  String get preferencesNotifyDevice => '設備通知';

  @override
  String get preferencesBellNotificationSound => '通知鈴聲';

  @override
  String get preferencesBlindfold => '盲棋';

  @override
  String get puzzlePuzzles => '謎題';

  @override
  String get puzzlePuzzleThemes => '謎題主題';

  @override
  String get puzzleRecommended => '推薦';

  @override
  String get puzzlePhases => '分類';

  @override
  String get puzzleMotifs => '主題';

  @override
  String get puzzleAdvanced => '高級';

  @override
  String get puzzleLengths => '長度';

  @override
  String get puzzleMates => '將軍';

  @override
  String get puzzleMateThemes => '配對主題';

  @override
  String get puzzleGoals => '目標';

  @override
  String get puzzleOrigin => '來源';

  @override
  String get puzzleSpecialMoves => '特殊移動';

  @override
  String get puzzleDidYouLikeThisPuzzle => '您喜歡這道謎題嗎？';

  @override
  String get puzzleUpVote => '投票為好謎題！';

  @override
  String get puzzleDownVote => '投票為壞謎題！';

  @override
  String get puzzleYourPuzzleRatingWillNotChange => '您的謎題評級不會改變。請注意，謎題不是比賽。您的評分有助於選擇最適合您當前技能的謎題。';

  @override
  String get puzzleFindTheBestMoveForWhite => '為白方找出最佳移動';

  @override
  String get puzzleFindTheBestMoveForBlack => '為黑方找出最佳移動。';

  @override
  String get puzzleToGetPersonalizedPuzzles => '得到個人推薦題目：';

  @override
  String puzzlePuzzleId(String param) {
    return '謎題 $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => '每日一題';

  @override
  String get puzzleDailyPuzzle => '每日謎題';

  @override
  String get puzzleClickToSolve => '點擊解題';

  @override
  String get puzzleGoodMove => '好棋';

  @override
  String get puzzleBestMove => '最佳走法!';

  @override
  String get puzzleKeepGoing => '加油!';

  @override
  String get puzzlePuzzleSuccess => '成功！';

  @override
  String get puzzlePuzzleComplete => '解題完成!';

  @override
  String get puzzleByOpenings => '以開局區分';

  @override
  String get puzzlePuzzlesByOpenings => '以開局區分謎題';

  @override
  String get puzzleOpeningsYouPlayedTheMost => '您最常使用的開局';

  @override
  String get puzzleUseFindInPage => '在瀏覽器中使用「在頁面中尋找」以尋找你最喜歡的開局！';

  @override
  String get puzzleUseCtrlF => '按下 Ctrl+f 以找出您最喜歡的開局方式！';

  @override
  String get puzzleNotTheMove => '不是這步!';

  @override
  String get puzzleTrySomethingElse => '試試其他的移動';

  @override
  String puzzleRatingX(String param) {
    return '評級：$param';
  }

  @override
  String get puzzleHidden => '隱藏';

  @override
  String puzzleFromGameLink(String param) {
    return '來自對局 $param';
  }

  @override
  String get puzzleContinueTraining => '繼續訓練';

  @override
  String get puzzleDifficultyLevel => '困難度';

  @override
  String get puzzleNormal => '一般';

  @override
  String get puzzleEasier => '簡單';

  @override
  String get puzzleEasiest => '超簡單';

  @override
  String get puzzleHarder => '困難';

  @override
  String get puzzleHardest => '超困難';

  @override
  String get puzzleExample => '範例';

  @override
  String get puzzleAddAnotherTheme => '加入其他主題';

  @override
  String get puzzleNextPuzzle => '下個謎題';

  @override
  String get puzzleJumpToNextPuzzleImmediately => '立即跳到下一個謎題';

  @override
  String get puzzlePuzzleDashboard => '謎題能力分析';

  @override
  String get puzzleImprovementAreas => '弱點';

  @override
  String get puzzleStrengths => '強項';

  @override
  String get puzzleHistory => '解題紀錄';

  @override
  String get puzzleSolved => '解決';

  @override
  String get puzzleFailed => '失敗';

  @override
  String get puzzleStreakDescription => '累積你的連勝，解著漸漸變難的題目。 沒有時間限制，不要急。走錯一步，將會是遊戲結束！\n不過每一局中你都有跳過一步棋的機會。';

  @override
  String puzzleYourStreakX(String param) {
    return '您的連勝場數：$param';
  }

  @override
  String get puzzleStreakSkipExplanation => '跳過這一步來維持您的連勝紀錄！每次遊玩只能使用一次。';

  @override
  String get puzzleContinueTheStreak => '繼續遊玩';

  @override
  String get puzzleNewStreak => '新的連勝紀錄';

  @override
  String get puzzleFromMyGames => '來自我的棋局';

  @override
  String get puzzleLookupOfPlayer => '尋找其他棋手的棋局謎題';

  @override
  String get puzzleSearchPuzzles => '尋找謎題';

  @override
  String get puzzleFromMyGamesNone => '你在資料庫中沒有謎題，但 Lichess 仍然非常愛你。\n遊玩一些快速和經典遊戲，以增加從你的棋局中生成謎題的機會！';

  @override
  String get puzzlePuzzleDashboardDescription => '訓練、分析、改進';

  @override
  String puzzlePercentSolved(String param) {
    return '$param 已解決';
  }

  @override
  String get puzzleNoPuzzlesToShow => '沒有什麼可展示的，先去玩一些謎題吧！';

  @override
  String get puzzleImprovementAreasDescription => '訓練這些類型的謎題來優化你的進步！';

  @override
  String get puzzleStrengthDescription => '你在這些主題中表現最好';

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已被嘗試$count次',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsBelowYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '低於你的謎題積分$count點',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsAboveYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '高於你的謎題積分$count點',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 已遊玩',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 重玩',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvancedPawn => '升變兵';

  @override
  String get puzzleThemeAdvancedPawnDescription => '你的其中一個兵已經深入了對方的棋位，或許要威脅升變。';

  @override
  String get puzzleThemeAdvantage => '取得優勢';

  @override
  String get puzzleThemeAdvantageDescription => '把握機會以取得決定性優勢。（200 厘兵 ≤ 評估值 ≤ 600 厘兵）';

  @override
  String get puzzleThemeAnastasiaMate => '阿納斯塔西亞殺法';

  @override
  String get puzzleThemeAnastasiaMateDescription => '馬與車或后聯手在棋盤邊困住對手國王以及另一對手棋子';

  @override
  String get puzzleThemeArabianMate => '阿拉伯殺法';

  @override
  String get puzzleThemeArabianMateDescription => '馬和車聯手把對方的王困住在角落的位置';

  @override
  String get puzzleThemeAttackingF2F7 => '攻擊 f2 或 f7';

  @override
  String get puzzleThemeAttackingF2F7Description => '專注於 f2 或 f7 兵的攻擊，像是 fried liver 攻擊';

  @override
  String get puzzleThemeAttraction => '吸引';

  @override
  String get puzzleThemeAttractionDescription => '一種換子或犧牲強迫對手旗子到某格以好進行接下來的戰術。';

  @override
  String get puzzleThemeBackRankMate => '後排將死';

  @override
  String get puzzleThemeBackRankMateDescription => '在對方的王於底線被自身的棋子困住時，將死對方的王';

  @override
  String get puzzleThemeBishopEndgame => '主教殘局';

  @override
  String get puzzleThemeBishopEndgameDescription => '只剩象和兵的殘局';

  @override
  String get puzzleThemeBodenMate => '波登殺法';

  @override
  String get puzzleThemeBodenMateDescription => '以在對角線上的兩個主教將死被自身棋子困住的王。';

  @override
  String get puzzleThemeCastling => '易位';

  @override
  String get puzzleThemeCastlingDescription => '讓國王回到安全，並讓車發動攻擊。';

  @override
  String get puzzleThemeCapturingDefender => '吃子 - 防守者';

  @override
  String get puzzleThemeCapturingDefenderDescription => '移除防守其他棋子的防守者以攻擊未被保護的棋子';

  @override
  String get puzzleThemeCrushing => '壓倒性優勢';

  @override
  String get puzzleThemeCrushingDescription => '察覺對方的漏著並藉此取得巨大優勢。(大於600百分兵)';

  @override
  String get puzzleThemeDoubleBishopMate => '雙主教將死';

  @override
  String get puzzleThemeDoubleBishopMateDescription => '相鄰對角線上的兩個主教將將死被自身棋子困住的王。';

  @override
  String get puzzleThemeDovetailMate => '柯齊奧將死';

  @override
  String get puzzleThemeDovetailMateDescription => '以皇后將死被自身棋子困住的國王';

  @override
  String get puzzleThemeEquality => '均勢';

  @override
  String get puzzleThemeEqualityDescription => '從劣勢中反敗為和。（分析值 ≤ 200厘兵）';

  @override
  String get puzzleThemeKingsideAttack => '王翼攻擊';

  @override
  String get puzzleThemeKingsideAttackDescription => '在對方於王翼易位後的攻擊。';

  @override
  String get puzzleThemeClearance => '騰挪';

  @override
  String get puzzleThemeClearanceDescription => '為了施展戰術而清除我方攻擊格上的障礙物。';

  @override
  String get puzzleThemeDefensiveMove => '加強防守';

  @override
  String get puzzleThemeDefensiveMoveDescription => '一種為了避免遺失棋子或優勢而採取的必要行動。';

  @override
  String get puzzleThemeDeflection => '引離';

  @override
  String get puzzleThemeDeflectionDescription => '為了分散敵人專注力所採取的戰術，容易搗亂敵人原本的計畫。';

  @override
  String get puzzleThemeDiscoveredAttack => '閃擊';

  @override
  String get puzzleThemeDiscoveredAttackDescription => '將一子（例如騎士）移開長程攻擊格（例如城堡）。';

  @override
  String get puzzleThemeDoubleCheck => '雙將';

  @override
  String get puzzleThemeDoubleCheckDescription => '雙重將軍，讓我方能攻擊敵人的他子。';

  @override
  String get puzzleThemeEndgame => '殘局';

  @override
  String get puzzleThemeEndgameDescription => '棋局中最後階段的戰術';

  @override
  String get puzzleThemeEnPassant => '吃過路兵';

  @override
  String get puzzleThemeExposedKing => '未被保護的國王';

  @override
  String get puzzleThemeExposedKingDescription => '攻擊未被保護的國王之戰術，常常導致將死。';

  @override
  String get puzzleThemeFork => '捉雙';

  @override
  String get puzzleThemeHangingPiece => '懸子';

  @override
  String get puzzleThemeHangingPieceDescription => '「免費」取得他子的戰術';

  @override
  String get puzzleThemeHookMate => '鉤將死';

  @override
  String get puzzleThemeInterference => '干擾';

  @override
  String get puzzleThemeInterferenceDescription => '將一子擋在兩個敵方子之間以切斷防護，例如以騎士在兩車之間阻擋。';

  @override
  String get puzzleThemeIntermezzo => 'Intermezzo';

  @override
  String get puzzleThemeIntermezzoDescription => '與其走正常的棋譜，不如威脅敵方子吧！這樣不但可以破壞敵方原先計畫，還可以讓敵人必須對威脅採取對應的動作。這種戰術又稱為「Zwischenzug」或「In between」。';

  @override
  String get puzzleThemeKillBoxMate => '殺戮箱將死';

  @override
  String get puzzleThemeKillBoxMateDescription => '一個城堡在敵方國王旁邊，由皇后支援，同時封鎖國王的逃脫路徑。城堡和皇后會將敵方國王困在 3×3 的『殺戮箱』中。';

  @override
  String get puzzleThemeVukovicMate => '武科維奇將死';

  @override
  String get puzzleThemeVukovicMateDescription => '一個城堡和一個騎士合作對國王發動將死。城堡執行將死攻擊，並由第三個棋子支援，而騎士則負責封鎖國王的逃脫路徑。';

  @override
  String get puzzleThemeKnightEndgame => '馬殘局';

  @override
  String get puzzleThemeKnightEndgameDescription => '只剩馬和兵的殘局';

  @override
  String get puzzleThemeLong => '長謎題';

  @override
  String get puzzleThemeLongDescription => '三步獲勝';

  @override
  String get puzzleThemeMaster => '大師棋局';

  @override
  String get puzzleThemeMasterDescription => '從頭銜玩家的棋局中生成的謎題。';

  @override
  String get puzzleThemeMasterVsMaster => '大師對局';

  @override
  String get puzzleThemeMasterVsMasterDescription => '從兩位頭銜玩家的棋局中生成的謎題。';

  @override
  String get puzzleThemeMate => '將軍';

  @override
  String get puzzleThemeMateDescription => '以你的技能贏得勝利';

  @override
  String get puzzleThemeMateIn1 => '一步殺棋';

  @override
  String get puzzleThemeMateIn1Description => '一步將軍';

  @override
  String get puzzleThemeMateIn2 => '兩步殺棋';

  @override
  String get puzzleThemeMateIn2Description => '走兩步以達到將軍';

  @override
  String get puzzleThemeMateIn3 => '三步殺棋';

  @override
  String get puzzleThemeMateIn3Description => '走三步以達到將軍';

  @override
  String get puzzleThemeMateIn4 => '四步殺棋';

  @override
  String get puzzleThemeMateIn4Description => '走四步以達到將軍';

  @override
  String get puzzleThemeMateIn5 => '五步或更高 將軍';

  @override
  String get puzzleThemeMateIn5Description => '看出較長的將死步驟。';

  @override
  String get puzzleThemeMiddlegame => '中局';

  @override
  String get puzzleThemeMiddlegameDescription => '棋局中第二階段的戰術';

  @override
  String get puzzleThemeOneMove => '一步題';

  @override
  String get puzzleThemeOneMoveDescription => '只有一步長的題目';

  @override
  String get puzzleThemeOpening => '開局';

  @override
  String get puzzleThemeOpeningDescription => '棋局中起始階段的戰術';

  @override
  String get puzzleThemePawnEndgame => '兵殘局';

  @override
  String get puzzleThemePawnEndgameDescription => '只剩兵的殘局';

  @override
  String get puzzleThemePin => '牽制';

  @override
  String get puzzleThemePinDescription => '一種涉及「牽制」，讓一敵方子無法在讓其他更高價值的子不被受到攻擊下移動的戰術。';

  @override
  String get puzzleThemePromotion => '升變';

  @override
  String get puzzleThemeQueenEndgame => '后殘局';

  @override
  String get puzzleThemeQueenEndgameDescription => '只剩后和兵的殘局';

  @override
  String get puzzleThemeQueenRookEndgame => '后與車';

  @override
  String get puzzleThemeQueenRookEndgameDescription => '只剩后、車和兵的殘局';

  @override
  String get puzzleThemeQueensideAttack => '后翼攻擊';

  @override
  String get puzzleThemeQueensideAttackDescription => '在對方於后翼易位後的攻擊。';

  @override
  String get puzzleThemeQuietMove => '安靜的一着';

  @override
  String get puzzleThemeQuietMoveDescription => '隱藏在未來敵方無法避免的攻擊。';

  @override
  String get puzzleThemeRookEndgame => '車殘局';

  @override
  String get puzzleThemeRookEndgameDescription => '只剩車和兵的殘局';

  @override
  String get puzzleThemeSacrifice => '棄子';

  @override
  String get puzzleThemeSacrificeDescription => '犧牲我方子以在一系列的移動後得到優勢。';

  @override
  String get puzzleThemeShort => '短謎題';

  @override
  String get puzzleThemeShortDescription => '兩步獲勝';

  @override
  String get puzzleThemeSkewer => '串擊';

  @override
  String get puzzleThemeSkewerDescription => '攻擊敵方高價值的子以讓敵方移開，以攻擊背後較為低價值未受保護的他子。為一種反向的「牽制」。';

  @override
  String get puzzleThemeSmotheredMate => '悶殺';

  @override
  String get puzzleThemeSmotheredMateDescription => '一種以馬將死被自身棋子所圍困的國王。';

  @override
  String get puzzleThemeSuperGM => '超級大師賽局';

  @override
  String get puzzleThemeSuperGMDescription => '來自世界各地優秀玩家對局的戰術題';

  @override
  String get puzzleThemeTrappedPiece => '被困的棋子';

  @override
  String get puzzleThemeTrappedPieceDescription => '一子因為被限制逃生路線而無法逃離被犧牲的命運。';

  @override
  String get puzzleThemeUnderPromotion => '升變';

  @override
  String get puzzleThemeUnderPromotionDescription => '升變成騎士、象或車';

  @override
  String get puzzleThemeVeryLong => '非常長的謎題';

  @override
  String get puzzleThemeVeryLongDescription => '四步或以上獲勝';

  @override
  String get puzzleThemeXRayAttack => '穿透攻擊';

  @override
  String get puzzleThemeXRayAttackDescription => '以敵方子攻擊或防守的戰術。';

  @override
  String get puzzleThemeZugzwang => '等著';

  @override
  String get puzzleThemeZugzwangDescription => '對方的棋子因為所移動的空間有限所以所到之處都會增加對方劣勢';

  @override
  String get puzzleThemeMix => '綜合';

  @override
  String get puzzleThemeMixDescription => '所有類型都有！你不知道會遇到什麼題型，所以請做好準備，就像在實戰一樣。';

  @override
  String get puzzleThemePlayerGames => '玩家謎題';

  @override
  String get puzzleThemePlayerGamesDescription => '查詢從你或其他玩家的對奕所生成的謎題。';

  @override
  String puzzleThemePuzzleDownloadInformation(String param) {
    return '這些為公開謎題，並且在 $param 提供下載管道。';
  }

  @override
  String get recapAwaitQuestion => '這一年您過得如何？';

  @override
  String get searchSearch => '搜尋';

  @override
  String get searchSortBy => '排序條件';

  @override
  String get settingsSettings => '設定';

  @override
  String get settingsCloseAccount => '關閉帳戶';

  @override
  String get settingsManagedAccountCannotBeClosed => '您的帳號已被管理並且無法關閉。';

  @override
  String get settingsCantOpenSimilarAccount => '即使名稱大小寫不同，您也不能使用相同的名稱開設新帳戶';

  @override
  String get settingsCancelKeepAccount => '取消並保留我的帳號';

  @override
  String get settingsCloseAccountAreYouSure => '確定要關閉您的帳戶嗎？';

  @override
  String get settingsThisAccountIsClosed => '此帳號已被關閉。';

  @override
  String get settingsWereSorryToSeeYouGo => '看到您要離開，我們十分難過。';

  @override
  String get settingsDeleteYourAccount => '刪除您的帳戶';

  @override
  String get settingsDeleteAccountWarning => '您的帳戶將從 Lichess 中移除，且無法復原。';

  @override
  String get settingsCloseYourAccount => '關閉您的帳戶';

  @override
  String get settingsDeleteAccountConfirmText => '我已了解刪除帳戶無法復原';

  @override
  String get challengeAFriend => '挑戰朋友';

  @override
  String get playAgainstComputer => '人機對局';

  @override
  String get gameMode => '遊戲模式';

  @override
  String get createLobbyGame => '創建新遊戲';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => '請分享此網址以邀人下棋';

  @override
  String get gameOver => '遊戲結束';

  @override
  String get waitingForOpponent => '正在等待對手';

  @override
  String get orLetYourOpponentScanQrCode => '或是讓對手掃描這個 QR code';

  @override
  String get reusableChallengeUrl => '可重複使用的挑戰連結';

  @override
  String get permanentLinkForAnyoneToChallengeYou => '任何人都可以此設定挑戰你的永久連結。';

  @override
  String get waiting => '等待對手確認中';

  @override
  String get yourTurn => '該您走';

  @override
  String aiNameLevelAiLevel(String param1, String param2) {
    return '$param1等級 $param2';
  }

  @override
  String get level => '難度';

  @override
  String get strength => '強度';

  @override
  String get toggleTheChat => '聊天開關';

  @override
  String get chat => '聊天';

  @override
  String get resign => '認輸';

  @override
  String get checkmate => '將死';

  @override
  String get stalemate => '逼和';

  @override
  String get white => '執白';

  @override
  String get black => '執黑';

  @override
  String get asWhite => '作為白方';

  @override
  String get asBlack => '作為黑方';

  @override
  String get randomColor => '隨機選色';

  @override
  String get createAGame => '開始對局';

  @override
  String get createTheGame => '創建對局';

  @override
  String get whiteIsVictorious => '白方勝';

  @override
  String get blackIsVictorious => '黑方勝';

  @override
  String get youPlayTheWhitePieces => '您執白棋';

  @override
  String get youPlayTheBlackPieces => '您執黑棋';

  @override
  String get itsYourTurn => '該您走！';

  @override
  String get cheatDetected => '偵測到作弊行為';

  @override
  String get kingInTheCenter => '王居中';

  @override
  String get threeChecks => '三次將軍';

  @override
  String get raceFinished => '競賽結束';

  @override
  String get variantEnding => '變體終局';

  @override
  String get newOpponent => '換個對手';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => '您的對手想和你複賽';

  @override
  String get joinTheGame => '加入棋局';

  @override
  String get whitePlays => '白方走棋';

  @override
  String get blackPlays => '黑方走棋';

  @override
  String get opponentLeftChoices => '對方可能已經離開遊戲。您可以選擇：取勝、和棋或等待對方走棋。';

  @override
  String get forceResignation => '取勝';

  @override
  String get forceDraw => '和棋';

  @override
  String get talkInChat => '在聊天室中請文明一點！';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => '第一個訪問該網址的人將與您下棋。';

  @override
  String get whiteResigned => '白方認輸';

  @override
  String get blackResigned => '黑方認輸';

  @override
  String get whiteLeftTheGame => '白方棄賽';

  @override
  String get blackLeftTheGame => '黑方棄賽';

  @override
  String get whiteDidntMove => '白方沒有走棋';

  @override
  String get blackDidntMove => '黑方沒有走棋';

  @override
  String get whiteAborted => '白方中止了遊戲';

  @override
  String get blackAborted => '黑方中止了遊戲';

  @override
  String get requestAComputerAnalysis => '請求電腦分析';

  @override
  String get computerAnalysis => '電腦分析';

  @override
  String get computerAnalysisAvailable => '電腦分析可用';

  @override
  String get computerAnalysisDisabled => '未啟用電腦分析';

  @override
  String get analysis => '分析棋局';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get usingServerAnalysis => '正在使用伺服器分析';

  @override
  String get loadingEngine => '正在載入引擎……';

  @override
  String get calculatingMoves => '計算著法中...';

  @override
  String get engineFailed => '加載引擎出錯';

  @override
  String get cloudAnalysis => '雲端分析';

  @override
  String get goDeeper => '深入分析';

  @override
  String get showThreat => '顯示敵方威脅';

  @override
  String get inLocalBrowser => '在本地瀏覽器';

  @override
  String get toggleLocalEvaluation => '使用您當地的伺服器分析';

  @override
  String get promoteVariation => '升級變化';

  @override
  String get makeMainLine => '將這步棋導入主要流程中';

  @override
  String get deleteFromHere => '從這處開始刪除';

  @override
  String get collapseVariations => '隱藏變體';

  @override
  String get expandVariations => '顯示變體';

  @override
  String get forceVariation => '移除變化';

  @override
  String get copyVariationPgn => '複製變體 PGN';

  @override
  String get copyMainLinePgn => '複製主線 PGN';

  @override
  String get move => '走棋';

  @override
  String get variantLoss => '變體判負';

  @override
  String get variantWin => '變體判勝';

  @override
  String get insufficientMaterial => '子力不足和局';

  @override
  String get pawnMove => '走兵';

  @override
  String get capture => '吃子';

  @override
  String get close => '關閉';

  @override
  String get winning => '贏棋';

  @override
  String get losing => '輸棋';

  @override
  String get drawn => '平手';

  @override
  String get unknown => '未知';

  @override
  String get database => '資料庫';

  @override
  String get whiteDrawBlack => '白棋獲勝 / 平局 / 黑棋獲勝';

  @override
  String averageRatingX(String param) {
    return '平均評分: $param';
  }

  @override
  String minRatingX(String param) {
    return '$param 的最低等級分';
  }

  @override
  String maxRatingX(String param) {
    return '$param 的最高等級分';
  }

  @override
  String get recentGames => '最近的棋局';

  @override
  String get topGames => '評分最高的棋局';

  @override
  String masterDbExplanation(String param1, String param2, String param3) {
    return '來自$param2到$param3年國際棋聯積分$param1以上的棋手對局棋譜';
  }

  @override
  String get dtzWithRounding => '經過四捨五入的DTZ50\'\'，是基於到下次吃子或兵動的半步數目。';

  @override
  String get noGameFound => '未找到棋局';

  @override
  String get maxDepthReached => '已達到最大深度！';

  @override
  String get maybeIncludeMoreGamesFromThePreferencesMenu => '到偏好設定中加入更多棋局？';

  @override
  String get openings => '開局';

  @override
  String get openingExplorer => '開局瀏覽器';

  @override
  String get openingEndgameExplorer => '開局與終局瀏覽器';

  @override
  String xOpeningExplorer(String param) {
    return '$param開局瀏覽器';
  }

  @override
  String get playFirstOpeningEndgameExplorerMove => '在開局/殘局瀏覽器走第一步棋';

  @override
  String get winPreventedBy50MoveRule => '因五十步規則判勝';

  @override
  String get lossSavedBy50MoveRule => '因 50 步規則判和';

  @override
  String get winOr50MovesByPriorMistake => '因對方失誤導致的勝勢或五十步和棋';

  @override
  String get lossOr50MovesByPriorMistake => '因我方失誤導致的敗勢或五十步和棋';

  @override
  String get unknownDueToRounding => '由於 Syzygy 終局庫中的 DTZ 值可能經過四捨五入，只有在您從上次吃子或進兵之後都完全遵循其推薦的最佳路線，勝負結果才能保證成立。';

  @override
  String get allSet => '一切就緒！';

  @override
  String get importPgn => '匯入 PGN';

  @override
  String get delete => '刪除';

  @override
  String get deleteThisImportedGame => '刪除此匯入的棋局？';

  @override
  String get replayMode => '重播模式';

  @override
  String get realtimeReplay => '實時';

  @override
  String get byCPL => '依據厘兵損失值 (CPL)';

  @override
  String get enable => '啟用';

  @override
  String get bestMoveArrow => '最佳著法箭頭';

  @override
  String get showVariationArrows => '顯示變體箭頭';

  @override
  String get visualMotifs => '視覺化模式';

  @override
  String get undefendedPieces => '無保護的棋子';

  @override
  String get pinnedPieces => '被牽制的棋子';

  @override
  String get checkableKing => '可將軍的王';

  @override
  String get multipleLines => '路線分析線';

  @override
  String get multipleLinesDescription => '設定棋盤上評估線路的數量並移動箭頭';

  @override
  String get searchTime => '搜尋時間';

  @override
  String get searchTimeDescription => '設定評估新局面的時間';

  @override
  String get threads => '執行緒';

  @override
  String get threadsDescription => '設定此值低於您的 CPU 執行緒數，刻度標記處為安全的選擇';

  @override
  String get threadsDescriptionMobile => '更多執行緒會消耗更多電量，藉此提升分析能力';

  @override
  String get cpus => 'CPU 數量';

  @override
  String get memory => '記憶體';

  @override
  String get memoryDescription => '較高的數值可能提升效能';

  @override
  String get infiniteAnalysis => '無限分析';

  @override
  String get removesTheDepthLimit => '取消深度限制，可能會使您的電腦發熱。';

  @override
  String get blunder => '漏著';

  @override
  String get mistake => '錯誤';

  @override
  String get inaccuracy => '輕微失誤';

  @override
  String get moveTimes => '走棋時間';

  @override
  String get flipBoard => '翻轉棋盤';

  @override
  String get toggleLocalEngine => '啟用本地引擎';

  @override
  String get engineSettings => '引擎設定';

  @override
  String get enginesFromStrongestToWeakest => '從最強排到最弱的引擎';

  @override
  String get illegalPosition => '違規的棋步';

  @override
  String get threefoldRepetition => '三次重複局面';

  @override
  String get claimADraw => '要求和棋';

  @override
  String get drawClaimed => '和棋生效';

  @override
  String get offerDraw => '提出和棋';

  @override
  String get draw => '和棋';

  @override
  String get drawByMutualAgreement => '雙方同意和局';

  @override
  String get fiftyMovesWithoutProgress => '50步規則和局';

  @override
  String get currentGames => '當前對局';

  @override
  String joinedX(String param) {
    return '於 $param 加入';
  }

  @override
  String get viewInFullSize => '以全螢幕觀看棋局';

  @override
  String get logOut => '登出';

  @override
  String get signIn => '登入';

  @override
  String get rememberMe => '保持登入狀態';

  @override
  String get youNeedAnAccountToDoThat => '請註冊以完成該操作';

  @override
  String get signUp => '註冊';

  @override
  String get computersAreNotAllowedToPlay => '電腦與電腦輔助棋手不允許參加對弈。對弈時，請勿從國際象棋引擎、資料庫以及其他棋手那裡獲取幫助。另外，強烈建議不要創建多個帳號；過分地使用多個帳號將導致封號。';

  @override
  String get games => '棋局';

  @override
  String get forum => '論壇';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1在主題$param2中發表了回覆';
  }

  @override
  String get latestForumPosts => '最新論壇貼文';

  @override
  String get players => '棋手';

  @override
  String get friends => '朋友';

  @override
  String get otherPlayers => '其他玩家';

  @override
  String get discussions => '對話';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get minutesPerSide => '每方分鐘數';

  @override
  String get variant => '變體';

  @override
  String get variants => '變體';

  @override
  String get variantsDescription => '更多玩法';

  @override
  String get timeControl => '時間限制';

  @override
  String get realTime => '實時棋局';

  @override
  String get correspondence => '通信棋局';

  @override
  String get daysPerTurn => '每步允許天數';

  @override
  String get oneDay => '一天';

  @override
  String get time => '時間';

  @override
  String get rating => '評級';

  @override
  String get ratingStats => '評分數據';

  @override
  String get username => '使用者名稱';

  @override
  String get usernameOrEmail => '使用者名稱或電郵地址';

  @override
  String get changeUsername => '更改使用者名稱';

  @override
  String get changeUsernameNotSame => '只能更改字母大小字。例如，將「johndoe」變成「JohnDoe」。';

  @override
  String get changeUsernameDescription => '更改使用者名稱。您最多可以更改一次字母大小寫。';

  @override
  String get signupUsernameHint => '請選擇一個妥當的使用者名稱。請注意使用者名稱無法再次更改，並且不妥當的名稱會導致帳號被封禁！';

  @override
  String get signupEmailPromise => '我們只會發送關於您賬號的電子郵件，絕不會泄露您的郵件地址。';

  @override
  String get password => '密碼';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get changePassword => '更改密碼';

  @override
  String get changeEmail => '更改電子郵件';

  @override
  String get email => '電子郵件';

  @override
  String get passwordReset => '重置密碼';

  @override
  String get forgotPassword => '忘記密碼？';

  @override
  String get error_weakPassword => '此密碼太常見，且很容易被猜到。';

  @override
  String get error_namePassword => '請不要把密碼設為使用者名稱。';

  @override
  String get blankedPassword => '你在其他站點使用過相同的密碼，並且這些站點已經失效。為確保你的 Lichess 帳戶安全，你需要設置新密碼。感謝你的理解。';

  @override
  String get youAreLeavingLichess => '你正要離開 Lichess';

  @override
  String get neverTypeYourPassword => '不要在其他網站輸入你的 Lichess 密碼！';

  @override
  String proceedToX(String param) {
    return '前往 $param';
  }

  @override
  String get passwordSuggestion => '不要使用他人建議的密碼，他們會用此密碼盜取你的帳戶。';

  @override
  String get emailSuggestion => '不要使用他人提供的電子郵件，他們會用它盜取您的帳號。';

  @override
  String get emailConfirmHelp => '協助電郵確認';

  @override
  String get emailConfirmNotReceived => '註冊後沒有收到確認郵件？';

  @override
  String get whatSignupUsername => '你用了什麼使用者名稱註冊？';

  @override
  String usernameNotFound(String param) {
    return '找不到使用者名稱 $param。';
  }

  @override
  String get usernameCanBeUsedForNewAccount => '你可以使用這個用戶名創建帳戶';

  @override
  String emailSent(String param) {
    return '我們向 $param 發送了電子郵件。';
  }

  @override
  String get emailCanTakeSomeTime => '可能需要一些時間才能收到。';

  @override
  String get refreshInboxAfterFiveMinutes => '等待5分鐘並刷新你的收件箱。';

  @override
  String get checkSpamOrJunkFolder => '如果您沒有收到確認電子郵件，請檢查您的垃圾文件夾。務必';

  @override
  String sendEmailForAccountVerification(String param) {
    return '如果您無法找到確認郵件，請給 $param 發送郵件，我們會協助您確認賬戶。';
  }

  @override
  String accountConfirmed(String param) {
    return '使用者 $param 認證成功';
  }

  @override
  String accountCanLogin(String param) {
    return '你可以做為 $param 登入了。';
  }

  @override
  String get accountConfirmationEmailNotNeeded => '你不需要確認電子郵件。';

  @override
  String accountClosed(String param) {
    return '帳戶 $param 被關閉。';
  }

  @override
  String accountRegisteredWithoutEmail(String param) {
    return '帳戶 $param 未使用電子郵箱註冊。';
  }

  @override
  String get rank => '排名';

  @override
  String rankX(String param) {
    return '排名：$param';
  }

  @override
  String get gamesPlayed => '下過局數';

  @override
  String get ok => '確認';

  @override
  String get cancel => '取消';

  @override
  String get whiteRanOutOfTime => '白方已經超時了';

  @override
  String get blackRanOutOfTime => '黑方已經超時了';

  @override
  String get drawOfferSent => '和棋請求已發送';

  @override
  String get drawOfferAccepted => '同意和棋';

  @override
  String get whiteOffersDraw => '白方提出和棋';

  @override
  String get blackOffersDraw => '黑方提出和棋';

  @override
  String get whiteDeclinesDraw => '白方拒絕和棋';

  @override
  String get blackDeclinesDraw => '黑方拒絕和棋';

  @override
  String get yourOpponentOffersADraw => '您的對手提出和棋';

  @override
  String get accept => '接受';

  @override
  String get decline => '拒絕';

  @override
  String get playingRightNow => '正在對局';

  @override
  String get eventInProgress => '正在進行';

  @override
  String get finished => '已結束';

  @override
  String get abortGame => '中止本局';

  @override
  String get gameAborted => '棋局已中止';

  @override
  String get standard => '標準';

  @override
  String get customPosition => '自定義局面';

  @override
  String get unlimited => '無限';

  @override
  String get unlimitedDescription => '注意時間分配';

  @override
  String get mode => '模式';

  @override
  String get casual => '休閒';

  @override
  String get rated => '排位賽';

  @override
  String get casualTournament => '休閒';

  @override
  String get ratedTournament => '排位';

  @override
  String get thisGameIsRated => '此對局是排位賽';

  @override
  String get rematch => '重賽';

  @override
  String get rematchOfferSent => '重賽請求已發送';

  @override
  String get rematchOfferAccepted => '重賽請求被接受';

  @override
  String get rematchOfferCanceled => '重賽請求被取消';

  @override
  String get rematchOfferDeclined => '重賽請求被拒絕';

  @override
  String get cancelRematchOffer => '取消重賽請求';

  @override
  String get viewRematch => '觀看重賽';

  @override
  String get confirmMove => '確認移動';

  @override
  String get play => '下棋';

  @override
  String get inbox => '收件箱';

  @override
  String get chatRoom => '聊天室';

  @override
  String get loginToChat => '登入以聊天';

  @override
  String get youHaveBeenTimedOut => '您已被禁言';

  @override
  String get spectatorRoom => '觀眾室';

  @override
  String get composeMessage => '寫信息';

  @override
  String get subject => '主題';

  @override
  String get send => '發送';

  @override
  String get incrementInSeconds => '增加秒數';

  @override
  String get freeOnlineChess => '免費線上西洋棋';

  @override
  String get exportGames => '導出棋局';

  @override
  String get ratingFilter => '分數篩選';

  @override
  String get thisAccountViolatedTos => '此帳號違反了Lichess的使用規定';

  @override
  String get openingExplorerAndTablebase => '開局瀏覽器 & 總局資料庫';

  @override
  String get takeback => '悔棋';

  @override
  String get proposeATakeback => '請求悔棋';

  @override
  String get whiteProposesTakeback => '白方提議悔棋';

  @override
  String get blackProposesTakeback => '黑方提議悔棋';

  @override
  String get takebackPropositionSent => '悔棋請求已發送';

  @override
  String get whiteDeclinesTakeback => '白方拒絕悔棋';

  @override
  String get blackDeclinesTakeback => '黑方拒絕悔棋';

  @override
  String get whiteAcceptsTakeback => '白方同意悔棋';

  @override
  String get blackAcceptsTakeback => '黑方同意悔棋';

  @override
  String get whiteCancelsTakeback => '白方取消悔棋';

  @override
  String get blackCancelsTakeback => '黑方取消悔棋';

  @override
  String get yourOpponentProposesATakeback => '對手請求悔棋';

  @override
  String get bookmarkThisGame => '收藏該棋局';

  @override
  String get tournament => '錦標賽';

  @override
  String get tournaments => '錦標賽';

  @override
  String get tournamentPoints => '錦標賽得分';

  @override
  String get viewTournament => '觀看錦標賽';

  @override
  String get backToTournament => '返回錦標賽主頁';

  @override
  String get noDrawBeforeSwissLimit => '在積分循環制錦標賽中，在下三十步棋前無法和局。';

  @override
  String get thematic => '特殊開局';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return '您目前的評分$param為臨時評分';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return '您的 $param1 積分 ($param2) 過高';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return '您本週最高 $param1 積分 ($param2) 過高';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return '您的 $param1 積分 ($param2) 過低';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '在$param2模式下的評分大於$param1';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '在$param2模式下的評分小於$param1';
  }

  @override
  String mustBeInTeam(String param) {
    return '需要在$param團隊內';
  }

  @override
  String youAreNotInTeam(String param) {
    return '您不在$param團隊中';
  }

  @override
  String get backToGame => '返回棋局';

  @override
  String get siteDescription => '界面清新的免費線上國際象棋平台。不用註冊，沒有廣告，無需插件。快來與電腦、朋友和陌生人一起對戰吧！';

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1加入$param2隊';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1組建$param2隊';
  }

  @override
  String get startedStreaming => '開始直播';

  @override
  String xStartedStreaming(String param) {
    return '$param開始直播';
  }

  @override
  String get averageElo => '平均級別';

  @override
  String get location => '所在地';

  @override
  String get filterGames => '篩選棋局';

  @override
  String get reset => '重置';

  @override
  String get apply => '套用';

  @override
  String get save => '儲存';

  @override
  String get leaderboard => '排行榜';

  @override
  String get gameAsGIF => '保存棋局為 GIF';

  @override
  String get playerNames => '對手名字';

  @override
  String get moveAnnotations => '着法評註';

  @override
  String get pasteTheFenStringHere => '在此處貼上 FEN 棋譜';

  @override
  String get pasteThePgnStringHere => '在此處貼上 PGN 棋譜';

  @override
  String get orUploadPgnFile => '或者上傳一個PGN文件';

  @override
  String get continueFromHere => '從此處繼續';

  @override
  String get toStudy => '研究';

  @override
  String get importGame => '導入棋局';

  @override
  String get importGameExplanation => '貼上PGN棋譜後可以重播棋局，使用電腦分析、對局聊天室及取得此棋局的分享連結。';

  @override
  String get importGameDataPrivacyWarning => '此為公開 PGN。若要導入私人棋局，請使用研究。';

  @override
  String get thisIsAChessCaptcha => '此為西洋棋驗證碼。';

  @override
  String get clickOnTheBoardToMakeYourMove => '點擊棋盤走棋以證明您是人類。';

  @override
  String get captcha_fail => '請完成驗證。';

  @override
  String get notACheckmate => '沒有將死';

  @override
  String get whiteCheckmatesInOneMove => '白方一步將死';

  @override
  String get blackCheckmatesInOneMove => '黑方一步棋將死對手';

  @override
  String get retry => '重試';

  @override
  String get reconnecting => '重新連接中';

  @override
  String get noNetwork => '離線';

  @override
  String get favoriteOpponents => '最喜歡的對手';

  @override
  String get follow => '關注';

  @override
  String get following => '已關注';

  @override
  String get unfollow => '取消關注';

  @override
  String followX(String param) {
    return '追蹤$param';
  }

  @override
  String unfollowX(String param) {
    return '取消追蹤$param';
  }

  @override
  String get block => '加入黑名單';

  @override
  String get blocked => '已加入黑名單';

  @override
  String get unblock => '移除出黑名單';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1開始關注$param2';
  }

  @override
  String get less => '收起';

  @override
  String get more => '更多';

  @override
  String get memberSince => '註冊日期';

  @override
  String lastSeenActive(String param) {
    return '最近登入 $param';
  }

  @override
  String get player => '棋手';

  @override
  String get list => '列表';

  @override
  String get graph => '圖表';

  @override
  String get required => '必填項目。';

  @override
  String get openTournaments => '公開錦標賽';

  @override
  String get duration => '持續時間';

  @override
  String get winner => '贏家';

  @override
  String get standings => '排行榜';

  @override
  String get createANewTournament => '建立新的錦標賽';

  @override
  String get tournamentCalendar => '錦標賽日程';

  @override
  String get conditionOfEntry => '加入限制:';

  @override
  String get advancedSettings => '進階設定';

  @override
  String get safeTournamentName => '幫錦標賽挑選一個適合的名字';

  @override
  String get inappropriateNameWarning => '即便只是一點點的違規都有可能導致您的帳號被封鎖。';

  @override
  String get emptyTournamentName => '若不填入錦標賽的名稱，將會用一位著名的棋手名字來做為錦標賽名稱。';

  @override
  String get makePrivateTournament => '把錦標賽設定為私人，並設定密碼來限制進入。';

  @override
  String get join => '加入';

  @override
  String get withdraw => '離開';

  @override
  String get points => '分數';

  @override
  String get wins => '勝';

  @override
  String get losses => '負';

  @override
  String get startingIn => '開始於';

  @override
  String standByX(String param) {
    return '$param準備好，你馬上要開始對棋了！';
  }

  @override
  String get pause => '暫停';

  @override
  String get resume => '繼續';

  @override
  String get youArePlaying => '等待對手中';

  @override
  String get winRate => '勝率';

  @override
  String get performance => '表現';

  @override
  String get tournamentComplete => '錦標賽結束';

  @override
  String get movesPlayed => '步數';

  @override
  String get whiteWins => '白方獲勝';

  @override
  String get blackWins => '黑方獲勝';

  @override
  String get drawRate => '和棋率';

  @override
  String get draws => '和棋';

  @override
  String get averageOpponent => '平均對手評分';

  @override
  String get boardEditor => '棋盤編輯器';

  @override
  String get setTheBoard => '設定版型';

  @override
  String get popularOpenings => '使用率最高的開局';

  @override
  String get endgamePositions => '殘局局面';

  @override
  String chess960StartPosition(String param) {
    return '960棋局開局位置: $param';
  }

  @override
  String get randomChess960Position => '隨機 Chess960 局面';

  @override
  String get startPosition => '初始佈局';

  @override
  String get clearBoard => '清空棋盤';

  @override
  String get loadPosition => '載入佈局';

  @override
  String get isPrivate => '私人';

  @override
  String reportXToModerators(String param) {
    return '將$param報告給管理人員';
  }

  @override
  String profileCompletion(String param) {
    return '個人檔案完成度:$param';
  }

  @override
  String xRating(String param) {
    return '$param評分';
  }

  @override
  String get ifNoneLeaveEmpty => '如果沒有，請留空';

  @override
  String get profile => '資料';

  @override
  String get editProfile => '編輯資料';

  @override
  String get realName => '真實名稱';

  @override
  String get setFlair => '設置你的身分';

  @override
  String get flair => '身分';

  @override
  String get youCanHideFlair => '你可以在設定中隱藏使用者身分。';

  @override
  String get biography => '個人簡介';

  @override
  String get countryRegion => '國家或地區';

  @override
  String get thankYou => '謝謝！';

  @override
  String get socialMediaLinks => '官方社群連結';

  @override
  String get oneUrlPerLine => '每行一個網址';

  @override
  String get inlineNotation => '棋譜集中顯示';

  @override
  String get makeAStudy => '為了安全保管和分享，考慮創建一項研討.';

  @override
  String get previouslyOnLichessTV => '過去的Lichess TV直播';

  @override
  String get onlinePlayers => '在線棋手';

  @override
  String get activePlayers => '活躍棋手';

  @override
  String get bewareTheGameIsRatedButHasNoClock => '注意，這棋局是排位賽，但是不計時！';

  @override
  String get success => '大功告成！';

  @override
  String get automaticallyProceedToNextGameAfterMoving => '移动棋子后自动进入下一盘棋';

  @override
  String get autoSwitch => '自动更换';

  @override
  String get puzzles => '謎題';

  @override
  String get onlineBots => '線上機器人';

  @override
  String get name => '名稱';

  @override
  String get description => '描述';

  @override
  String get descPrivate => '內部簡介';

  @override
  String get descPrivateHelp => '僅團隊成員可見，設置後將覆蓋公開簡介為團隊成員展示。';

  @override
  String get no => '否';

  @override
  String get yes => '是';

  @override
  String get website => '網頁版';

  @override
  String get mobile => '行動裝置';

  @override
  String get help => '幫助：';

  @override
  String get createANewTopic => '新話題';

  @override
  String get topics => '話題';

  @override
  String get posts => '貼文';

  @override
  String get lastPost => '最近貼文';

  @override
  String get views => '瀏覽';

  @override
  String get replies => '回覆';

  @override
  String get replyToThisTopic => '回覆此話題';

  @override
  String get reply => '回覆';

  @override
  String get reopen => '重新打開';

  @override
  String get quote => '引用';

  @override
  String get postEdited => '已修改';

  @override
  String get message => '訊息';

  @override
  String get createTheTopic => '建立話題';

  @override
  String get reportAUser => '舉報使用者';

  @override
  String get user => '使用者';

  @override
  String get reason => '原因';

  @override
  String get cheat => '作弊';

  @override
  String get troll => '搗亂';

  @override
  String get other => '其他';

  @override
  String get reportCheatBoostHelp => '請詳細說明你舉報此使用者的具體原因並貼上遊戲連結。「他作弊」等簡短說明是不被接受的。';

  @override
  String get reportUsernameHelp => '請詳細說明你舉報此使用者的具體原因。若必要請解釋其名詞的歷史意義、網路用語、或是此使用者名稱如何指桑罵槐。「他的使用者名稱不妥」等簡短說明是不被接受的。';

  @override
  String get processReportFasterInEnglish => '使用英文撰寫報告可以加快我們處理時長。';

  @override
  String by(String param) {
    return '作者：$param';
  }

  @override
  String importedByX(String param) {
    return '由$param導入';
  }

  @override
  String get thisTopicIsNowClosed => '此話題已關閉';

  @override
  String get blog => '部落格';

  @override
  String get notes => '備註';

  @override
  String get typePrivateNotesHere => '在此輸入私人備註';

  @override
  String get writeAPrivateNoteAboutThisUser => '備註用戶資訊';

  @override
  String get noNoteYet => '尚無備註';

  @override
  String get invalidUsernameOrPassword => '使用者名稱或密碼錯誤';

  @override
  String get incorrectPassword => '舊密碼錯誤';

  @override
  String get invalidAuthenticationCode => '驗證碼無效';

  @override
  String get clearField => '清除字段';

  @override
  String get orSeparator => '或';

  @override
  String get logInByEmail => '用電子郵件登錄';

  @override
  String get emailMeALink => '通過電郵發送連結給我';

  @override
  String get currentPassword => '目前密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get newPasswordAgain => '重複新密碼';

  @override
  String get newPasswordsDontMatch => '新密碼不符合';

  @override
  String get newPasswordStrength => '密碼強度';

  @override
  String get clockInitialTime => '棋鐘起始時間';

  @override
  String get clockIncrement => '加秒';

  @override
  String get privacy => '隱私';

  @override
  String get privacyPolicy => '隱私條款';

  @override
  String get letOtherPlayersFollowYou => '允許其他玩家關注';

  @override
  String get letOtherPlayersChallengeYou => '允許其他玩家發起挑戰';

  @override
  String get letOtherPlayersInviteYouToStudy => '允許其他棋手邀請你參加研討';

  @override
  String get sound => '音效';

  @override
  String get none => '無';

  @override
  String get fast => '快';

  @override
  String get normal => '普通';

  @override
  String get slow => '慢';

  @override
  String get insideTheBoard => '棋盤內';

  @override
  String get outsideTheBoard => '棋盤外';

  @override
  String get allSquaresOfTheBoard => '包括所有棋盤內的格子';

  @override
  String get onSlowGames => '慢棋時';

  @override
  String get always => '總是';

  @override
  String get never => '永不';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1在$param2參加';
  }

  @override
  String get victory => '勝利';

  @override
  String get defeat => '戰敗';

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1在$param3模式下贏了$param2';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1在$param3模式下輸給了$param2';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1在$param3模式下和$param2和棋';
  }

  @override
  String get timeline => '時間軸';

  @override
  String get starting => '起始時間：';

  @override
  String get allInformationIsPublicAndOptional => '所有資料為公開並且可被隱藏。';

  @override
  String get biographyDescription => '給一個自我介紹，例如興趣或您喜愛的選手等';

  @override
  String get listBlockedPlayers => '顯示黑名單';

  @override
  String get human => '人類';

  @override
  String get computer => '電腦';

  @override
  String get side => '方';

  @override
  String get clock => '棋鐘';

  @override
  String get opponent => '對手';

  @override
  String get learnMenu => '學習';

  @override
  String get studyMenu => '研究';

  @override
  String get practice => '練習';

  @override
  String get community => '社群';

  @override
  String get tools => '工具';

  @override
  String get increment => '加秒';

  @override
  String get error_unknown => '無效值';

  @override
  String get error_required => '本項必填';

  @override
  String get error_email => '無效電子郵件';

  @override
  String get error_email_acceptable => '該電子郵件地址無效。請重新檢查後重試。';

  @override
  String get error_email_unique => '電子郵件地址無效或已被使用';

  @override
  String get error_email_different => '這已經是您的電子郵件地址';

  @override
  String error_minLength(String param) {
    return '至少包含 $param 個字元';
  }

  @override
  String error_maxLength(String param) {
    return '最多包含 $param 個字元';
  }

  @override
  String error_min(String param) {
    return '最少包含 $param 個字符';
  }

  @override
  String error_max(String param) {
    return '最多不能超過 $param';
  }

  @override
  String ifRatingIsPlusMinusX(String param) {
    return '允許評級範圍±$param';
  }

  @override
  String get ifRegistered => '已登入者';

  @override
  String get onlyExistingConversations => '僅目前對話';

  @override
  String get onlyFriends => '只允許好友';

  @override
  String get menu => '選單';

  @override
  String get castling => '王車易位';

  @override
  String get whiteCastlingKingside => '白方短易位';

  @override
  String get blackCastlingKingside => '黑方短易位';

  @override
  String tpTimeSpentPlaying(String param) {
    return '花在下棋上的時間：$param';
  }

  @override
  String get watchGames => '觀看對局直播';

  @override
  String tpTimeSpentOnTV(String param) {
    return '花在Lichess TV的時間：$param';
  }

  @override
  String get watch => '觀看';

  @override
  String get videoLibrary => '影片庫';

  @override
  String get streamersMenu => '實況主';

  @override
  String get mobileApp => '行動應用程式';

  @override
  String get webmasters => '網站管理員';

  @override
  String get about => '關於';

  @override
  String aboutX(String param) {
    return '關於 $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceChessServer(String param1, String param2) {
    return '$param1是一個完全免費($param2)、開放性、無廣告、並且開源的網站';
  }

  @override
  String get really => '真的';

  @override
  String get contribute => '協助';

  @override
  String get termsOfService => '服務條款';

  @override
  String get titleVerification => '認證頭銜';

  @override
  String get sourceCode => '原始碼';

  @override
  String get simultaneousExhibitions => '車輪戰';

  @override
  String get host => '主持';

  @override
  String hostColorX(String param) {
    return '主持人所使用旗子顏色：$param';
  }

  @override
  String get yourPendingSimuls => '正在載入比賽';

  @override
  String get createdSimuls => '觀看最近開始的車輪戰';

  @override
  String get hostANewSimul => '主持車輪戰';

  @override
  String get signUpToHostOrJoinASimul => '註冊以舉辦或參與車輪戰';

  @override
  String get noSimulFound => '找不到該車輪戰';

  @override
  String get noSimulExplanation => '此車輪戰不存在。';

  @override
  String get returnToSimulHomepage => '返回車輪戰首頁';

  @override
  String get aboutSimul => '車輪戰涉及到一個人同時和幾位棋手下棋。';

  @override
  String get aboutSimulImage => '在50位對手中，費雪贏了47局、和了2局、並輸了1局。';

  @override
  String get aboutSimulRealLife => '這種賽制來自於真實的國際賽事。 在現實中，這涉及到主持人在棋局與棋局之間來回走棋。';

  @override
  String get aboutSimulRules => '當車輪賽開始時，每個玩家都會與主持人對奕，主持人持白。當所有對局結束表示車輪賽也一併結束。';

  @override
  String get aboutSimulSettings => '車輪賽事較為非正式的賽制。重賽、悔棋、以及加時功能皆會被禁用。';

  @override
  String get create => '建立';

  @override
  String get creatingASimul => '發起車輪戰，讓您同時與多名棋手對弈。';

  @override
  String get simulVariantsHint => '如果您選擇多個變體，每個玩家可以選擇自己所好的變體。';

  @override
  String get simulClockHint => '費雪棋鐘設定。棋手越多，您所需的時間可能就越多。';

  @override
  String get simulAddExtraTime => '您可以給您的時鍾多加點時間以幫助您應對車輪戰。';

  @override
  String get simulAddExtraTimePerPlayer => '每有一個玩家加入車輪戰，您棋鐘的初始時間都將增加。';

  @override
  String get simulHostExtraTimePerPlayer => '於每位玩家加入後棋鐘增加的額外時間';

  @override
  String get lichessTournaments => 'Lichess 錦標賽';

  @override
  String get tournamentFAQ => '競技場錦標賽常見問題';

  @override
  String get timeBeforeTournamentStarts => '錦標賽準備時間';

  @override
  String get averageCentipawnLoss => '平均厘兵損失';

  @override
  String get accuracy => '精準度';

  @override
  String get keyboardShortcuts => '快捷鍵';

  @override
  String get keyMoveBackwardOrForward => '後退/前進';

  @override
  String get keyGoToStartOrEnd => '跳轉到開始/結束';

  @override
  String get keyCycleSelectedVariation => '循環已選取的變體';

  @override
  String get keyShowOrHideComments => '顯示/隱藏評論';

  @override
  String get keyEnterOrExitVariation => '進入/退出變體';

  @override
  String get keyPreviousBranch => '上一個分支';

  @override
  String get keyNextBranch => '下一個分支';

  @override
  String get toggleVariationArrows => '顯示變體箭頭';

  @override
  String get cyclePreviousOrNextVariation => '循環上一個/下一個變體';

  @override
  String get toggleGlyphAnnotations => '顯示圖形標註';

  @override
  String get togglePositionAnnotations => '顯示位置標註';

  @override
  String get toggleObservationAnnotations => '切換觀戰';

  @override
  String get variationArrowsInfo => '變體箭頭讓你不需棋步列表導航';

  @override
  String get playSelectedMove => '走已選取的棋步';

  @override
  String get newTournament => '新比賽';

  @override
  String get tournamentHomeTitle => '富有各種時間以及變體的西洋棋錦標賽';

  @override
  String get tournamentHomeDescription => '加入快節奏的國際象棋比賽！加入定時賽事，或創建自己的。子彈，閃電，經典，菲舍爾任意制，王到中心，三次將軍，並提供更多的選擇為無盡的國際象棋樂趣。';

  @override
  String get tournamentNotFound => '找不到該錦標賽';

  @override
  String get tournamentDoesNotExist => '這個錦標賽不存在。';

  @override
  String get tournamentMayHaveBeenCanceled => '錦標賽可能因為沒有其他玩家而取消。';

  @override
  String get returnToTournamentsHomepage => '返回錦標賽首頁';

  @override
  String weeklyPerfTypeRatingDistribution(String param) {
    return '本月$param的分數分布';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return '您的$param1目前$param2分。';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return '您比$param1的$param2棋手更強。';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1比$param3之中的$param2棋手強。';
  }

  @override
  String betterThanPercentPlayers(String param1, String param2) {
    return '您比$param1的$param2棋手更強。';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return '您沒有準確的$param評級。';
  }

  @override
  String get yourRating => '您的評分';

  @override
  String get cumulative => '平均累積';

  @override
  String get glicko2Rating => 'Glicko-2 積分';

  @override
  String get checkYourEmail => '請檢查您的電子郵件';

  @override
  String get weHaveSentYouAnEmailClickTheLink => '我們已經發送了一封電子郵件到你的郵箱。點擊郵件中的連結以啟用帳號。';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => '若您沒收到郵件，請檢查您的其他收件箱，例如垃圾箱、促銷、社交等。';

  @override
  String get ifYouDoNotGetTheEmail => '五分鐘後尚未收到郵件時：';

  @override
  String get checkAllEmailFolders => '請檢查所有垃圾郵件或其他文件夾';

  @override
  String verifyYourAddress(String param) {
    return '請核實 $param 是否是您的電子郵箱地址';
  }

  @override
  String weHaveSentYouAnEmailTo(String param) {
    return '我們發送了一封郵件到 $param。點擊郵件中的連結來重置您的密碼。';
  }

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return '註冊帳號表示同意並且遵守 $param';
  }

  @override
  String readAboutOur(String param) {
    return '閱讀我們的$param';
  }

  @override
  String get networkLagBetweenYouAndLichess => '您和 Lichess 之間的網路停滯';

  @override
  String get timeToProcessAMoveOnLichessServer => 'lichess 伺服器上處理走棋的時間';

  @override
  String get downloadAnnotated => '下載含有棋子走動方向的棋局';

  @override
  String get downloadRaw => '下載純文字';

  @override
  String get downloadImported => '下載導入的棋局';

  @override
  String get downloadAllGames => '下載所有棋局';

  @override
  String get crosstable => '歷程表';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => '您也可以捲動棋盤以移動。';

  @override
  String get scrollOverComputerVariationsToPreviewThem => '將鼠標移到電腦分析變種上進行預覽';

  @override
  String get analysisShapesHowTo => '按 shift 點及或右鍵棋盤上以繪製圓圈與箭頭。';

  @override
  String get primaryColorArrowsHowTo => 'Ctrl 或 Shift 是红色；Command、Alt 或 Meta 是蓝色；各按一个键是黄色。';

  @override
  String get letOtherPlayersMessageYou => '允許其他人發送私訊給您';

  @override
  String get receiveForumNotifications => '在論壇中被提及時接收通知';

  @override
  String get shareYourInsightsData => '顯示您的洞察數據';

  @override
  String get withNobody => '不顯示';

  @override
  String get withFriends => '好友';

  @override
  String get withEverybody => '所有人';

  @override
  String get kidMode => '兒童模式';

  @override
  String get kidModeIsEnabled => '已啟用兒童模式';

  @override
  String get kidModeExplanation => '考量安全，在兒童模式中，網站上全部的文字交流將會被關閉。開啟此模式來保護你的孩子及學生不被網路上的人傷害。';

  @override
  String inKidModeTheLichessLogoGetsIconX(String param) {
    return '在兒童模式下，Lichess的標誌會有一個$param圖示，讓你知道你的孩子是安全的。';
  }

  @override
  String get askYourChessTeacherAboutLiftingKidMode => '你的帳戶被管理，詢問你的老師解除兒童模式。';

  @override
  String get enableKidMode => '啟用兒童模式';

  @override
  String get disableKidMode => '停用兒童模式';

  @override
  String get security => '資訊安全相關設定';

  @override
  String get sessions => '裝置';

  @override
  String get revokeAllSessions => '登出所有裝置';

  @override
  String get playChessEverywhere => '隨處下棋！';

  @override
  String get everybodyGetsAllFeaturesForFree => '每個人都能免費使用所有功能';

  @override
  String get viewTheSolution => '看解答';

  @override
  String get noChallenges => '沒有挑戰。';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1主持$param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1加入$param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1對$param2按讚';
  }

  @override
  String get like => '點讚';

  @override
  String get liked => '已讚';

  @override
  String get quickPairing => '快速配對';

  @override
  String get lobby => '大廳';

  @override
  String get anonymous => '匿名用户';

  @override
  String yourScore(String param) {
    return '您的分數:$param';
  }

  @override
  String get language => '語言';

  @override
  String get allLanguages => '所有語言';

  @override
  String get background => '背景';

  @override
  String get theme => '主題背景';

  @override
  String get light => '亮';

  @override
  String get dark => '暗';

  @override
  String get picture => '圖片';

  @override
  String get deviceTheme => '設備主題';

  @override
  String get roundness => '弧度';

  @override
  String get backgroundImageUrl => '背景圖片網址：';

  @override
  String get board => '棋盤外觀';

  @override
  String get size => '大小';

  @override
  String get opacity => '透明度';

  @override
  String get brightness => '亮度';

  @override
  String get contrast => '對比度';

  @override
  String get hue => '色調';

  @override
  String get boardReset => '回復預設顏色設定';

  @override
  String get pieceSet => '棋子外觀設定';

  @override
  String get embedInYourWebsite => '嵌入您的網站';

  @override
  String get usernameAlreadyUsed => '該使用者名稱已被使用，請換一個試試！';

  @override
  String get usernamePrefixInvalid => '使用者名稱必須以字母開頭';

  @override
  String get usernameSuffixInvalid => '使用者名稱的結尾必須為字母或數字';

  @override
  String get usernameCharsInvalid => '使用者名稱只能包含字母、 數字、 底線和短劃線。';

  @override
  String get usernameUnacceptable => '無法套用此使用者名稱';

  @override
  String get playChessInStyle => '下棋也要穿得好看';

  @override
  String get chessBasics => '基本常識';

  @override
  String get coaches => '教練';

  @override
  String get invalidPgn => '無效的 PGN';

  @override
  String get invalidFen => '無效的 FEN';

  @override
  String get custom => '自訂設定';

  @override
  String get notifications => '通知';

  @override
  String notificationsX(String param1) {
    return '通知：$param1';
  }

  @override
  String yourRatingIsX(String param) {
    return '你的分數是$param';
  }

  @override
  String get practiceWithComputer => '和電腦練習';

  @override
  String anotherWasX(String param) {
    return '另一個是$param';
  }

  @override
  String bestWasX(String param) {
    return '最好的一步是$param';
  }

  @override
  String get youBrowsedAway => '您暫停了剛剛的進度';

  @override
  String get resumePractice => '繼續練習';

  @override
  String get drawByFiftyMoves => '對局因 50 步規則判和。';

  @override
  String get theGameIsADraw => '這是一場平局';

  @override
  String get computerThinking => '電腦運算中...';

  @override
  String get seeBestMove => '觀看最佳移動';

  @override
  String get hideBestMove => '隱藏最佳移動';

  @override
  String get getAHint => '得到提示';

  @override
  String get evaluatingYourMove => '分析您的移動';

  @override
  String get whiteWinsGame => '白方獲勝';

  @override
  String get blackWinsGame => '黑方獲勝';

  @override
  String get learnFromYourMistakes => '從您的失誤中學習';

  @override
  String get learnFromThisMistake => '從您的失誤中學習';

  @override
  String get skipThisMove => '跳過這一步';

  @override
  String get next => '下一個';

  @override
  String xWasPlayed(String param) {
    return '走了$param';
  }

  @override
  String get findBetterMoveForWhite => '找出白方的最佳著法';

  @override
  String get findBetterMoveForBlack => '找出黑方的最佳著法';

  @override
  String get resumeLearning => '繼續學習';

  @override
  String get youCanDoBetter => '還有更好的移動';

  @override
  String get tryAnotherMoveForWhite => '嘗試白方更好其他的著法';

  @override
  String get tryAnotherMoveForBlack => '嘗試黑方更好其他的著法';

  @override
  String get solution => '解決方案';

  @override
  String get waitingForAnalysis => '等待分析';

  @override
  String get noMistakesFoundForWhite => '沒有找到白方的失誤';

  @override
  String get noMistakesFoundForBlack => '沒有找到黑方的失誤';

  @override
  String get doneReviewingWhiteMistakes => '已完成觀看白方的失誤';

  @override
  String get doneReviewingBlackMistakes => '已完成觀看黑方的失誤';

  @override
  String get doItAgain => '再試一次';

  @override
  String get reviewWhiteMistakes => '複習白方失誤';

  @override
  String get reviewBlackMistakes => '複習黑方失誤';

  @override
  String get advantage => '優勢';

  @override
  String get opening => '開局';

  @override
  String get middlegame => '中場';

  @override
  String get endgame => '殘局';

  @override
  String get conditionalPremoves => '預設棋譜';

  @override
  String get addCurrentVariation => '加入現有變種';

  @override
  String get playVariationToCreateConditionalPremoves => '走一種變種以建立棋譜';

  @override
  String get noConditionalPremoves => '無預設棋譜';

  @override
  String playX(String param) {
    return '移動至$param';
  }

  @override
  String challengeX(String param) {
    return '挑戰 $param';
  }

  @override
  String get showUnreadLichessMessage => '你收到一個來自 Lichess 的私訊。';

  @override
  String get sorry => '抱歉：（';

  @override
  String get weHadToTimeYouOutForAWhile => '我們必須將您暫時封鎖';

  @override
  String get why => '為什麼？';

  @override
  String get pleasantChessExperience => '我們的目的在於維持良好的下棋環境';

  @override
  String get goodPractice => '為此，我們必須確保所有參與者都遵循良好做法';

  @override
  String get potentialProblem => '當檢測到不良行為時，我們將顯示此消息';

  @override
  String get howToAvoidThis => '如何避免這件事發生?';

  @override
  String get playEveryGame => '避免在棋局中任意退出';

  @override
  String get tryToWin => '試著在每個棋局裡獲勝(或至少平手)';

  @override
  String get resignLostGames => '投降（不要讓時間耗盡）';

  @override
  String get temporaryInconvenience => '我們對於給您帶來的不便深表歉意';

  @override
  String get wishYouGreatGames => '並祝您在 lichess.org 上玩得開心。';

  @override
  String get thankYouForReading => '感謝您的閱讀！';

  @override
  String get lifetimeScore => '帳戶總分';

  @override
  String get currentMatchScore => '現時的對局分數';

  @override
  String get agreementAssistance => '我同意我不會在比賽期間使用支援(從書籍、電腦運算、資料庫等等)';

  @override
  String get agreementNice => '我會一直尊重其他的玩家';

  @override
  String agreementMultipleAccounts(String param) {
    return '我同意我不會開設多個帳號(除了於$param列明的原因以外)';
  }

  @override
  String get searchOrStartNewDiscussion => '尋找或開始聊天';

  @override
  String get edit => '編輯';

  @override
  String get ultraBullet => 'UltraBullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Blitz';

  @override
  String get rapid => '快速模式';

  @override
  String get classical => '經典';

  @override
  String get ultraBulletDesc => '瘋狂速度模式：低於30秒';

  @override
  String get bulletDesc => '極快速模式：低於3分鐘';

  @override
  String get blitzDesc => '快速模式：3到8分鐘';

  @override
  String get rapidDesc => '一般模式：8到25分鐘';

  @override
  String get classicalDesc => '經典模式：25分鐘以上';

  @override
  String get correspondenceDesc => '通信模式：一天或好幾天一步';

  @override
  String get puzzleDesc => '西洋棋戰術教練';

  @override
  String get important => '重要';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return '您的問題可能已經有答案了$param1';
  }

  @override
  String get inTheFAQ => '在常見問答內';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return '舉報一位作弊或違反善良風俗的玩家，$param1';
  }

  @override
  String get useTheReportForm => '請填寫回報表單';

  @override
  String toRequestSupport(String param1) {
    return '$param1以獲取協助';
  }

  @override
  String get tryTheContactPage => '請到協助頁面';

  @override
  String makeSureToRead(String param1) {
    return '確保你已閱讀 $param1';
  }

  @override
  String get theForumEtiquette => '論壇禮儀';

  @override
  String get pleaseBeNiceInTheForum => '聊天時注意文明用語。';

  @override
  String get thisTopicIsArchived => '該討論已封存，不能再留言';

  @override
  String joinTheTeamXToPost(String param1) {
    return '請先加入$param1團隊，才能在這則討論裡發表留言';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1團隊';
  }

  @override
  String get youCannotPostYetPlaySomeGames => '您目前不能發表文章在論壇裡，先下幾盤棋吧!';

  @override
  String get subscribe => '訂閱';

  @override
  String get unsubscribe => '取消訂閱';

  @override
  String mentionedYouInX(String param1) {
    return '在「$param1」中提到了您。';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1 在「$param2」中提到了您。';
  }

  @override
  String invitedYouToX(String param1) {
    return '邀請您至「$param1」。';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1 邀請您至「$param2」。';
  }

  @override
  String get youAreNowPartOfTeam => '您現在是團隊的成員了。';

  @override
  String youHaveJoinedTeamX(String param1) {
    return '您已加入「$param1」。';
  }

  @override
  String get congratsYouWon => '恭喜，您贏了！';

  @override
  String gameVsX(String param1) {
    return '與$param1對局';
  }

  @override
  String resVsX(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String get lostAgainstTOSViolator => '你輸給了違反了服務條款的棋手';

  @override
  String refundXpointsTimeControlY(String param1, String param2) {
    return '退回 $param1 $param2 等級分。';
  }

  @override
  String get timeAlmostUp => '時間快到了！';

  @override
  String get clickToRevealEmailAddress => '[點擊以顯示電子郵件]';

  @override
  String get download => '下載';

  @override
  String get coachManager => '教練管理';

  @override
  String get streamerManager => '直播管理';

  @override
  String get cancelTournament => '取消錦標賽';

  @override
  String get tournDescription => '錦標賽敘述';

  @override
  String get tournDescriptionHelp => '有甚麼特別要告訴參賽者的嗎？盡量不要太長。可以使用 Markdown 網址 [name](https://url)。';

  @override
  String get ratedFormHelp => '比賽為積分賽\n會影響到棋手的積分';

  @override
  String get onlyMembersOfTeam => '只限隊員';

  @override
  String get noRestriction => '沒有限制';

  @override
  String get minimumRatedGames => '評分局遊玩次數下限';

  @override
  String get minimumRating => '評分下限';

  @override
  String get maximumWeeklyRating => '每週最高評分';

  @override
  String positionInputHelp(String param) {
    return '將一個有效的 FEN 貼上於此作為所有對局的起始位置。\n僅適用於標準西洋棋，對變種無效。\n你可以試用 $param 來生成 FEN，然後將其貼上到這裡。\n置空表示以預設位置開始比賽。';
  }

  @override
  String get cancelSimul => '取消車輪戰';

  @override
  String get simulHostcolor => '主持所執方';

  @override
  String get estimatedStart => '預計開始時間';

  @override
  String simulFeatured(String param) {
    return '展示在 $param';
  }

  @override
  String simulFeaturedHelp(String param) {
    return '在 $param 上向所有人展示您主持的車輪戰，對私人車輪戰無效。';
  }

  @override
  String get simulDescription => '車輪戰描述';

  @override
  String get simulDescriptionHelp => '有甚麼要告訴參賽者的嗎？';

  @override
  String get embedsAvailable => '貼上對局或學習章節網址來嵌入。';

  @override
  String get inYourLocalTimezone => '在您的時區內';

  @override
  String get tournChat => '錦標賽聊天室';

  @override
  String get noChat => '無聊天室';

  @override
  String get onlyTeamLeaders => '僅限各隊隊長';

  @override
  String get onlyTeamMembers => '僅限各隊伍';

  @override
  String get moveListNavigation => '着法列表導航';

  @override
  String get mouseTricks => '滑鼠功能';

  @override
  String get toggleLocalAnalysis => '切換本地計算機分析';

  @override
  String get toggleAllAnalysis => '切換所有(本地+服務器) 的電腦分析';

  @override
  String get playComputerMove => '走電腦推薦的最佳著法';

  @override
  String get analysisOptions => '分析局面';

  @override
  String get focusChat => '聚焦聊天';

  @override
  String get showHelpDialog => '顯示此說明欄';

  @override
  String get reopenYourAccount => '重新開啟帳戶';

  @override
  String get reopenYourAccountDescription => '如果你停用了自己的帳號，但是改變了心意，你有一次的機會可以拿回帳號。';

  @override
  String get emailAssociatedToaccount => '和此帳號相關的電子信箱';

  @override
  String get sentEmailWithLink => '我們已將網址寄送至你的信箱';

  @override
  String get tournamentEntryCode => '錦標賽參賽碼';

  @override
  String get hangOn => '等一下！';

  @override
  String gameInProgress(String param) {
    return '您正在與 $param 進行對局。';
  }

  @override
  String get abortTheGame => '中止本局';

  @override
  String get resignTheGame => '認輸';

  @override
  String get youCantStartNewGame => '輪到您行棋的時候，無法開始新的對局。';

  @override
  String get since => '自';

  @override
  String get until => '直到';

  @override
  String get lichessDbExplanation => '來自 Lichess 用戶的所有評分遊戲';

  @override
  String get switchSides => '更換所持顏色';

  @override
  String get closingAccountWithdrawAppeal => '關閉帳戶將會收回你的上訴';

  @override
  String get ourEventTips => '舉辦賽事的小建議';

  @override
  String get instructions => '說明';

  @override
  String get showMeEverything => '全部顯示';

  @override
  String get nothingToSeeHere => '目前這裡沒有什麼好看的。';

  @override
  String get stats => '統計';

  @override
  String get accessibility => '無障礙模式';

  @override
  String get enableBlindMode => '啟用視障模式';

  @override
  String get disableBlindMode => '關閉視障模式';

  @override
  String get copyToClipboard => '複製到剪貼簿';

  @override
  String get online => '在線';

  @override
  String get offline => '離線';

  @override
  String get search => '搜索';

  @override
  String get clearSearch => '清除搜索';

  @override
  String thereAreNoResultsForX(String param) {
    return '找不到符合「$param」的結果';
  }

  @override
  String get tags => '標籤';

  @override
  String get enPassant => '吃过路兵（是否開啟）';

  @override
  String get settings => '設置';

  @override
  String get verifyingYourDevice => '認證你的裝置……';

  @override
  String get chessOpenings => '棋局開局';

  @override
  String get boards => '棋盤';

  @override
  String get write => '撰寫';

  @override
  String get preview => '預覽';

  @override
  String get done => '完成';

  @override
  String opponentLeftCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您的對手已離開對局。您將在 $count 秒後獲勝。',
    );
    return '$_temp0';
  }

  @override
  String mateInXHalfMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count步內將死對手',
    );
    return '$_temp0';
  }

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次漏著',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次失誤',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次輕微失誤',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位棋手目前在線',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看所有$count盤棋',
    );
    return '$_temp0';
  }

  @override
  String ratingXOverYGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '積分 $count ( $param2 場對局)',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個書籤',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '評分每 $count 分鐘更新一次',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個題目',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '與您下過$count盤棋',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 場排位賽',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count局勝',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count局負',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count局和',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count下棋中',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '給對方加$count秒',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count錦標賽得分',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個研究',
    );
    return '$_temp0';
  }

  @override
  String nbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個進行的車輪戰棋局',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成至少 $count 場排位賽',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count $param2 排位賽',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你需要再下 $count 局 $param2 變體的排位賽',
    );
    return '$_temp0';
  }

  @override
  String needNbMoreGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您需要再完成 $count 場排位賽',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已導入$count盤棋局',
    );
    return '$_temp0';
  }

  @override
  String nbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位好友在線',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個關注者',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '關注$count人',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count場對局正在進行中',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多包含 $count 個字符',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位黑名單使用者',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個論壇貼文',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisWeek(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本周$count位棋手下了$param2模式的棋局',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '支援$count種語言！',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count秒前須下出第一步',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以省略$count個預走的棋步',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => '移動以開始';

  @override
  String get stormYouPlayTheWhitePiecesInAllPuzzles => '您將在所有謎題中執白';

  @override
  String get stormYouPlayTheBlackPiecesInAllPuzzles => '您將在所有謎題中執黑';

  @override
  String get stormPuzzlesSolved => '已解決題目！';

  @override
  String get stormNewDailyHighscore => '新的每日紀錄！';

  @override
  String get stormNewWeeklyHighscore => '新的每周紀錄！';

  @override
  String get stormNewMonthlyHighscore => '新的每月紀錄！';

  @override
  String get stormNewAllTimeHighscore => '新歷史紀錄！';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return '之前的最高紀錄：$param';
  }

  @override
  String get stormPlayAgain => '再玩一次';

  @override
  String stormHighscoreX(String param) {
    return '最高紀錄：$param';
  }

  @override
  String get stormScore => '得分';

  @override
  String get stormMoves => '走棋';

  @override
  String get stormAccuracy => '精準度';

  @override
  String get stormCombo => '連擊';

  @override
  String get stormTime => '時間';

  @override
  String get stormTimePerMove => '平均走棋時間';

  @override
  String get stormHighestSolved => '最難解決的題目';

  @override
  String get stormPuzzlesPlayed => '解決過的題目';

  @override
  String get stormNewRun => '新的一輪 （快捷鍵：空白鍵）';

  @override
  String get stormEndRun => '結束此輪 （快捷鍵：Enter 鍵）';

  @override
  String get stormHighscores => '最高紀錄';

  @override
  String get stormViewBestRuns => '顯示最佳的一輪';

  @override
  String get stormBestRunOfDay => '今日最佳的一輪';

  @override
  String get stormRuns => '輪';

  @override
  String get stormGetReady => '做好準備！';

  @override
  String get stormWaitingForMorePlayers => '等待更多玩家加入...';

  @override
  String get stormRaceComplete => '完賽！';

  @override
  String get stormSpectating => '觀戰中';

  @override
  String get stormJoinTheRace => '加入競賽！';

  @override
  String get stormStartTheRace => '開始比賽';

  @override
  String stormYourRankX(String param) {
    return '你的排名: $param';
  }

  @override
  String get stormWaitForRematch => '等候重賽';

  @override
  String get stormNextRace => '下一場競賽';

  @override
  String get stormJoinRematch => '再來一局';

  @override
  String get stormWaitingToStart => '等待開始';

  @override
  String get stormCreateNewGame => '開始新遊戲';

  @override
  String get stormJoinPublicRace => '加入公開比賽';

  @override
  String get stormRaceYourFriends => '和好友比賽';

  @override
  String get stormSkip => '跳過';

  @override
  String get stormSkipHelp => '每場賽可略一手棋';

  @override
  String get stormSkipExplanation => '跳過這一步來維持您的連擊紀錄！每次遊玩只能使用一次。';

  @override
  String get stormFailedPuzzles => '失敗的謎題';

  @override
  String get stormSlowPuzzles => '耗時謎題';

  @override
  String get stormSkippedPuzzle => '已跳過的謎題';

  @override
  String get stormThisWeek => '本星期';

  @override
  String get stormThisMonth => '本月';

  @override
  String get stormAllTime => '總計';

  @override
  String get stormClickToReload => '點擊以重新加載';

  @override
  String get stormThisRunHasExpired => '本輪已過期！';

  @override
  String get stormThisRunWasOpenedInAnotherTab => '本輪已經在另一個分頁中打開！';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count輪',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '玩了$count輪的$param2',
    );
    return '$_temp0';
  }

  @override
  String get streamerLichessStreamers => 'Lichess 實況主';

  @override
  String get studyPrivate => '私人的';

  @override
  String get studyMyStudies => '我的研究';

  @override
  String get studyStudiesIContributeTo => '我有貢獻的研究';

  @override
  String get studyMyPublicStudies => '我的公開研究';

  @override
  String get studyMyPrivateStudies => '我的私人研究';

  @override
  String get studyMyFavoriteStudies => '我最愛的研究';

  @override
  String get studyWhatAreStudies => '研究是什麼?';

  @override
  String get studyAllStudies => '所有研究';

  @override
  String studyStudiesCreatedByX(String param) {
    return '$param創建的研究';
  }

  @override
  String get studyNoneYet => '暫時沒有...';

  @override
  String get studyHot => '熱門的';

  @override
  String get studyDateAddedNewest => '新增日期(由新到舊)';

  @override
  String get studyDateAddedOldest => '新增日期(由舊到新)';

  @override
  String get studyRecentlyUpdated => '最近更新';

  @override
  String get studyMostPopular => '最受歡迎';

  @override
  String get studyAlphabetical => '按字母順序';

  @override
  String get studyAddNewChapter => '加入新章節';

  @override
  String get studyAddMembers => '新增成員';

  @override
  String get studyInviteToTheStudy => '邀請加入研究';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => '只邀請你所認識的人，以及願意積極投入的人來共同研究';

  @override
  String get studySearchByUsername => '透過使用者名稱搜尋';

  @override
  String get studySpectator => '觀眾';

  @override
  String get studyContributor => '共同研究者';

  @override
  String get studyLeaveTheStudy => '退出研究';

  @override
  String get studyYouAreNowAContributor => '你現在是一位研究者了';

  @override
  String get studyYouAreNowASpectator => '你現在是觀眾';

  @override
  String get studyPgnTags => 'PGN 標籤';

  @override
  String get studyLike => '喜歡';

  @override
  String get studyNewTag => '新標籤';

  @override
  String get studyCommentThisPosition => '對於目前局面的評論';

  @override
  String get studyCommentThisMove => '對於此棋步的評論';

  @override
  String get studyAnnotateWithGlyphs => '以圖形標註';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => '因為太短，所以此章節無法被分析';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => '只有研究專案編輯者才能要求電腦分析';

  @override
  String get studyMakeSureTheChapterIsComplete => '確認此章節已完成，您只能要求分析一次';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => '所有的SYNC成員處於相同局面';

  @override
  String get studyShareChanges => '向旁觀者分享這些變動並將其保留在伺服器中';

  @override
  String get studyPlaying => '下棋中';

  @override
  String get studyShowResults => '結果';

  @override
  String get studyShowEvalBar => '評估條';

  @override
  String get studyNext => '下一頁';

  @override
  String get studyShareAndExport => '分享 & 導出';

  @override
  String get studyCloneStudy => '複製';

  @override
  String get studyStudyPgn => '研究 PGN';

  @override
  String get studyChapterPgn => '章節PGN';

  @override
  String get studyCopyChapterPgn => '複製PGN';

  @override
  String get studyCopyRawChapterPgn => '複製純 PGN';

  @override
  String get studyDownloadGame => '下載棋局';

  @override
  String get studyStudyUrl => '研究連結';

  @override
  String get studyCurrentChapterUrl => '目前章節連結';

  @override
  String get studyStartAtInitialPosition => '從起始局面開始';

  @override
  String studyStartAtX(String param) {
    return '從$param開始';
  }

  @override
  String get studyEmbedInYourWebsite => '嵌入到您的網站或部落格';

  @override
  String get studyReadMoreAboutEmbedding => '閱讀更多與嵌入有關的內容';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => '只有公開的研究可以嵌入!';

  @override
  String get studyOpen => '打開';

  @override
  String studyXBroughtToYouByY(String param1, String param2) {
    return '$param1,由$param2提供';
  }

  @override
  String get studyStudyNotFound => '找無此研究';

  @override
  String get studyEditChapter => '編輯章節';

  @override
  String get studyNewChapter => '建立新章節';

  @override
  String studyImportFromChapterX(String param) {
    return '從 $param 導入';
  }

  @override
  String get studyOrientation => '視角';

  @override
  String get studyAnalysisMode => '分析模式';

  @override
  String get studyPinnedChapterComment => '置頂留言';

  @override
  String get studySaveChapter => '儲存章節';

  @override
  String get studyClearAnnotations => '清除註記';

  @override
  String get studyClearVariations => '清除變化';

  @override
  String get studyDeleteChapter => '刪除章節';

  @override
  String get studyDeleteThisChapter => '刪除此章節? 此動作將無法取消！';

  @override
  String get studyClearAllCommentsInThisChapter => '清除此章節中的所有註釋和圖形嗎？';

  @override
  String get studyRightUnderTheBoard => '棋盤下方';

  @override
  String get studyNoPinnedComment => '無';

  @override
  String get studyNormalAnalysis => '一般分析';

  @override
  String get studyHideNextMoves => '隱藏下一步';

  @override
  String get studyInteractiveLesson => '互動課程';

  @override
  String studyChapterX(String param) {
    return '章節$param';
  }

  @override
  String get studyEmpty => '空的';

  @override
  String get studyStartFromInitialPosition => '從起始局面開始';

  @override
  String get studyEditor => '編輯器';

  @override
  String get studyStartFromCustomPosition => '從自定的局面開始';

  @override
  String get studyLoadAGameByUrl => '以連結導入棋局';

  @override
  String get studyLoadAPositionFromFen => '透過FEN讀取局面';

  @override
  String get studyLoadAGameFromPgn => '以PGN文件導入棋局';

  @override
  String get studyAutomatic => '自動';

  @override
  String get studyUrlOfTheGame => '棋局連結，一行一個';

  @override
  String get studyCreateChapter => '建立章節';

  @override
  String get studyCreateStudy => '建立研究';

  @override
  String get studyEditStudy => '編輯此研究';

  @override
  String get studyVisibility => '權限';

  @override
  String get studyPublic => '公開的';

  @override
  String get studyUnlisted => '不公開';

  @override
  String get studyInviteOnly => '僅限邀請';

  @override
  String get studyAllowCloning => '可以複製';

  @override
  String get studyNobody => '没有人';

  @override
  String get studyOnlyMe => '僅自己';

  @override
  String get studyContributors => '貢獻者';

  @override
  String get studyMembers => '成員';

  @override
  String get studyEveryone => '所有人';

  @override
  String get studyEnableSync => '允許同步';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => '同步：讓所有人停留在同一個局面';

  @override
  String get studyNoLetPeopleBrowseFreely => '不同步：允許所有人自由進行瀏覽';

  @override
  String get studyPinnedStudyComment => '置頂研究留言';

  @override
  String get studyStart => '開始';

  @override
  String get studyClearChat => '清空對話紀錄';

  @override
  String get studyDeleteTheStudyChatHistory => '確定要清空課程對話紀錄嗎？此操作無法還原！';

  @override
  String get studyDeleteStudy => '刪除此研究';

  @override
  String studyConfirmDeleteStudy(String param) {
    return '你確定要刪除整個研究？此動作無法反悔。輸入研究名稱確認：$param';
  }

  @override
  String get studyWhereDoYouWantToStudyThat => '要從哪裡開始研究呢？';

  @override
  String get studyGoodMove => '好棋';

  @override
  String get studyBrilliantMove => '妙着';

  @override
  String get studyInterestingMove => '有趣的一着';

  @override
  String get studyDubiousMove => '值得商榷的一着';

  @override
  String get studyOnlyMove => '唯一著法';

  @override
  String get studyZugzwang => '等著';

  @override
  String get studyEqualPosition => '勢均力敵';

  @override
  String get studyUnclearPosition => '局勢不明';

  @override
  String get studyWhiteIsSlightlyBetter => '白方稍占優勢';

  @override
  String get studyBlackIsSlightlyBetter => '黑方稍占優勢';

  @override
  String get studyWhiteIsBetter => '白方占優勢';

  @override
  String get studyBlackIsBetter => '黑方占優勢';

  @override
  String get studyWhiteIsWinning => '白方要取得勝利了';

  @override
  String get studyBlackIsWinning => '黑方要取得勝利了';

  @override
  String get studyNovelty => '新奇的';

  @override
  String get studyDevelopment => '發展';

  @override
  String get studyInitiative => '佔據主動';

  @override
  String get studyAttack => '攻擊';

  @override
  String get studyCounterplay => '反擊';

  @override
  String get studyTimeTrouble => '時間壓力';

  @override
  String get studyWithCompensation => '優勢補償';

  @override
  String get studyWithTheIdea => '教科書式的';

  @override
  String get studyNextChapter => '下一章';

  @override
  String get studyPrevChapter => '上一章';

  @override
  String get studyStudyActions => '研討操作';

  @override
  String get studyTopics => '主題';

  @override
  String get studyMyTopics => '我的主題';

  @override
  String get studyPopularTopics => '熱門主題';

  @override
  String get studyManageTopics => '管理主題';

  @override
  String get studyBack => '返回';

  @override
  String get studyPlayAgain => '再玩一次';

  @override
  String get studyWhatWouldYouPlay => '你會在這個位置上怎麼走？';

  @override
  String get studyYouCompletedThisLesson => '恭喜！您完成了這個課程。';

  @override
  String studyPerPage(String param) {
    return '$param 每頁';
  }

  @override
  String get studyGetTheTour => '需要幫助？查看導覽！';

  @override
  String get studyWelcomeToLichessStudyTitle => '歡迎來到 Lichess 研究區！';

  @override
  String get studyBlackDefeatWhiteCanNotWin => '黑敗，但白無法取勝';

  @override
  String studyNbChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '第$count章',
    );
    return '$_temp0';
  }

  @override
  String studyNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count對局',
    );
    return '$_temp0';
  }

  @override
  String studyNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位成員',
    );
    return '$_temp0';
  }

  @override
  String get teamTeam => '團隊';

  @override
  String get teamIncorrectEntryCode => '輸入代碼不正確。';

  @override
  String teamBattleOfNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 隊之間的戰鬥',
    );
    return '$_temp0';
  }

  @override
  String teamNbLeadersPerTeam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每隊 $count 個隊長',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => '兩步驟驗證';

  @override
  String get tfaAuthenticationCode => '驗證碼';

  @override
  String get tfaOpenTwoFactorApp => '開啟您裝置上的雙重要素驗證應用程式，即可檢視驗證碼並驗證您的帳號';

  @override
  String get timeagoJustNow => '剛剛';

  @override
  String get timeagoRightNow => '正在進行';

  @override
  String get timeagoCompleted => '已結束';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count秒後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個月後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年後',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分鐘前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個月前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '還剩 $count 分鐘',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '還剩 $count 小時',
    );
    return '$_temp0';
  }

  @override
  String get ublogCommunity => '社群';

  @override
  String ublogXBlog(String param) {
    return '$param的部落格';
  }

  @override
  String get ublogLatestBlogPosts => '最新的部落格';

  @override
  String get variantStandard => '標準';

  @override
  String get variantStandardTitle => '標準西洋棋規則（國際棋聯）';

  @override
  String get variantChess960 => 'Chess960';

  @override
  String get variantChess960Title => '棋子的初始排列順序為隨機產生。';

  @override
  String get variantKingOfTheHill => '山丘之王';

  @override
  String get variantKingOfTheHillTitle => '將國王移至中心即可獲勝。';

  @override
  String get variantThreeCheck => '三將';

  @override
  String get variantThreeCheckTitle => '將軍對手 3 次即可獲勝。';

  @override
  String get variantAntichess => '有子必吃（反西洋棋）';

  @override
  String get variantAntichessTitle => '失去所有棋子（或被逼和）即可獲勝。';

  @override
  String get variantAtomic => '原子棋';

  @override
  String get variantAtomicTitle => '炸毀對手的國王即可獲勝。';

  @override
  String get variantHorde => '部落棋';

  @override
  String get variantHordeTitle => '一方擁有大量的兵，另一方則擁有標準陣容。';

  @override
  String get variantRacingKings => '競速棋';

  @override
  String get variantRacingKingsTitle => '將國王移至棋盤的另一端即可獲勝。';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => '除了移動棋子以外，也可將吃掉的棋子打入回盤面。';

  @override
  String get variantFromPosition => '自定義局面';

  @override
  String get variantFromPositionTitle => '從自訂局面開始的標準西洋棋';
}
