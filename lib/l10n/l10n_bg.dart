// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get mobileAcceptDraw => 'Accept draw?';

  @override
  String get mobileAccount => 'Профил';

  @override
  String get mobileAccountPreferences => 'Предпочитания за акаунта';

  @override
  String get mobileAccountPreferencesHelp => 'Тези предпочитания се прилагат към вашия Lichess акаунт и ще се използват на всички устройства.';

  @override
  String get mobileAddToStudy => 'Add to study';

  @override
  String get mobileAllGames => 'Всички игри';

  @override
  String get mobileAllowTakebacksAndHints => 'Allow takebacks and hints';

  @override
  String get mobileAppLogs => 'App logs';

  @override
  String get mobileAmoledBlack => 'Amoled black';

  @override
  String get mobileAreYouSure => 'Сигурни ли сте?';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Are you sure you want to download the NNUE file ($param)?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Board position in landscape mode';

  @override
  String get mobileBoardSettings => 'Настройки на дъската';

  @override
  String get mobileBronsteinDelay => 'Bronstein delay';

  @override
  String get mobileCancelTakebackOffer => 'Отмени предложението за връщане на хода';

  @override
  String get mobileChallengeCreated => 'Предизвикателството е създадено: Ще получите известие, когато партията започне.\nМожете да го отворите от началния раздел.';

  @override
  String get mobileChallengeFromPosition => 'Challenge from position';

  @override
  String get mobileChapterName => 'Chapter Name';

  @override
  String get mobileChessEngine => 'Chess engine';

  @override
  String get mobileChooseCustomBackground => 'Choose a custom background';

  @override
  String get mobileClearButton => 'Изчисти';

  @override
  String get mobileClearMoves => 'Clear moves';

  @override
  String get mobileCodeExpiresMessage => 'The code expires after 5 minutes and can only be used once.';

  @override
  String get mobileCodeFieldLabel => 'Code';

  @override
  String mobileCodeLengthMessage(String param) {
    return 'The code is $param characters long.';
  }

  @override
  String get mobileCopied => 'Copied.';

  @override
  String get mobileCorrespondenceClearSavedMove => 'Изчисти запазения ход';

  @override
  String get mobileCustomizeButton => 'Настройки';

  @override
  String get mobileCustomizeHomeTip => 'Съвет: Можете да добавите още уиджети към началния екран или да премахнете тези, които не ви трябват!';

  @override
  String get mobileCustomizeHomeTipDismiss => 'Затвори';

  @override
  String get mobileDeleteAllLogsConfirmation => 'Do you want to delete all logs?';

  @override
  String get mobileDangerZone => 'Danger zone';

  @override
  String get mobileDeleteYourAccount => 'Delete your account';

  @override
  String get mobileDisplayModeCompact => 'Компактен';

  @override
  String get mobileDisplayModeDetailed => 'Подробен';

  @override
  String get mobileDoYouAcceptChallenge => 'Do you accept the challenge?';

  @override
  String get mobileDownloadMyGames => 'Download my games';

  @override
  String get mobileFeedbackButton => 'Отзиви';

  @override
  String get mobileFilters => 'Filters';

  @override
  String get mobileFlipClock => 'Flip clock';

  @override
  String get mobileFlipPiecesAfterMove => 'Flip pieces and opponent info after move';

  @override
  String get mobileGetFeedbackOnMoves => 'Get feedback on your moves';

  @override
  String mobileGoodDay(String param) {
    return 'Добър ден, $param';
  }

  @override
  String get mobileGoodDayWithoutName => 'Добър ден';

  @override
  String mobileGoodEvening(String param) {
    return 'Добър вечер, $param';
  }

  @override
  String get mobileGoodEveningWithoutName => 'Добър вечер';

  @override
  String get mobileGoodMoveButThereIsBetter => 'Good move, but there\'s better';

  @override
  String get mobileHello => 'Hello';

  @override
  String get mobileHomeTab => 'Начало';

  @override
  String get mobileHttpLogs => 'Network logs';

  @override
  String mobileIfAccountMatchesCodeSent(String param1, String param2) {
    return 'If an account matches $param1, a $param2 character code was sent to it. Check your inbox and enter the code below.';
  }

  @override
  String get mobileInvalidOrExpiredLoginCode => 'This code is invalid or has expired.';

  @override
  String get mobileLocalDatabaseSize => 'Local database size';

  @override
  String get mobileMoveOnRelease => 'Move on release';

  @override
  String get mobileMoveOnReleaseSubtitle => 'When moving a piece by tapping, the move is made when you lift your finger, letting you slide to change the destination square.';

  @override
  String get mobileMustBeLoggedIn => 'Влезте в профила си, за да видите страницата.';

  @override
  String get mobileNbOfflinePuzzles => 'Offline puzzles';

  @override
  String get mobileNewGame => 'Нова партия';

  @override
  String get mobileNextMistake => 'Next mistake';

  @override
  String get mobileNoSearchResults => 'Няма резултати';

  @override
  String get mobileNotFollowingAnyUser => 'Все още не следвате никого.';

  @override
  String get mobileOkButton => 'ОК';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'Дебютният справочник не е достъпен офлайн.';

  @override
  String get mobileOrImportPgnFile => 'Или зареди PGN файл';

  @override
  String get mobileOverTheBoard => 'Двама над дъската';

  @override
  String get mobilePasteFromClipboard => 'Paste from clipboard';

  @override
  String get mobilePerfShortAntichess => 'Antichess';

  @override
  String get mobilePerfShortAtomic => 'Atomic';

  @override
  String get mobilePerfShortBlitz => 'Blitz';

  @override
  String get mobilePerfShortBullet => 'Bullet';

  @override
  String get mobilePerfShortChess960 => '960';

  @override
  String get mobilePerfShortClassical => 'Classical';

  @override
  String get mobilePerfShortCorrespondence => 'Corresp.';

  @override
  String get mobilePerfShortCrazyhouse => 'Crazy';

  @override
  String get mobilePerfShortFromPosition => 'From Pos.';

  @override
  String get mobilePerfShortHorde => 'Horde';

  @override
  String get mobilePerfShortKingOfTheHill => 'KotH';

  @override
  String get mobilePerfShortPuzzle => 'Задача';

  @override
  String get mobilePerfShortRacingKings => 'Racing';

  @override
  String get mobilePerfShortRapid => 'Rapid';

  @override
  String get mobilePerfShortThreeCheck => '3check';

  @override
  String get mobilePerfShortUltraBullet => 'Ultra';

  @override
  String get mobilePgnCopied => 'PGN copied.';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return 'Играчи с „$param“ в името';
  }

  @override
  String get mobilePositionLeft => 'Вляво';

  @override
  String get mobilePositionRight => 'Вдясно';

  @override
  String get mobilePracticeMode => 'Practice mode';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Увеличаване на местената фигура';

  @override
  String get mobilePreviousPage => 'Предишна';

  @override
  String get mobilePuzzleHistoryDescription => 'Review your past puzzle attempts.';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'Искате ли да прекратите този опит?';

  @override
  String get mobilePuzzleStormFilterNothingToShow => 'Няма нищо за показване, моля, променете филтрите';

  @override
  String get mobilePuzzleStormNothingToShow => 'Няма нищо за показване. Изиграйте няколко сесии на Puzzle Storm.';

  @override
  String get mobilePuzzleStormSubtitle => 'Решете колкото можете повече задачи за 3 минути.';

  @override
  String get mobilePuzzleThemesSubtitle => 'Решавайте задачи от любимите ви дебюти или изберете друга тема.';

  @override
  String get mobilePuzzlesTab => 'Задачи';

  @override
  String get mobileRateThisApp => 'Rate this app';

  @override
  String get mobileRecentSearches => 'Последни търсения';

  @override
  String get mobileRemoveBookmark => 'Премахни отметка';

  @override
  String get mobileSelectAStudy => 'Select a study';

  @override
  String get mobileSendMeACode => 'Send me a code';

  @override
  String get mobileServerAnalysis => 'Сървърен анализ';

  @override
  String get mobileSettingsClockPosition => 'Позиция на часовника';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Настройки';

  @override
  String get mobileSettingsDraggedPieceTarget => 'Цел на местената фигура';

  @override
  String get mobileSettingsDraggedTargetCircle => 'Кръг';

  @override
  String get mobileSettingsDraggedTargetSquare => 'Квадрат';

  @override
  String get mobileSettingsDrawnShapeColor => 'Drawn shape color';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'This color is used for shapes drawn by hand using two fingers.';

  @override
  String get mobileSettingsHomeWidgets => 'Уиджети на началния екран';

  @override
  String get mobileSettingsImmersiveMode => 'Режим „Цял екран“';

  @override
  String get mobileSettingsImmersiveModeSubtitle => 'Скрий интерфейса по време на игрите. Използвайте това, ако системната навигация по краищата на екрана ви пречи.';

  @override
  String get mobileSettingsMaterialDifferenceCapturedPieces => 'Взети фигури';

  @override
  String get mobileSettingsPickAnImage => 'Избери изображение';

  @override
  String get mobileSettingsPickAnImageBlur => 'Замъгли изображението';

  @override
  String get mobileSettingsPickAnImageHelp => 'Личният фон работи само в тъмен режим. Препоръчва се тъмно изображение.';

  @override
  String get mobileSettingsPickAnImageHideBoard => 'Скрий дъската';

  @override
  String get mobileSettingsPickAnImageShowBoard => 'Покажи дъската';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Плъзнете за преглед на други фонове';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Докосване или плъзгане';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Докосване на две полета';

  @override
  String get mobileSettingsPreferencesSaved => 'Your preferences have been saved in your Lichess account. They will be synchronized across all your devices.';

  @override
  String get mobileSettingsShapeDrawing => 'Рисуване на фигури';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Рисувайте фигури с два пръста: задръжте единия върху празно поле и плъзнете другия.';

  @override
  String get mobileSettingsShowBorder => 'Покажи рамката';

  @override
  String get mobileSettingsTouchFeedback => 'Вибрация при докосване';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Когато е активирано, устройството ще вибрира за кратко при местене или вземане на фигура.';

  @override
  String get mobileShare => 'Share';

  @override
  String get mobileShareChallengeUrl => 'Share challenge URL';

  @override
  String get mobileShareGamePGN => 'Сподели PGN';

  @override
  String get mobileShareGameURL => 'Сподели URL';

  @override
  String get mobileShareLocalAnalysisPgn => 'Share local analysis PGN';

  @override
  String get mobileSharePositionAsFEN => 'Сподели FEN';

  @override
  String get mobileSharePuzzle => 'Сподели тази задача';

  @override
  String get mobileShowComments => 'Покажи коментарите';

  @override
  String get mobileShowEngineLines => 'Show engine lines';

  @override
  String get mobileShowEvaluationGauge => 'Show evaluation gauge';

  @override
  String get mobileShowResult => 'Покажи резултата';

  @override
  String get mobileSignInWithBrowser => 'Sign in with the browser';

  @override
  String get mobileSignInWithEmail => 'Sign in with an email';

  @override
  String get mobileSimpleDelay => 'Simple delay';

  @override
  String get mobileSmallBoard => 'Small board';

  @override
  String get mobileSomethingWentWrong => 'Възникна грешка.';

  @override
  String get mobileSortFriends => 'Sort friends';

  @override
  String get mobileStopShowingThreat => 'Скрий заплахата';

  @override
  String get mobileSystemColors => 'Системни цветове';

  @override
  String get mobileTablebaseOffline => 'Tablebase is not available offline.';

  @override
  String get mobileTheme => 'Тема';

  @override
  String get mobileToBeAnnounced => 'To be announced';

  @override
  String get mobileTooManyLoginAttempts => 'Too many attempts. Please try again later.';

  @override
  String get mobileTournamentCompleted => 'Приключили';

  @override
  String get mobileTournamentJumpToMyPage => 'Към моята страница';

  @override
  String mobileUnsupportedVariant(String param) {
    return 'Вариант $param не се поддържа в тази версия.';
  }

  @override
  String get mobileUseSymmetricPieces => 'Use symmetric pieces';

  @override
  String get mobileViewGame => 'Цялата партия';

  @override
  String get mobileViewLicenses => 'View licences';

  @override
  String get mobileWaitingForOpponentToJoin => 'Изчакване на противник...';

  @override
  String get mobileWatchTab => 'Гледай';

  @override
  String get mobileWeWillEmailYouCode => 'We will email you a code to sign in with.';

  @override
  String get mobileYouCannotChallengeYourself => 'You cannot challenge yourself';

  @override
  String get activityActivity => 'Дейност';

  @override
  String get activityHostedALiveStream => 'Стартира предаване на живо';

  @override
  String activityRankedInSwissTournament(String param1, String param2) {
    return 'Рейтинг #$param1 от $param2';
  }

  @override
  String get activitySignedUp => 'Регистрира се в lichess.org';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Подкрепи lichess.org за $count месеца като $param2',
      one: 'Подкрепи lichess.org за $count месец като $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPracticedNbPositions(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Упражнил $count позиции на $param2',
      one: 'Упражнил $count позиция на $param2',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Реши $count тактически пъзела',
      one: 'Реши $count тактически пъзел',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изиграл $count $param2 игри',
      one: 'Изигра $count $param2 игра',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Публикувал $count съобщения в $param2',
      one: 'Публикува $count съобщение в $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изигра $count хода',
      one: 'Изигра $count ход',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'в $count кореспондентски игри',
      one: 'в $count кореспондентска игра',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завършил $count кореспондентни игри',
      one: 'Завърши $count кореспондентна игра',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbVariantGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изиграни $count $param2 кореспондентски игри',
      one: 'Изиграна $count $param2 кореспондентска игра',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Следва $count играчи',
      one: 'Последва $count играч',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Прибави $count нови последователи',
      one: 'Прибави $count нов последовател',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Домакин на $count шахматни сеанса',
      one: 'Бе домакин на $count шахматен сеанс',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Участва в $count шахматни сеанса',
      one: 'Участва в $count шахматен сеанс',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Създаде $count нови проучвания',
      one: 'Създаде $count ново проучване',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Участва в $count турнира',
      one: 'Участва в $count турнир',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param2, String param3, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#$count място (горен $param2%) с $param3 игра в $param4',
      one: '#$count място (топ $param2%) с $param3 игра в $param4',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbSwissTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Участва в $count турнира по швейцарската система',
      one: 'Участва в $count турнир по швейцарската система',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Присъедини се в $count отбори',
      one: 'Присъедини се в $count отбор',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Арена';

  @override
  String get arenaArenaTournaments => 'Арена турнири';

  @override
  String get arenaIsItRated => 'С рейтинг ли е?';

  @override
  String get arenaWillBeNotified => 'Ще бъдете уведомени когато турнирът започне, така че е безопасно да се играе в друг раздел докато чакате.';

  @override
  String get arenaIsRated => 'Този турнир ще се отрази на вашия рейтинг.';

  @override
  String get arenaIsNotRated => 'Този турнир *не* е с рейтинг *няма* да промени рейтинга Ви.';

  @override
  String get arenaSomeRated => 'Някои от турнирите могат да се отразят на Вашия рейтинг.';

  @override
  String get arenaHowAreScoresCalculated => 'Как се изчисляват резултатите?';

  @override
  String get arenaHowAreScoresCalculatedAnswer => 'Всяка победа носи 2 точки, реми - 1 точка, а загуба - 0 точки.\nПри две последователни победи ще започнете поредица от удвояване на точките, означена с икона на пламъче.\nСледващите игри ще продължат да дават двойно повече точки до първата партия, в която не успеете да спечелите.\nТова означава, че всяка победа от поредицата ще води 4 точки, ремито - 2, а загубата ще остане 0.\n\nНапример две победи, последвани от равенство, ще носят 6 точки: 2 + 2 + (2 x 1)';

  @override
  String get arenaBerserk => 'Берсерк арена';

  @override
  String get arenaBerserkAnswer => 'Когато играч натисне Берсерк бутона в началото на играта ще загуби половината от времето си, но победата ще му донесе една допълнителна точка.\n\nБерсерк също така изключва добавеното време за ход (1+2 е изключение, което става 1+0).\n\nБерсерк не съществува за игри с нулево начално време (0+1, 0+2).\n\nБерсерк важи само ако партията бъде спечелена с поне 7 хода.';

  @override
  String get arenaHowIsTheWinnerDecided => 'Как се определя победителят?';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'Играчът/ите с най-много точки в края на турнирното време ще бъде обявен(и) за победител(и).';

  @override
  String get arenaHowArePlayersPaired => 'How are players paired?';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'В началото на турнира играчите са съчетани един с друг спрямо рейтинга си.\nКогато приключите игра от турнира, се върнете в турнирното лоби - ще бъдете съчетани с играч, близък до Вашият рейтинг. Това осигурява минимално време за чакане, но има вероятност да не се сблъскате с всеки играч в турнира.\nИграйте бързо, за да имате време за повече игри и за да печелите повече точки.';

  @override
  String get arenaHowDoesItEnd => 'Как свършва турнирът?';

  @override
  String get arenaHowDoesItEndAnswer => 'Турнирът има часовник за обратно броене. Когато той достигне нула, класирането се замразява и победителят бива провъзгласен. Незавършените игри в края на турнира трябва да приключат, но те няма да се броят за турнира.';

  @override
  String get arenaOtherRules => 'Други важни правила';

  @override
  String get arenaThereIsACountdown => 'Имате ограничено време за първия Ви ход. Ако не направите ход преди да изтече времето, ще загубите партията.';

  @override
  String get arenaThisIsPrivate => 'Това е частен турнир';

  @override
  String arenaShareUrl(String param) {
    return 'Споделете този URL, за да поканите някого: $param';
  }

  @override
  String arenaDrawStreakStandard(String param) {
    return 'Поредица от ремита: Когато играч има последователни ремита в дадена арена, само първото реми ще ви даде точка, или ремитата, които продължават повече от $param хода в стандартни игри. Серията от ремита може да бъде прекъсната само от победа, а не от загуба или равенство.';
  }

  @override
  String get arenaDrawStreakVariants => 'Минималната продължителност на играта, при която се присъждат точки за игра завършила реми, е различна в различните варианти. В таблицата по-долу е посочена продължителността за всеки вариант.';

  @override
  String get arenaVariant => 'Вариант';

  @override
  String get arenaMinimumGameLength => 'Минимален брой ходове';

  @override
  String get arenaHistory => 'История на арената';

  @override
  String get arenaNewTeamBattle => 'Нова отборна битка';

  @override
  String get arenaStartDate => 'Start date';

  @override
  String get arenaEntryConditions => 'Entry conditions';

  @override
  String get arenaCustomStartDate => 'Начална дата';

  @override
  String get arenaCustomStartDateHelp => 'Във Вашата времева зона. Това ще замени настройката \"Време до началото на турнира\"';

  @override
  String get arenaAllowBerserk => 'Позволи Берсерк';

  @override
  String get arenaAllowBerserkHelp => 'Позволете на играчите печелят допълнителна точка ако намалят времето си наполовина';

  @override
  String get arenaAllowChatHelp => 'Позволи на играчите да обсъждат в чата';

  @override
  String get arenaArenaStreaks => 'Поредици в арената';

  @override
  String get arenaArenaStreaksHelp => 'След 2 победи, всяка последователна победа носи 4 точки вместо 2.';

  @override
  String get arenaNoBerserkAllowed => 'No Berserk allowed';

  @override
  String get arenaNoArenaStreaks => 'No Arena streaks';

  @override
  String get arenaAveragePerformance => 'Средна производителност';

  @override
  String get arenaAverageScore => 'Среден резултат';

  @override
  String get arenaMyTournaments => 'Моите турнири';

  @override
  String get arenaEditTournament => 'Редактиране на турнира';

  @override
  String get arenaEditTeamBattle => 'Редактирай отборната битка';

  @override
  String get arenaDefenderLabel => 'Defender:';

  @override
  String get arenaPickYourTeam => 'Изберете отбора си';

  @override
  String get arenaWhichTeamWillYouRepresentInThisBattle => 'Кой отбор ще представлявате в тази битка?';

  @override
  String get arenaYouMustJoinOneOfTheseTeamsToParticipate => 'Трябва да се присъедините към един от тези отбори, за да участвате!';

  @override
  String get arenaCreated => 'Създадено';

  @override
  String get arenaRecentlyPlayed => 'Изиграни наскоро';

  @override
  String get arenaBestResults => 'Най-добри резултати';

  @override
  String get arenaTournamentStats => 'Статистика от турнира';

  @override
  String get arenaRankAverageHelp => 'Your rank average represents your typical finishing position, relative to the total number of players in each tournament.\nThis is a measure of your tournament placement, not your general rating.\n\nFor example, a rank average of 3% means you typically finish in the top 3% (such as 30th place out of 1,000 players).';

  @override
  String get arenaMedians => 'медиани';

  @override
  String arenaAllAveragesAreX(String param) {
    return 'Всички средни стойности на тази страница са $param.';
  }

  @override
  String get arenaTotal => 'Общо';

  @override
  String get arenaPointsAvg => 'Среднени точки';

  @override
  String get arenaPointsSum => 'Сума на точките';

  @override
  String get arenaRankAvg => 'Среднен рейтинг';

  @override
  String get arenaTournamentWinners => 'Победители в турнира';

  @override
  String get arenaTournamentShields => 'Турнирни щитове';

  @override
  String get arenaOnlyTitled => 'Само титулувани играчи';

  @override
  String get arenaOnlyTitledHelp => 'Изисквайте официално звание за участие в турнира';

  @override
  String get arenaTournamentPairingsAreNowClosed => 'Жребият за турнира вече е приключен.';

  @override
  String get arenaBerserkRate => 'Процент берсерк';

  @override
  String get arenaLeaguesAndStreamerBattles => 'Leagues & Streamer Battles';

  @override
  String get arenaAllowBotAccounts => 'Allow bot accounts';

  @override
  String arenaAllowBotAccountsDescription(String param) {
    return 'Let <a href=\'$param\' target=\'_blank\'>bots</a> join the tournament and play with their engines. This often repels human players.';
  }

  @override
  String arenaDrawingWithinNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Реми в първите $count хода няма да добави точки на никой от играчите.',
      one: 'Реми в първия $count ход няма да добави точки на никой от играчите.',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Преглед на всички $count отбора',
      one: 'Преглед на отбора',
    );
    return '$_temp0';
  }

  @override
  String get broadcastBroadcasts => 'Излъчвания';

  @override
  String get broadcastMyBroadcasts => 'Моите излъчвания';

  @override
  String get broadcastLiveBroadcasts => 'Турнирни излъчвания на живо';

  @override
  String get broadcastBroadcastCalendar => 'Календар на излъчванията';

  @override
  String get broadcastNewBroadcast => 'Ново излъчване на живо';

  @override
  String get broadcastSubscribedBroadcasts => 'Излъчвания, които следя';

  @override
  String get broadcastAboutBroadcasts => 'Относно излъчванията';

  @override
  String get broadcastHowToUseLichessBroadcasts => 'Как да използвате излъчванията в Lichess.';

  @override
  String get broadcastTheNewRoundHelp => 'Членовете и сътрудниците в новия кръг ще бъдат същите като в предишния.';

  @override
  String get broadcastAddRound => 'Добавяне на кръг';

  @override
  String get broadcastOngoing => 'Текущи';

  @override
  String get broadcastUpcoming => 'Предстоящи';

  @override
  String get broadcastRoundName => 'Име на кръга';

  @override
  String get broadcastTournamentName => 'Име на турнира';

  @override
  String get broadcastTournamentDescription => 'Кратко описание на турнира';

  @override
  String get broadcastFullDescription => 'Пълно описание на турнира';

  @override
  String broadcastFullDescriptionHelp(String param1, String param2) {
    return 'Незадължително дълго описание на турнира. $param1 е на разположение. Дължината трябва да бъде по-малка от $param2 знака.';
  }

  @override
  String get broadcastSourceSingleUrl => 'URL на PGN източника';

  @override
  String get broadcastSourceUrlHelp => 'Уебадресът, който Lichess ще проверява за опресняване на PGN данните. Той трябва да е публично достъпен в интернет.';

  @override
  String get broadcastSourceGameIds => 'До 64 идентификатора на партии в Lichess, разделени с интервали.';

  @override
  String broadcastStartDateTimeZone(String param) {
    return 'Начална дата в местната часова зона на турнира: $param';
  }

  @override
  String get broadcastStartDateHelp => 'По избор, ако знаете кога започва събитието';

  @override
  String get broadcastCurrentGameUrl => 'URL на настоящата партия';

  @override
  String get broadcastDownloadAllRounds => 'Изтегляне на всички кръгове';

  @override
  String get broadcastShareThisBroadcastByUrl => 'Share this broadcast by URL';

  @override
  String get broadcastDownloadPgn => 'Download PGN';

  @override
  String get broadcastResetRound => 'Нулиране на този кръг';

  @override
  String get broadcastDeleteRound => 'Изтриване на този кръг';

  @override
  String get broadcastPermanentlyDeleteRound => 'Permanently delete this round and all its games?';

  @override
  String get broadcastDeleteAllGamesOfThisRound => 'Изтриване на този кръг и всички партии в него. Източникът трябва да е активен, за да можете да ги възстановите.';

  @override
  String get broadcastEditRoundStudy => 'Редактиране на студията за кръга';

  @override
  String get broadcastDeleteTournament => 'Изтриване на този турнир';

  @override
  String get broadcastPermanentlyDeleteTournament => 'Permanently delete this tournament, including all rounds and games?';

  @override
  String get broadcastShowScores => 'Резултати на играчите от изиграните партии';

  @override
  String get broadcastReplacePlayerTags => 'По избор: промяна на имената на играчите, рейтингите и титлите';

  @override
  String get broadcastFideFederations => 'ФИДЕ федерации';

  @override
  String get broadcastTop10Rating => 'Топ 10 по рейтинг';

  @override
  String get broadcastFidePlayers => 'ФИДЕ играчи';

  @override
  String get broadcastFidePlayerNotFound => 'Не е намерен ФИДЕ играч';

  @override
  String get broadcastFideProfile => 'ФИДЕ профил';

  @override
  String get broadcastFederation => 'Федерация';

  @override
  String get broadcastAge => 'Възраст';

  @override
  String get broadcastUnrated => 'Без рейтинг';

  @override
  String get broadcastRecentTournaments => 'Скорошни турнири';

  @override
  String get broadcastOpenLichess => 'Отваряне в Lichess';

  @override
  String get broadcastTeams => 'Отбори';

  @override
  String get broadcastBoards => 'Дъски';

  @override
  String get broadcastOverview => 'Общ преглед';

  @override
  String get broadcastSubscribeTitle => 'Абонирайте се за известия при началото на всеки кръг. Можете да превключите звуковите и насочените известията за излъчванията в настройките на профила си.';

  @override
  String get broadcastUploadImage => 'Качване на изображение за турнира';

  @override
  String get broadcastNoBoardsYet => 'Няма добавени дъски. Те ще се появят веднага щом бъдат качени партии.';

  @override
  String get broadcastNoPlayersYet => 'No players yet. They will appear once games are uploaded.';

  @override
  String broadcastBoardsCanBeLoaded(String param) {
    return 'Дъските могат да бъдат заредени чрез източник или чрез $param';
  }

  @override
  String broadcastStartsAfter(String param) {
    return 'Започва след $param';
  }

  @override
  String get broadcastStartVerySoon => 'Излъчването ще започне съвсем скоро.';

  @override
  String get broadcastNotYetStarted => 'Излъчването още не е започнало.';

  @override
  String get broadcastOfficialWebsite => 'Официален уебсайт';

  @override
  String get broadcastOfficialStandings => 'Официално класиране';

  @override
  String get broadcastRegulations => 'Регламенти';

  @override
  String broadcastIframeHelp(String param) {
    return 'Още опции на страницата за $param';
  }

  @override
  String get broadcastWebmastersPage => 'уебмастърите';

  @override
  String get broadcastEmbedThisBroadcast => 'Вграждане на това излъчване във вашия уебсайт';

  @override
  String get broadcastRatingDiff => 'Разлика в рейтинга';

  @override
  String get broadcastGamesThisTournament => 'Партии в този турнир';

  @override
  String get broadcastScore => 'Резултат';

  @override
  String get broadcastStandingsDisclaimer => 'Класирането се изчислява на базата на предаваните партии и може да се различава от официалните резултати.';

  @override
  String get broadcastAllTeams => 'Всички отбори';

  @override
  String get broadcastTournamentFormat => 'Формат на турнира';

  @override
  String get broadcastTournamentLocation => 'Място на турнира';

  @override
  String get broadcastTopPlayers => 'Най-добрите играчи';

  @override
  String get broadcastTimezone => 'Часова зона';

  @override
  String get broadcastFideRatingCategory => 'Рейтингова категория на ФИДЕ';

  @override
  String get broadcastOptionalDetails => 'Допълнителни подробности';

  @override
  String get broadcastPastBroadcasts => 'Минали излъчвания';

  @override
  String get broadcastAllBroadcastsByMonth => 'Вижте всички излъчвания по месеци';

  @override
  String get broadcastBackToLiveMove => 'Назад към хода на живо';

  @override
  String get broadcastSinceHideResults => 'Тъй като сте избрали да скриете резултатите, всички дъски за предварителен преглед са празни, за да се избегнат разкрития.';

  @override
  String get broadcastLiveboard => 'Дъска на живо';

  @override
  String get broadcastCommunityBroadcast => 'Излъчване от общността';

  @override
  String broadcastCreatedAndManagedBy(String param) {
    return 'Създадено и управлявано от $param.';
  }

  @override
  String get broadcastMatchPoints => 'Точки от мачове';

  @override
  String get broadcastGamePoints => 'Точки от партии';

  @override
  String get broadcastMatches => 'Мачове';

  @override
  String get broadcastMatchHistory => 'История на мачовете';

  @override
  String get broadcastTeamResults => 'Отборни резултати';

  @override
  String broadcastTermsAutomaticallyTranslated(String param) {
    return 'Следните термини ще бъдат преведени автоматично: $param.';
  }

  @override
  String broadcastRoundX(String param) {
    return 'Кръг $param';
  }

  @override
  String get broadcastDefaultRoundNameHelp => 'Запазването на името по подразбиране ще позволи автоматичния му превод на всички останали езици.';

  @override
  String get broadcastOpenTournament => 'Опен';

  @override
  String get broadcastWomenTournament => 'Жени';

  @override
  String get broadcastMenTournament => 'Мъже';

  @override
  String get broadcastGirlsTournament => 'Девойки';

  @override
  String get broadcastBoysTournament => 'Юноши';

  @override
  String broadcastOpenUnderXAgeTournament(String param) {
    return 'Опен до $param';
  }

  @override
  String broadcastGirlsUnderXAgeTournament(String param) {
    return 'Девойки до $param';
  }

  @override
  String broadcastBoysUnderXAgeTournament(String param) {
    return 'Юноши до $param';
  }

  @override
  String get broadcastQuarterfinals => 'Четвъртфинали';

  @override
  String get broadcastSemifinals => 'Полуфинали';

  @override
  String get broadcastFinals => 'Финал';

  @override
  String get broadcastTiebreaks => 'Допълнителни показатели';

  @override
  String broadcastGameX(String param) {
    return 'Партия $param';
  }

  @override
  String get broadcastKnockouts => 'Елиминации';

  @override
  String get broadcastPinPlayer => 'Pin player';

  @override
  String broadcastUnderXAgeTournament(String param) {
    return 'До $param г';
  }

  @override
  String broadcastUnderXEloTournament(String param) {
    return 'Под $param';
  }

  @override
  String get broadcastMentionPositionInChat => 'Mention this position in chat';

  @override
  String broadcastNbBroadcasts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count излъчвания',
      one: '$count излъчване',
    );
    return '$_temp0';
  }

  @override
  String broadcastNbViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зрители',
      one: '$count зрител',
    );
    return '$_temp0';
  }

  @override
  String challengeChallengesX(String param1) {
    return 'Предизвикателства: $param1';
  }

  @override
  String get challengeChallengeToPlay => 'Предизвикайте на партия';

  @override
  String get challengeChallengeDeclined => 'Предизвикателството е отказано';

  @override
  String get challengeChallengeAccepted => 'Предизвикателството е прието!';

  @override
  String get challengeChallengeCanceled => 'Предизвикателството е отменено.';

  @override
  String get challengeRegisterToSendChallenges => 'Регистрирайте се, за да отправяте предизвикателства.';

  @override
  String challengeYouCannotChallengeX(String param) {
    return 'Не можете да предизвикате $param.';
  }

  @override
  String challengeXDoesNotAcceptChallenges(String param) {
    return '$param не приема предизвикателства.';
  }

  @override
  String challengeYourXRatingIsTooFarFromY(String param1, String param2) {
    return 'Разликата между вашия рейтинг $param1 и $param2 е твърде голяма.';
  }

  @override
  String challengeCannotChallengeDueToProvisionalXRating(String param) {
    return 'Не можете да отправите предизвикателството поради временен рейтинг $param.';
  }

  @override
  String challengeXOnlyAcceptsChallengesFromFriends(String param) {
    return '$param приема предизвикателства само от приятели.';
  }

  @override
  String get challengeDeclineGeneric => 'Не приемам предизвикателства в момента.';

  @override
  String get challengeDeclineLater => 'Не приемам предизвикателства точно сега, моля опитайте пак по-късно.';

  @override
  String get challengeDeclineTooFast => 'Този контрол на времето е прекалено бърз за мен, моля, предизвикайте ме пак с по-бавна игра.';

  @override
  String get challengeDeclineTooSlow => 'Този контрол на времето е твърде бавен за мен, моля, предизвикайте ме пак с по-бърза игра.';

  @override
  String get challengeDeclineTimeControl => 'Не приемам предизвикателства с такъв времеви формат.';

  @override
  String get challengeDeclineRated => 'Вместо това изпращайте ми рейтингови предизвикателства, моля.';

  @override
  String get challengeDeclineCasual => 'Моля изпратете ми приятелско предизвикателство.';

  @override
  String get challengeDeclineStandard => 'Не приемам вариант за партия шах в момента.';

  @override
  String get challengeDeclineVariant => 'Не желая да играя този вариант в момента.';

  @override
  String get challengeDeclineNoBot => 'Не приемам предизвикателства от ботове.';

  @override
  String get challengeDeclineOnlyBot => 'Приемам предизвикателства само от ботове.';

  @override
  String get challengeInviteLichessUser => 'Или поканете Lichess потребител:';

  @override
  String get coachLichessCoaches => 'Lichess треньори';

  @override
  String get coachLocation => 'Локация';

  @override
  String get coachLanguages => 'Езици';

  @override
  String get coachRating => 'Рейтинг';

  @override
  String get coachHourlyRate => 'Цена за час';

  @override
  String get coachAvailability => 'Достъпност';

  @override
  String get coachAccepting => 'Приемащ ученици';

  @override
  String get coachNotAccepting => 'В момента не приема студенти';

  @override
  String get coachSendPM => 'Изпратете лично съобщение';

  @override
  String get coachAboutMe => 'За мен';

  @override
  String get coachPlayingExperience => 'Игрален опит';

  @override
  String get coachTeachingExperience => 'Опит като учител';

  @override
  String get coachOtherExperiences => 'Други опити';

  @override
  String get coachBestSkills => 'Най-добри способности';

  @override
  String get coachTeachingMethod => 'Методика на преподаване';

  @override
  String get coachPublicStudies => 'Обществени проучвания';

  @override
  String get coachYoutubeVideos => 'YouTube видеа';

  @override
  String get coachAllCountries => 'Всички държави';

  @override
  String get coachLastLogin => 'Последно влизане';

  @override
  String get coachLichessRating => 'Lichess рейтинг';

  @override
  String get contactContact => 'Контакти';

  @override
  String get contactContactLichess => 'Свържи се с нас';

  @override
  String get coordinatesCoordinates => 'Координати';

  @override
  String get coordinatesCoordinateTraining => 'Упражнение по координати';

  @override
  String coordinatesAverageScoreAsWhiteX(String param) {
    return 'Среден резултат с белите: $param';
  }

  @override
  String coordinatesAverageScoreAsBlackX(String param) {
    return 'Среден резултат с черните: $param';
  }

  @override
  String get coordinatesKnowingTheChessBoard => 'Познаването на координатите на шахматната дъска е много важно умение:';

  @override
  String get coordinatesMostChessCourses => 'Повечето шахматни уроци и упражнения използват алгебричната нотация.';

  @override
  String get coordinatesTalkToYourChessFriends => 'Това улеснява шахматния разговор с приятели, тъй като всички разбирате \"езика на шахмата\".';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => 'Ако разпознавате координатите бързо, ще можете да анализирате игрите по-ефективно.';

  @override
  String get coordinatesACoordinateAppears => 'Когато на дъската се появят координати, щракнете на съответното поле.';

  @override
  String get coordinatesASquareIsHighlightedExplanation => 'Въведете координатите на осветеното поле (напр. \"e4\").';

  @override
  String get coordinatesYouHaveThirtySeconds => 'Имате 30 секунди да намерите колкото се може повече полета!';

  @override
  String get coordinatesGoAsLongAsYouWant => 'Давайте до колкото си поискате, няма ограничение за време!';

  @override
  String get coordinatesShowCoordinates => 'Покажи координатите';

  @override
  String get coordinatesShowCoordsOnAllSquares => 'Координати на всяко поле';

  @override
  String get coordinatesShowPieces => 'Покажи фигурите';

  @override
  String get coordinatesStartTraining => 'Започни упражнението';

  @override
  String get coordinatesFindSquare => 'Намери полето';

  @override
  String get coordinatesNameSquare => 'Назови полето';

  @override
  String get coordinatesPracticeOnlySomeFilesAndRanks => 'Само някои вертикали & хоризонтали';

  @override
  String get coordinatesEnterTheCoordinate => 'Enter the coordinate';

  @override
  String coordinatesPressEnterToStart(String param) {
    return 'Press $param to start';
  }

  @override
  String get learnLearnChess => 'Научете шаха';

  @override
  String get learnByPlaying => 'като играете!';

  @override
  String learnProgressX(String param) {
    return 'Напредък: $param';
  }

  @override
  String get learnResetMyProgress => 'Нулиране на напредъка ми';

  @override
  String get learnYouWillLoseAllYourProgress => 'Ще загубите напредъка си!';

  @override
  String get learnPlay => 'играй!';

  @override
  String get learnChessPieces => 'Шахматни фигури';

  @override
  String get learnTheRook => 'Топът';

  @override
  String get learnItMovesInStraightLines => 'Движи се в прави линии';

  @override
  String get learnRookIntro => 'Топът е силна фигура. Готови ли сте да го командвате?';

  @override
  String get learnRookGoal => 'Натиснете топа, за да го преместите върху звездата!';

  @override
  String get learnGrabAllTheStars => 'Вземете всички звезди!';

  @override
  String get learnTheFewerMoves => 'Колкото по-малко ходове направите, толкова повече точки ще спечелите!';

  @override
  String get learnUseTwoRooks => 'Използвайте двата топа за да ускорите нещата!';

  @override
  String get learnRookComplete => 'Поздравления! Успешно изучихте топа.';

  @override
  String get learnTheBishop => 'Офицерът';

  @override
  String get learnItMovesDiagonally => 'Движи се по диагонал';

  @override
  String get learnBishopIntro => 'Сега ще се научите как да местите офицера!';

  @override
  String get learnYouNeedBothBishops => 'Един белопол офицер и \nедин чернопол офицер.\nТрябват ви и двата!';

  @override
  String get learnBishopComplete => 'Поздравления! Можете да контролирате офицера.';

  @override
  String get learnTheQueen => 'Царицата';

  @override
  String get learnQueenCombinesRookAndBishop => 'Дама = топ + офицер';

  @override
  String get learnQueenIntro => 'Това е най-силната фигура. Нейно Величество - Дамата!';

  @override
  String get learnQueenComplete => 'Поздравления! Дамата няма тайни от вас.';

  @override
  String get learnTheKing => 'Царят';

  @override
  String get learnTheMostImportantPiece => 'Най-важната фигура';

  @override
  String get learnKingIntro => 'Вие сте царят. Ако паднете в битка, играта е загубена.';

  @override
  String get learnTheKingIsSlow => 'Царят е бавен.';

  @override
  String get learnLastOne => 'И последно!';

  @override
  String get learnKingComplete => 'Сега можете да командвате командира!';

  @override
  String get learnTheKnight => 'Конят';

  @override
  String get learnItMovesInAnLShape => 'Движи се по формата на буквата Г';

  @override
  String get learnKnightIntro => 'Ето предизвикателство за вас. Конят е... трудна фигура.';

  @override
  String get learnKnightsHaveAFancyWay => 'Конете имат забавен начин да подскачат наоколо!';

  @override
  String get learnKnightsCanJumpOverObstacles => 'Конят може да прескача препятствия!\nИзмъкнете се и вземете звездите!';

  @override
  String get learnKnightComplete => 'Поздравления! Вие овладяхте коня.';

  @override
  String get learnThePawn => 'Пешката';

  @override
  String get learnItMovesForwardOnly => 'Движи се само напред';

  @override
  String get learnPawnIntro => 'Пешките са слаби, но имат много потенциал.';

  @override
  String get learnPawnsMoveOneSquareOnly => 'Пешките се придвижват само с едно поле напред.\nНо когато достигнат до другия край на дъската, се превръщат в по-силна фигура!';

  @override
  String get learnMostOfTheTimePromotingToAQueenIsBest => 'Повечето пъти най-добре е да произведете дама. Но понякога конят може да е по-полезен!';

  @override
  String get learnPawnsMoveForward => 'Пешките се движат напред, но взимат по диагонал!';

  @override
  String get learnCaptureThenPromote => 'Вземете, след това произведете пешката!';

  @override
  String get learnUseAllThePawns => 'Използвайте всички пешки! Няма нужда да произвеждате.';

  @override
  String get learnAPawnOnTheSecondRank => 'Пешка на втория ред може да се придвижи с 2 полета наведнъж!';

  @override
  String get learnGrabAllTheStarsNoNeedToPromote => 'Вземете всички звезди!\nНяма нужда да произвеждате.';

  @override
  String get learnPawnComplete => 'Поздравления! Пешките нямат тайни от вас.';

  @override
  String get learnPawnPromotion => 'Произвеждане на пешка';

  @override
  String get learnYourPawnReachedTheEndOfTheBoard => 'Вашата пешка достигна до края на дъската!';

  @override
  String get learnItNowPromotesToAStrongerPiece => 'Сега ще се произведе в по-силна фигура.';

  @override
  String get learnSelectThePieceYouWant => 'Изберете желаната фигура!';

  @override
  String get learnFundamentals => 'Основи';

  @override
  String get learnCapture => 'Взимане';

  @override
  String get learnTakeTheEnemyPieces => 'Вземете противниковите фигури';

  @override
  String get learnCaptureIntro => 'Разберете кои противникови фигури не са защитени и ги вземете!';

  @override
  String get learnTakeTheBlackPieces => 'Вземете черните фигури!';

  @override
  String get learnTakeTheBlackPiecesAndDontLoseYours => 'Вземете черните фигури!\nИ не губете Вашите.';

  @override
  String get learnCaptureComplete => 'Поздравления! Вие знаете как да се биете с шахматните фигури!';

  @override
  String get learnProtection => 'Защита';

  @override
  String get learnKeepYourPiecesSafe => 'Пазете си фигурите';

  @override
  String get learnProtectionIntro => 'Разберете кои фигури са атакувани от противника и ги защитете!';

  @override
  String get learnProtectionComplete => 'Поздравления! Всяка неизгубена фигура е спечелена фигура!';

  @override
  String get learnEscape => 'Под атака сте! Спасете се от заплахата!';

  @override
  String get learnNoEscape => 'Изход няма, но можете да се защитите!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'Не позволявайте да Ви отнемат незащитени фигури!';

  @override
  String get learnCombat => 'Битка';

  @override
  String get learnCaptureAndDefendPieces => 'Отнемай и защитавай фигури';

  @override
  String get learnCombatIntro => 'Добрият войн знае както да атакува, така и да се защитава!';

  @override
  String get learnCombatComplete => 'Поздравления! Знаете как да се сражавате с шахматните фигури!';

  @override
  String get learnCheckInOne => 'Шах в един ход';

  @override
  String get learnAttackTheOpponentsKing => 'Атакувай противниковия цар';

  @override
  String get learnCheckInOneIntro => 'За да дадете шах на опонента си, атакувайте царя му. Той е длъжен да го защити!';

  @override
  String get learnCheckInOneGoal => 'Поставете царя в шах с един ход!';

  @override
  String get learnCheckInOneComplete => 'Поздравления! Поставихте противника си в шах, принуждавайки го да защити царя си!';

  @override
  String get learnOutOfCheck => 'Извън шах';

  @override
  String get learnDefendYourKing => 'Защитете царя си';

  @override
  String get learnOutOfCheckIntro => 'В шах сте! Трябва да избягате или да блокирате атаката.';

  @override
  String get learnEscapeWithTheKing => 'Избягайте с царя!';

  @override
  String get learnTheKingCannotEscapeButBlock => 'Царят не може да избяга,\nно можете да блокирате атаката!';

  @override
  String get learnYouCanGetOutOfCheckByTaking => 'Можете да се измъкнете от шах\nкато вземете атакуващата фигура.';

  @override
  String get learnThisKnightIsCheckingThroughYourDefenses => 'Този кон се движи между вашите редици!';

  @override
  String get learnEscapeOrBlock => 'Избягай с царя или блокирай атаката!';

  @override
  String get learnOutOfCheckComplete => 'Поздравления! Царят ви никога няма да бъде взет, уверете се, че може да се защитавате от атаки!';

  @override
  String get learnMateInOne => 'Мат в 1 ход';

  @override
  String get learnDefeatTheOpponentsKing => 'Надвийте противниковия цар';

  @override
  String get learnMateInOneIntro => 'Печелите, когато противникът Ви не може да се защити от шах.';

  @override
  String get learnAttackYourOpponentsKing => 'Атакувайте противниковия цар\nтака, че да не може да се защити!';

  @override
  String get learnMateInOneComplete => 'Поздравления! Така се печелят игри на шах!';

  @override
  String get learnIntermediate => 'Средно ниво';

  @override
  String get learnBoardSetup => 'Подредба на дъската';

  @override
  String get learnHowTheGameStarts => 'Как започва играта';

  @override
  String get learnBoardSetupIntro => 'Двете армии са изправени една срещу друга, готови за битка.';

  @override
  String get learnThisIsTheInitialPosition => 'Това е първоначалната позиция на всяка игра на шах! Направете което и движение, за да продължите.';

  @override
  String get learnFirstPlaceTheRooks => 'Първо топовете! Те се поставят в ъглите.';

  @override
  String get learnThenPlaceTheKnights => 'След това конете!\nТе са до топовете.';

  @override
  String get learnPlaceTheBishops => 'Поставете офицерите!\nТе са до конете.';

  @override
  String get learnPlaceTheQueen => 'Поставете царицата!\nТя стъпва на собствения си цвят.';

  @override
  String get learnPlaceTheKing => 'Поставете царя! Точно до царицата си.';

  @override
  String get learnPawnsFormTheFrontLine => 'Пешките формират предния фронт.\nНаправете какъвто и да е ход, за да продължите.';

  @override
  String get learnBoardSetupComplete => 'Поздравления! Вие знаете как се нарежда шахматната дъска.';

  @override
  String get learnCastling => 'Рокада';

  @override
  String get learnEnPassant => 'Ан пасан';

  @override
  String get learnTheSpecialKingMove => 'Специалните ходове на царя';

  @override
  String get learnCastlingIntro => 'Защитете царя си, и пригответе топа си за атака!';

  @override
  String get learnCastleKingSide => 'Преместете царя си с две полета за малка рокада!';

  @override
  String get learnCastleQueenSide => 'Преместете царя си с две полета за голяма рокада!';

  @override
  String get learnTheKnightIsInTheWay => 'Конят пречи! Преместете го, след което направете малка рокада.';

  @override
  String get learnCastleKingSideMovePiecesFirst => 'Направете малка рокада!\nПърво трябва да преместите някои от фигурите.';

  @override
  String get learnCastleQueenSideMovePiecesFirst => 'Направете голяма рокада!\nПърво трябва да преместите някои от фигурите.';

  @override
  String get learnYouCannotCastleIfMoved => 'Не може да направите рокада, ако царят или топът вече са били премествани.';

  @override
  String get learnYouCannotCastleIfAttacked => 'Не можете да направите рокада, ако царят Ви е под шах. Първо блокада, после рокада!';

  @override
  String get learnFindAWayToCastleKingSide => 'Намерете начин да\nнаправите малка рокада!';

  @override
  String get learnFindAWayToCastleQueenSide => 'Намерете начин да\nнаправите голяма рокада!';

  @override
  String get learnCastlingComplete => 'Поздравления! Добре е да правите рокада в почти всяка игра.';

  @override
  String get learnTheSpecialPawnMove => 'Специалният ход на пешката';

  @override
  String get learnEnPassantIntro => 'Когато противниковата пионка бъде преместена с две полета напред, тя може да се вземе, все едно е преместена само веднъж.';

  @override
  String get learnBlackJustMovedThePawnByTwoSquares => 'Черните току-що преместиха\nпешката с две полета напред!\nВземи с ан-пасан.';

  @override
  String get learnEnPassantOnlyWorksImmediately => 'Ан-пасан работи само когато\nпешката е била току-що преместена.';

  @override
  String get learnEnPassantOnlyWorksOnFifthRank => 'Ан-пасан работи само когато\nпешката Ви е на петия ред.';

  @override
  String get learnTakeAllThePawnsEnPassant => 'Вземете всички пешки с ан-пасан!';

  @override
  String get learnEnPassantComplete => 'Поздравления! Сега вече знаете какво е ан-пасан.';

  @override
  String get learnStalemate => 'Пат';

  @override
  String get learnTheGameIsADraw => 'Партията е реми';

  @override
  String get learnStalemateIntro => 'Когато един от играчите не е в шах, но няма нито един легален ход, ситуацията се нарича пат. Партията е реми - няма победители и победени.';

  @override
  String get learnStalemateGoal => 'Пат за черните:\n- Черните не могат да се придвижат никъде;\n- Няма шах.';

  @override
  String get learnStalemateComplete => 'Поздравления! По-добре в пат, отколкото в мат!';

  @override
  String get learnAdvanced => 'За напреднали';

  @override
  String get learnPieceValue => 'Цена на фигурите';

  @override
  String get learnEvaluatePieceStrength => 'Оценете силата на фигурата';

  @override
  String get learnPieceValueIntro => 'По-мобилните фигури са по-ценни!\nЦарица = 9\nТоп = 5\nОфицер = 3\nКон = 3\nПешка = 1\nЦарят е безценен! Загубата му означава загуба на играта.';

  @override
  String get learnQueenOverBishop => 'Вземи най-ценната фигура!\nЦарица > Офицер';

  @override
  String get learnPieceValueExchange => 'Вземете най-ценната фигура!\nНе разменяйте по-ценна фигура за по-малко ценна.';

  @override
  String get learnPieceValueLegal => 'Вземете най-ценната фигура!\nХодът трябва да е позволен!';

  @override
  String get learnTakeThePieceWithTheHighestValue => 'Вземи най-ценната фигура!';

  @override
  String get learnPieceValueComplete => 'Поздравления! Вече знаете колко ценни са фигурите!\nЦарица = 9\nТоп = 5\nОфицер = 3\nКон = 3\nПешка = 1';

  @override
  String get learnCheckInTwo => 'Шах в два хода';

  @override
  String get learnTwoMovesToGiveCheck => 'Два хода до шах';

  @override
  String get learnCheckInTwoIntro => 'Намерете правилната комбинация от два хода, която дава шах на противниковия цар!';

  @override
  String get learnCheckInTwoGoal => 'Заплашете противниковия цар в два хода!';

  @override
  String get learnCheckInTwoComplete => 'Поздравления! Поставихте противника си в шах, принуждавайки го да защити царя си!';

  @override
  String get learnWhatNext => 'А сега какво?';

  @override
  String get learnYouKnowHowToPlayChess => 'Знаете как се играе шах, поздравления! Искате ли да станете по-силен играч?';

  @override
  String get learnRegister => 'Регистрирайте се';

  @override
  String get learnGetAFreeLichessAccount => 'Създайте безплатна регистрация в Lichess';

  @override
  String get learnPractice => 'Упражнявайте се';

  @override
  String get learnLearnCommonChessPositions => 'Научете основните позиции в шахмата';

  @override
  String get learnPuzzles => 'Задачи';

  @override
  String get learnExerciseYourTacticalSkills => 'Упражнявайте тактическите си умения';

  @override
  String get learnVideos => 'Видеоклипове';

  @override
  String get learnWatchInstructiveChessVideos => 'Гледайте поучителни шахматни видеа';

  @override
  String get learnPlayPeople => 'Игра срещу хора';

  @override
  String get learnOpponentsFromAroundTheWorld => 'Противници от целия свят';

  @override
  String get learnPlayMachine => 'Игра срещу машина';

  @override
  String get learnTestYourSkillsWithTheComputer => 'Тествайте уменията си с компютър';

  @override
  String get learnLetsGo => 'Да започваме!';

  @override
  String learnStageX(String param) {
    return 'Етап $param';
  }

  @override
  String get learnAwesome => 'Жестоко!';

  @override
  String get learnExcellent => 'Отлично!';

  @override
  String get learnGreatJob => 'Чудесна работа!';

  @override
  String get learnPerfect => 'Перфектно!';

  @override
  String get learnOutstanding => 'Изключително!';

  @override
  String get learnWayToGo => 'Браво!';

  @override
  String get learnYesYesYes => 'Поздравления!';

  @override
  String get learnYoureGoodAtThis => 'Наистина си добър в това!';

  @override
  String get learnNailedIt => 'Невероятно.';

  @override
  String get learnRightOn => 'Чудесно!';

  @override
  String learnStageXComplete(String param) {
    return 'Етап $param завършен';
  }

  @override
  String get learnNext => 'Следващ';

  @override
  String learnNextX(String param) {
    return 'Следва: $param';
  }

  @override
  String get learnBackToMenu => 'Обратно към менюто';

  @override
  String get learnPuzzleFailed => 'Неуспешно!';

  @override
  String get learnRetry => 'Опитай отново';

  @override
  String get patronDonate => 'Дарете';

  @override
  String get patronLichessPatron => 'Lichess Дарител';

  @override
  String get patronBecomePatron => 'Станете дарител на Lichess';

  @override
  String perfStatPerfStats(String param) {
    return '$param статистика';
  }

  @override
  String get perfStatViewTheGames => 'Виж игрите';

  @override
  String get perfStatProvisional => 'временен';

  @override
  String get perfStatNotEnoughRatedGames => 'Няма достатъчно игри с рейтинг, за да бъде изчислен точен рейтинг.';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'Прогрес през последните $param игри:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'Отклонение на рейтинга: $param.';
  }

  @override
  String perfStatRatingDeviationTooltip(String param1, String param2, String param3) {
    return 'По-ниска стойност означава, че рейтингът е по-стабилен. Ако е над $param1, рейтингът се счита за условен. За да бъде включена в класиранията, тази стойност трябва да бъде под $param2 (стандартен шахмат) или $param3 (варианти).';
  }

  @override
  String get perfStatTotalGames => 'Общ брой игри';

  @override
  String get perfStatRatedGames => 'Игри с рейтинг';

  @override
  String get perfStatTournamentGames => 'Турнирни игри';

  @override
  String get perfStatBerserkedGames => 'Партии берсерк';

  @override
  String get perfStatTimeSpentPlaying => 'Време прекарано в игра';

  @override
  String get perfStatAverageOpponent => 'Среден рейтинг на противник';

  @override
  String get perfStatVictories => 'Победи';

  @override
  String get perfStatDefeats => 'Загуби';

  @override
  String get perfStatDisconnections => 'Прекъсната връзка';

  @override
  String get perfStatNotEnoughGames => 'Не са играни достатъчно игри';

  @override
  String perfStatHighestRating(String param) {
    return 'Най-висок рейтинг: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'Най-нисък рейтинг: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return 'от $param1 до $param2';
  }

  @override
  String get perfStatWinningStreak => 'Печеливша поредица';

  @override
  String get perfStatLosingStreak => 'Губеща поредица';

  @override
  String perfStatLongestStreak(String param) {
    return 'Най-дълга поредица: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'Текуща поредица: $param';
  }

  @override
  String get perfStatBestRated => 'Най-добри победи в игри с рейтинг';

  @override
  String get perfStatGamesInARow => 'Изиграни игри подред';

  @override
  String get perfStatLessThanOneHour => 'По-малко от час между игри';

  @override
  String get perfStatMaxTimePlaying => 'Най-дълго време прекарано в игра';

  @override
  String get perfStatNow => 'сега';

  @override
  String get practiceMakesPerfect => 'makes your chess perfect';

  @override
  String get practiceSignUpToSaveYourProgress => 'Sign up to save your progress';

  @override
  String get practiceSecHeadCheckmates => 'Checkmates';

  @override
  String get practiceSecHeadFundamentalTactics => 'Fundamental tactics';

  @override
  String get practiceSecHeadAdvancedTactics => 'Advanced tactics';

  @override
  String get practiceSecHeadPawnEndgames => 'Pawn Endgames';

  @override
  String get practiceSecHeadRookEndgames => 'Rook Endgames';

  @override
  String get practiceStNamPieceCheckmatesI => 'Piece Checkmates I';

  @override
  String get practiceStNamCheckmatePatternsI => 'Checkmate Patterns I';

  @override
  String get practiceStNamCheckmatePatternsII => 'Checkmate Patterns II';

  @override
  String get practiceStNamCheckmatePatternsIII => 'Checkmate Patterns III';

  @override
  String get practiceStNamCheckmatePatternsIV => 'Checkmate Patterns IV';

  @override
  String get practiceStNamPieceCheckmatesII => 'Piece Checkmates II';

  @override
  String get practiceStNamKnightAndBishopMate => 'Knight & Bishop Mate';

  @override
  String get practiceStNamThePin => 'The Pin';

  @override
  String get practiceStNamTheSkewer => 'The Skewer';

  @override
  String get practiceStNamTheFork => 'The Fork';

  @override
  String get practiceStNamDiscoveredAttacks => 'Discovered Attacks';

  @override
  String get practiceStNamDoubleCheck => 'Double Check';

  @override
  String get practiceStNamOverloadedPieces => 'Overloaded Pieces';

  @override
  String get practiceStNamZwischenzug => 'Zwischenzug';

  @override
  String get practiceStNamXRay => 'X-Ray';

  @override
  String get practiceStNamZugzwang => 'Zugzwang';

  @override
  String get practiceStNamInterference => 'Interference';

  @override
  String get practiceStNamGreekGift => 'Greek Gift';

  @override
  String get practiceStNamDeflection => 'Deflection';

  @override
  String get practiceStNamAttraction => 'Attraction';

  @override
  String get practiceStNamUnderpromotion => 'Underpromotion';

  @override
  String get practiceStNamDesperado => 'Desperado';

  @override
  String get practiceStNamCounterCheck => 'Counter Check';

  @override
  String get practiceStNamUndermining => 'Undermining';

  @override
  String get practiceStNamClearance => 'Clearance';

  @override
  String get practiceStNamKeySquares => 'Key Squares';

  @override
  String get practiceStNamOpposition => 'Opposition';

  @override
  String get practiceStNam7thRankRookPawn => '7th-Rank Rook Pawn';

  @override
  String get practiceStNamBasicRookEndgames => 'Basic Rook Endgames';

  @override
  String get practiceStNamIntermediateRookEndings => 'Intermediate Rook Endings';

  @override
  String get practiceStNamPracticalRookEndings => 'Practical Rook Endings';

  @override
  String get practiceStDesBasicCheckmates => 'Basic checkmates';

  @override
  String get practiceStDesRecognizeThePatterns => 'Recognize the patterns';

  @override
  String get practiceStDesChallengingCheckmates => 'Challenging checkmates';

  @override
  String get practiceStDesInteractiveLesson => 'Interactive lesson';

  @override
  String get practiceStDesPinItToWinIt => 'Pin it to win it';

  @override
  String get practiceStDesYumSkewers => 'Yum - skewers!';

  @override
  String get practiceStDesUseTheForkLuke => 'Use the fork, Luke';

  @override
  String get practiceStDesIncludingDiscoveredChecks => 'Including discovered checks';

  @override
  String get practiceStDesAVeryPowerfulTactic => 'A very powerful tactic';

  @override
  String get practiceStDesTheyHaveTooMuchWork => 'They have too much work';

  @override
  String get practiceStDesInBetweenMoves => 'In-between moves';

  @override
  String get practiceStDesAttackingThroughAnEnemyPiece => 'Attacking through an enemy piece';

  @override
  String get practiceStDesBeingForcedToMove => 'Being forced to move';

  @override
  String get practiceStDesInterposeAPieceToGreatEffect => 'Interpose a piece to great effect';

  @override
  String get practiceStDesStudyTheGreekGiftSacrifice => 'Study the greek gift sacrifice';

  @override
  String get practiceStDesDistractingADefender => 'Distracting a defender';

  @override
  String get practiceStDesLureAPieceToABadSquare => 'Lure a piece to a bad square';

  @override
  String get practiceStDesPromoteButNotToAQueen => 'Promote - but not to a queen!';

  @override
  String get practiceStDesAPieceIsLostButItCanStillHelp => 'A piece is lost, but it can still help';

  @override
  String get practiceStDesRespondToACheckWithACheck => 'Respond to a check with a check';

  @override
  String get practiceStDesRemoveTheDefendingPiece => 'Remove the defending piece';

  @override
  String get practiceStDesGetOutOfTheWay => 'Get out of the way!';

  @override
  String get practiceStDesReachAKeySquare => 'Reach a key square';

  @override
  String get practiceStDesTakeTheOpposition => 'Take the opposition';

  @override
  String get practiceStDesVersusAQueen => 'Versus a Queen';

  @override
  String get practiceStDesAndPassiveRookVsRook => 'And Passive Rook vs Rook';

  @override
  String get practiceStDesLucenaAndPhilidor => 'Lucena and Philidor';

  @override
  String get practiceStDesBroadenYourKnowledge => 'Broaden your knowledge';

  @override
  String get practiceStDesRookEndingsWithSeveralPawns => 'Rook endings with several pawns';

  @override
  String get preferencesPreferences => 'Предпочитания';

  @override
  String get preferencesDisplay => 'Изглед';

  @override
  String get preferencesPrivacy => 'Поверителност';

  @override
  String get preferencesNotifications => 'Известия';

  @override
  String get preferencesPieceAnimation => 'Движение на фигурите';

  @override
  String get preferencesMaterialDifference => 'Разлика в притежанието';

  @override
  String get preferencesBoardHighlights => 'Осветяване на дъската (последен ход и шах)';

  @override
  String get preferencesPieceDestinations => 'Обозначение на ходовете (позволени ходове и предварително задаване)';

  @override
  String get preferencesBoardCoordinates => 'Координати на дъската (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => 'Списък на ходовете докато играя';

  @override
  String get preferencesPgnPieceNotation => 'Нотация';

  @override
  String get preferencesChessPieceSymbol => 'Символ';

  @override
  String get preferencesPgnLetter => 'Буква (K, Q, R, B, N)';

  @override
  String get preferencesZenMode => 'Режим Zen';

  @override
  String get preferencesShowPlayerRatings => 'Показване на рейтинга на играчите';

  @override
  String get preferencesShowFlairs => 'Показване на емоджитата на играчите';

  @override
  String get preferencesExplainShowPlayerRatings => 'Това позволява скриването на всички рейтинги от уебсайта за да можете да се фокусирате само на шахмата. Игрите все още може да са с рейтинг; тази настройка променя само това което виждате.';

  @override
  String get preferencesDisplayBoardResizeHandle => 'Показване на инструмента за промяна на размера на дъската';

  @override
  String get preferencesOnlyOnInitialPosition => 'Само в началната позиция';

  @override
  String get preferencesInGameOnly => 'Само по време на игра';

  @override
  String get preferencesExceptInGame => 'Освен по време на игра';

  @override
  String get preferencesChessClock => 'Шахматен часовник';

  @override
  String get preferencesTenthsOfSeconds => 'Десети от секундата';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => 'Когато останалото време е < 10 секунди';

  @override
  String get preferencesHorizontalGreenProgressBars => 'Водоравен стълб на времето';

  @override
  String get preferencesSoundWhenTimeGetsCritical => 'Звук, когато времето привършва';

  @override
  String get preferencesGiveMoreTime => 'Дайте повече време';

  @override
  String get preferencesGameBehavior => 'Настройки на играта';

  @override
  String get preferencesHowDoYouMovePieces => 'Как да премествате фигури?';

  @override
  String get preferencesClickTwoSquares => 'Щракане върху две полета';

  @override
  String get preferencesDragPiece => 'Влачене на фигури';

  @override
  String get preferencesBothClicksAndDrag => 'И двете';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'Предварителни ходове (докато противникът е на ход)';

  @override
  String get preferencesTakebacksWithOpponentApproval => 'Връщане на ход (с одобрение на противника)';

  @override
  String get preferencesInCasualGamesOnly => 'Само в приятелски игри';

  @override
  String get preferencesPromoteToQueenAutomatically => 'Автоматично изкарване на царица';

  @override
  String get preferencesExplainPromoteToQueenAutomatically => 'Hold the ctrl key while promoting to temporarily disable auto-promotion';

  @override
  String get preferencesWhenPremoving => 'Когато е направен предварителен ход';

  @override
  String get preferencesClaimDrawOnThreefoldRepetitionAutomatically => 'Автоматично реми при трикратно повторение';

  @override
  String get preferencesWhenTimeRemainingLessThanThirtySeconds => 'Когато остават по-малко от 30 секунди';

  @override
  String get preferencesMoveConfirmation => 'Потвърждение на хода';

  @override
  String get preferencesExplainCanThenBeTemporarilyDisabled => 'Може да бъде изключено по време на игра от менюто на дъската';

  @override
  String get preferencesInCorrespondenceGames => 'Кореспондентски игри';

  @override
  String get preferencesCorrespondenceAndUnlimited => 'Кореспондентен и без ограничение';

  @override
  String get preferencesConfirmResignationAndDrawOffers => 'Потвърждаване на предаване и предложение за реми';

  @override
  String get preferencesCastleByMovingTheKingTwoSquaresOrOntoTheRook => 'Начин на рокада';

  @override
  String get preferencesCastleByMovingTwoSquares => 'Преместване на царя с две полета';

  @override
  String get preferencesCastleByMovingOntoTheRook => 'Преместване на царя върху топа';

  @override
  String get preferencesInputMovesWithTheKeyboard => 'Въвеждане на ходове с клавиатурата';

  @override
  String get preferencesInputMovesWithVoice => 'Избирайте ходове с гласа си';

  @override
  String get preferencesSnapArrowsToValidMoves => 'Ограничи стрелките да показват само допустими ходове';

  @override
  String get preferencesSayGgWpAfterLosingOrDrawing => 'Изпратете в чата \"Good game, well played\" след загуба или реми';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => 'Вашите предпочитания бяха записани.';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => 'За да прегледате ходовете, превъртете колелцето на мишката над дъската';

  @override
  String get preferencesCorrespondenceEmailNotification => 'Ежедневен имейл със списък на Вашите кореспондентски игри';

  @override
  String get preferencesNotifyStreamStart => 'Стриймър започва да излъчва';

  @override
  String get preferencesNotifyDirectMessage => 'New direct message';

  @override
  String get preferencesNotifyForumMentions => 'Forum mentions';

  @override
  String get preferencesNotifyStudyInvites => 'Study invites';

  @override
  String get preferencesNotifyGameEvent => 'Известия от кореспондентски игри';

  @override
  String get preferencesNotifyChallenge => 'Предизвикателства';

  @override
  String get preferencesNotifyTournamentStartReminders => 'Tournaments start reminders';

  @override
  String get preferencesNotifyBroadcasts => 'Broadcasts';

  @override
  String get preferencesNotifyTimeAlarm => 'Времето в кореспондентска игра изтича';

  @override
  String get preferencesNotifyBell => 'Звукови известия в Lichess';

  @override
  String get preferencesNotifyPush => 'Получаване на известия на устойството Ви когато не сте в Lichess';

  @override
  String get preferencesNotifyWeb => 'Браузър';

  @override
  String get preferencesNotifyDevice => 'Устройство';

  @override
  String get preferencesBellNotificationSound => 'Мелодия за известия';

  @override
  String get preferencesBlindfold => 'Блинд';

  @override
  String get preferencesShowClockOnTheLeft => 'Показване отляво на мобилни устройства';

  @override
  String get preferencesInlineNotation => 'Inline notation';

  @override
  String get preferencesShowMainlineAnalysis => 'Show mainline analysis';

  @override
  String get preferencesShowBestMoveArrows => 'Show best move arrows';

  @override
  String get preferencesShowManeuverArrows => 'Show maneuver arrows';

  @override
  String get preferencesShowGauge => 'Show evaluation gauge';

  @override
  String get preferencesShowMoveAnnotationsOnBoard => 'Show move annotations';

  @override
  String get preferencesShowVariationArrows => 'Show variation arrows';

  @override
  String get preferencesShowLiveGlyphs => 'Live engine annotations';

  @override
  String get preferencesShowUndefendedPieces => 'Show undefended pieces';

  @override
  String get preferencesShowPinnedPieces => 'Show pinned pieces';

  @override
  String get preferencesShowCheckableKing => 'Show checkable king';

  @override
  String get preferencesShowTrappedPieces => 'Show trapped pieces';

  @override
  String get preferencesDisclosureMode => 'Enable variation hiding';

  @override
  String get preferencesGeneralSettings => 'General';

  @override
  String get preferencesMoveListSettings => 'Move list';

  @override
  String get preferencesBoardSettings => 'Board';

  @override
  String get preferencesAnalysisSettings => 'Analysis settings';

  @override
  String get preferencesManeuverArrowsHelp => 'Sequence of engine moves for one piece';

  @override
  String get preferencesHoverOverSettingLabelsForHelp => 'Hover over setting labels for help';

  @override
  String get preferencesNetwork => 'Network';

  @override
  String get preferencesYouAreCurrentlyUsingDirectRouting => 'You are currently using direct routing.';

  @override
  String get preferencesYouAreCurrentlyUsingCdnRouting => 'You are currently using Content Delivery Network (CDN) routing.';

  @override
  String get preferencesFrequentDisconnectsAdvice => 'If you have frequent disconnects, try changing the routing.';

  @override
  String get preferencesUseDirectRouting => 'Use direct routing';

  @override
  String get preferencesUseCdnRouting => 'Use CDN routing';

  @override
  String get puzzlePuzzles => 'Задачи';

  @override
  String get puzzlePuzzleThemes => 'Задачи по теми';

  @override
  String get puzzleRecommended => 'Препоръчани';

  @override
  String get puzzlePhases => 'Етапи';

  @override
  String get puzzleMotifs => 'Тактики';

  @override
  String get puzzleAdvanced => 'За напреднали';

  @override
  String get puzzleLengths => 'Дължини';

  @override
  String get puzzleMates => 'Матове';

  @override
  String get puzzleMateThemes => 'Матови мотиви';

  @override
  String get puzzleGoals => 'Цели';

  @override
  String get puzzleOrigin => 'Произход';

  @override
  String get puzzleSpecialMoves => 'Специални ходове';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'Хареса ли Ви този пъзел?';

  @override
  String get puzzleUpVote => 'Задачата ми хареса';

  @override
  String get puzzleDownVote => 'Задачата не ми хареса';

  @override
  String get puzzleYourPuzzleRatingWillNotChange => 'Пъзел рейтингът Ви няма да се промени. Обърнете внимание, че пъзелите не са състезание. Вашият рейтинг помага за подбирането на най-подходящите пъзели спрямо настоящите Ви умения.';

  @override
  String get puzzleFindTheBestMoveForWhite => 'Открийте най-добрия ход за белите.';

  @override
  String get puzzleFindTheBestMoveForBlack => 'Открийте най-добрия ход за черните.';

  @override
  String get puzzleToGetPersonalizedPuzzles => 'За да получите персонализирани задачи:';

  @override
  String puzzlePuzzleId(String param) {
    return 'Задача $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => 'Задача на деня';

  @override
  String get puzzleDailyPuzzle => 'Задача на деня';

  @override
  String get puzzleClickToSolve => 'Щракнете, за да решите';

  @override
  String get puzzleGoodMove => 'Добър ход';

  @override
  String get puzzleBestMove => 'Най-добър ход!';

  @override
  String get puzzleKeepGoing => 'Продължи…';

  @override
  String get puzzlePuzzleSuccess => 'Успех!';

  @override
  String get puzzlePuzzleComplete => 'Задачата е решена!';

  @override
  String get puzzleByOpenings => 'По дебюти';

  @override
  String get puzzlePuzzlesByOpenings => 'Задачи по дебюти';

  @override
  String get puzzleOpeningsYouPlayedTheMost => 'Дебюти, които сте играли най-много в игри с рейтинг';

  @override
  String get puzzleUseFindInPage => 'Използвайте \"Намери на страницата\" в менюто на браузера за да намерите любимия си дебют!';

  @override
  String get puzzleUseCtrlF => 'Използвайте Ctrl+f за да намерите любимия си дебют!';

  @override
  String get puzzleNotTheMove => 'Това не е верният ход!';

  @override
  String get puzzleTrySomethingElse => 'Опитайте нещо друго.';

  @override
  String puzzleRatingX(String param) {
    return 'Рейтинг: $param';
  }

  @override
  String get puzzleHidden => 'скрито';

  @override
  String puzzleFromGameLink(String param) {
    return 'От игра $param';
  }

  @override
  String get puzzleContinueTraining => 'Продължи упражнението';

  @override
  String get puzzleDifficultyLevel => 'Ниво на трудност';

  @override
  String get puzzleNormal => 'Средно';

  @override
  String get puzzleEasier => 'По-лесно';

  @override
  String get puzzleEasiest => 'Най-лесно';

  @override
  String get puzzleHarder => 'По-трудно';

  @override
  String get puzzleHardest => 'Най-трудно';

  @override
  String get puzzleExample => 'Пример';

  @override
  String get puzzleAddAnotherTheme => 'Добавяне на нова тема';

  @override
  String get puzzleNextPuzzle => 'Следваща задача';

  @override
  String get puzzleJumpToNextPuzzleImmediately => 'Веднага продължи към следващата задача';

  @override
  String get puzzlePuzzleDashboard => 'Панел на задачите';

  @override
  String get puzzleImprovementAreas => 'Области за подобрение';

  @override
  String get puzzleStrengths => 'Силни страни';

  @override
  String get puzzleHistory => 'История на задачите';

  @override
  String get puzzleSolved => 'решени';

  @override
  String get puzzleFailed => 'неуспешни';

  @override
  String get puzzleStreakDescription => 'Решавайте задачи с нарастваща трудност и направете поредица от победи. Няма хронометър, така че играйте спокойно. Един грешен ход, и играта свършва! Можете да пропуснете по един ход на сесия.';

  @override
  String puzzleYourStreakX(String param) {
    return 'Вашите поредни победи: $param';
  }

  @override
  String get puzzleStreakSkipExplanation => 'Пропуснете този ход за да запазите поредицата си! Може да го направите само веднъж на сесия.';

  @override
  String get puzzleContinueTheStreak => 'Продължете поредицата';

  @override
  String get puzzleNewStreak => 'Нова поредица';

  @override
  String get puzzleFromMyGames => 'От моите партии';

  @override
  String get puzzleLookupOfPlayer => 'Търсене на задачи от партиите на играч';

  @override
  String get puzzleSearchPuzzles => 'Търсене на задачи';

  @override
  String get puzzleFromMyGamesNone => 'В базата данни няма задачи от Ваши игри но Lichess разчита на Вас.\nИграйте още ускорени и класически партии за да увеличите шансовете задачи от Ваши партии да бъдат добавени!';

  @override
  String get puzzlePuzzleDashboardDescription => 'Тренирай, анализирай, усъвършенствай се';

  @override
  String puzzlePercentSolved(String param) {
    return '$param решени';
  }

  @override
  String get puzzleNoPuzzlesToShow => 'Няма нищо за показване, първо порешавайте малко пъзели!';

  @override
  String get puzzleImprovementAreasDescription => 'Упражнявайте се върху тези, за да оптимизирате прогреса си!';

  @override
  String get puzzleStrengthDescription => 'Справяте се най-добре в тези теми';

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изиграна $count пъти',
      one: 'Решавана $count пъти',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsBelowYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count точки под Вашия рейтинг на задачите',
      one: 'Една точка под Вашия рейтинг на задачите',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsAboveYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count точки над Вашия рейтинг на задачите',
      one: 'Една точка над Вашия рейтинг на задачите',
    );
    return '$_temp0';
  }

  @override
  String puzzlePuzzlesFoundInUserGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи са намерени в игрите на $param2',
      one: 'Една задача е намерена в игрите на $param2',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count решени',
      one: '$count решена',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count за повторение',
      one: '$count за повторение',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvancedPawn => 'Напреднала пешка';

  @override
  String get puzzleThemeAdvancedPawnDescription => 'Една от пешките ви е навлязла дълбоко в противниковата позиция и може би заплашва да се произведе.';

  @override
  String get puzzleThemeAdvantage => 'Предимство';

  @override
  String get puzzleThemeAdvantageDescription => 'Възползване от шанс за решаващо предимство. (200cp ≤ eval ≤ 600cp)';

  @override
  String get puzzleThemeAnastasiaMate => 'Мат на Анастасия';

  @override
  String get puzzleThemeAnastasiaMateDescription => 'Кон и топ (или дама) се координират за да приклещят противниковия цар между края на дъската и друга фигура.';

  @override
  String get puzzleThemeArabianMate => 'Арабски мат';

  @override
  String get puzzleThemeArabianMateDescription => 'Кон и топ матират царя в ъгъла на полето.';

  @override
  String get puzzleThemeAttackingF2F7 => 'Атака на f2 или f7';

  @override
  String get puzzleThemeAttackingF2F7Description => 'Атака, насочена към пешката на f2 или f7, характерна за варианта „Пържено дробче“.';

  @override
  String get puzzleThemeAttraction => 'Привличане';

  @override
  String get puzzleThemeAttractionDescription => 'Размяна или жертва, която примамва или принуждава противникова фигура да заеме поле, позволяващо последващ тактически удар.';

  @override
  String get puzzleThemeBackRankMate => 'Мат на задна линия';

  @override
  String get puzzleThemeBackRankMateDescription => 'Мат на царя на неговия хоризонтал, когато е заклещен от собствените си фигури.';

  @override
  String get puzzleThemeBalestraMate => 'Балестра мат';

  @override
  String get puzzleThemeBalestraMateDescription => 'Офицер нанася мата, докато дамата блокира полетата за отстъпление';

  @override
  String get puzzleThemeBlindSwineMate => 'Мат на слепите свине';

  @override
  String get puzzleThemeBlindSwineMateDescription => 'Два топа обединяват сили, за да матират царя в зона от 2 на 2 полета.';

  @override
  String get puzzleThemeBishopEndgame => 'Офицерски ендшпил';

  @override
  String get puzzleThemeBishopEndgameDescription => 'Ендшпил само с офицери и пешки.';

  @override
  String get puzzleThemeBodenMate => 'Мат на Боден';

  @override
  String get puzzleThemeBodenMateDescription => 'Два офицера използват пресичащи се диагонали за да матират цар обкръжен от собствените си фигури.';

  @override
  String get puzzleThemeCastling => 'Рокада';

  @override
  String get puzzleThemeCastlingDescription => 'Защити царя си, и приготви топа си за атака.';

  @override
  String get puzzleThemeCapturingDefender => 'Премахни защитата';

  @override
  String get puzzleThemeCapturingDefenderDescription => 'Премахване на главната защита на фигура, което позволява на вече незащитената фигура да бъде взета на следващия ход.';

  @override
  String get puzzleThemeCollinearMove => 'Колинеарен ход';

  @override
  String get puzzleThemeCollinearMoveDescription => 'Две противникови фигури са разположени една срещу друга и едната се плъзга по линията на атаката, без да взема вражеската фигура.';

  @override
  String get puzzleThemeCornerMate => 'Мат в ъгъла';

  @override
  String get puzzleThemeCornerMateKnightDeliversDescription => 'Confine the king to the corner using a rook or queen, and use a knight to deliver the checkmate.';

  @override
  String get puzzleThemeCrushing => 'Погром';

  @override
  String get puzzleThemeCrushingDescription => 'Използвайте грешката на противника за да получите смазващо преимущество. (≥ 600сп)';

  @override
  String get puzzleThemeDiscoveredCheck => 'Открит шах';

  @override
  String get puzzleThemeDiscoveredCheckDescription => 'Преместете фигура, за да разкриете шах от скрита нападаща фигура – тактика, която често води до решително предимство.';

  @override
  String get puzzleThemeDoubleBishopMate => 'Мат с два офицера';

  @override
  String get puzzleThemeDoubleBishopMateDescription => 'Два офицера на съседни диагонали матират цар обкръжен от собствените си фигури.';

  @override
  String get puzzleThemeDovetailMate => 'Мат на Коцио';

  @override
  String get puzzleThemeDovetailMateDescription => 'Дамата матира стоящият до нея цар, чиито единствени две полета за отстъпление са блокирани от собствените му фигури.';

  @override
  String get puzzleThemeEquality => 'Изравняване';

  @override
  String get puzzleThemeEqualityDescription => 'Обрат от губеща позиция и постигане на равенство или равностойна позиция. (eval ≤ 200cp)';

  @override
  String get puzzleThemeKingsideAttack => 'Атака на царския фланг';

  @override
  String get puzzleThemeKingsideAttackDescription => 'Атака над противниковия цар след малка рокада.';

  @override
  String get puzzleThemeClearance => 'Освобождаване на поле';

  @override
  String get puzzleThemeClearanceDescription => 'Ход, често с темпо, който освобождава поле, вертикал или диагонал за последваща тактическа идея.';

  @override
  String get puzzleThemeDefensiveMove => 'Защитен ход';

  @override
  String get puzzleThemeDefensiveMoveDescription => 'Точен ход или поредица от ходове, за да се избегне загуба на материал или друго предимство за опонента.';

  @override
  String get puzzleThemeDeflection => 'Отвличане';

  @override
  String get puzzleThemeDeflectionDescription => 'Ход, с който се отвлича фигура от задължението ѝ - например да пази друга фигура. Също познато като \"претоварване\".';

  @override
  String get puzzleThemeDiscoveredAttack => 'Открита атака';

  @override
  String get puzzleThemeDiscoveredAttackDescription => 'Преместване на фигура (например кон), която е блокирала пътя на далекобойна фигура (например топ), така че вече да не го блокира.';

  @override
  String get puzzleThemeDoubleCheck => 'Двоен шах';

  @override
  String get puzzleThemeDoubleCheckDescription => 'Шах с две фигури едновременно. Получава се, когато преместената фигура дава шах заедно с далекобойна, която досега е била блокирана.';

  @override
  String get puzzleThemeEndgame => 'Ендшпил';

  @override
  String get puzzleThemeEndgameDescription => 'Тактика в последната фаза на играта.';

  @override
  String get puzzleThemeEnPassant => 'Ан пасан';

  @override
  String get puzzleThemeEnPassantAdjacentCaptureDescription => 'A tactic involving the en passant rule, where a pawn can capture an opposing pawn that has just moved next to it with its initial two-square move.';

  @override
  String get puzzleThemeEpauletteMate => 'Еполетен мат';

  @override
  String get puzzleThemeEpauletteMateDescription => 'Две съседни полета за отстъпление на царя под шах са заети от негови собствени фигури.';

  @override
  String get puzzleThemeExposedKing => 'Незащитен цар';

  @override
  String get puzzleThemeExposedKingDescription => 'Противниковият цар е не добре защитен, което често води до шах и мат.';

  @override
  String get puzzleThemeFork => 'Вилица';

  @override
  String get puzzleThemeForkOpposingPiecesDescription => 'A move where a piece attacks two or more opposing pieces simultaneously.';

  @override
  String get puzzleThemeHangingPiece => 'Висяща фигура';

  @override
  String get puzzleThemeHangingPieceDescription => 'Тактика, при която фигура на противника не е защитена или е недостатъчно защитена и може да бъде взета.';

  @override
  String get puzzleThemeHookMate => 'Мат-кука';

  @override
  String get puzzleThemeHookMateOpposingPawnDescription => 'Checkmate using a rook, knight, and pawn, where an opposing pawn blocks the king\'s escape.';

  @override
  String get puzzleThemeInterference => 'Вмешателство';

  @override
  String get puzzleThemeInterferenceDescription => 'Преместване на фигура между две противникови, така че едната или и двете да останат незащитени. Например кон на защитено поле между два топа.';

  @override
  String get puzzleThemeIntermezzo => 'Междинен ход';

  @override
  String get puzzleThemeIntermezzoDescription => 'Вместо да се играе очаквания ход, първо се прави друг (междинен) ход, който представлява заплаха за опонента и трябва да бъде предотвратена.';

  @override
  String get puzzleThemeKillBoxMate => 'Смъртоносна зона';

  @override
  String get puzzleThemeKillBoxMateDescription => 'Топът се намира непосредствено до вражеския цар и е подкрепен от дама, която блокира полетата му за отстъпление. Двете фигури затварят вражеския цар в „смъртоносна зона“ от 3 на 3 полета.';

  @override
  String get puzzleThemePillsburysMate => 'Мат на Пилсбъри';

  @override
  String get puzzleThemePillsburyMateRookAndBishopDescription => 'A rook delivers checkmate to the king, while a bishop helps confine it.';

  @override
  String get puzzleThemeMorphysMate => 'Мат на Морфи';

  @override
  String get puzzleThemeMorphyMateBishopAndRookDescription => 'A bishop delivers checkmate to the king, while a rook helps confine it.';

  @override
  String get puzzleThemeSwallowstailMate => 'Мат „Лястовича опашка“';

  @override
  String get puzzleThemeSwallowstailMateDescription => 'Матова картина, която визуално наподобява опашка на лястовица, подобно на V-образна форма.';

  @override
  String get puzzleThemeTriangleMate => 'Мат „Триъгълник“';

  @override
  String get puzzleThemeTriangleMateDescription => 'Дамата и топът се намират на един и същ хоризонтал или вертикал, на едно поле разстояние от вражеския цар. Те са разделени от едно поле помежду си, образувайки триъгълник.';

  @override
  String get puzzleThemeVukovicMate => 'Мат на Вукович';

  @override
  String get puzzleThemeVukovicMateDescription => 'Топ и кон се комбинират да матират краля. Топът, защитен от още една фигура, поставя мат, докато конят блокира полетата за отстрпление на краля.';

  @override
  String get puzzleThemeKnightEndgame => 'Конски ендшпил';

  @override
  String get puzzleThemeKnightEndgameDescription => 'Ендшпил само с коне и пешки.';

  @override
  String get puzzleThemeLong => 'Дълга задача';

  @override
  String get puzzleThemeLongDescription => 'Победа в три хода.';

  @override
  String get puzzleThemeMaster => 'Майсторски Игри';

  @override
  String get puzzleThemeMasterDescription => 'Задачи от партии играни от титулувани играчи.';

  @override
  String get puzzleThemeMasterVsMaster => 'Партии Майстор срещу Майстор';

  @override
  String get puzzleThemeMasterVsMasterDescription => 'Задачи от партии между двама титулувани играчи.';

  @override
  String get puzzleThemeMate => 'Матове';

  @override
  String get puzzleThemeMateDescription => 'Победи със стил.';

  @override
  String get puzzleThemeMateIn1 => 'Мат в 1 ход';

  @override
  String get puzzleThemeMateIn1Description => 'Матирай с един ход.';

  @override
  String get puzzleThemeMateIn2 => 'Мат в 2 хода';

  @override
  String get puzzleThemeMateIn2Description => 'Матирай с два хода.';

  @override
  String get puzzleThemeMateIn3 => 'Мат в 3 хода';

  @override
  String get puzzleThemeMateIn3Description => 'Матирай с три хода.';

  @override
  String get puzzleThemeMateIn4 => 'Мат в 4 хода';

  @override
  String get puzzleThemeMateIn4Description => 'Матирай с четири хода.';

  @override
  String get puzzleThemeMateIn5 => 'Мат в 5 или повече хода';

  @override
  String get puzzleThemeMateIn5Description => 'Намерете дълга последователност от ходове водеща до мат.';

  @override
  String get puzzleThemeMiddlegame => 'Мителшпил';

  @override
  String get puzzleThemeMiddlegameDescription => 'Тактика във втората фаза на играта.';

  @override
  String get puzzleThemeOneMove => 'Едноходови задачи';

  @override
  String get puzzleThemeOneMoveDescription => 'Задача, която се решава само с един ход.';

  @override
  String get puzzleThemeOpening => 'Дебют';

  @override
  String get puzzleThemeOpeningDescription => 'Тактика в първата фаза на играта.';

  @override
  String get puzzleThemeOperaMate => 'Оперен мат';

  @override
  String get puzzleThemeOperaMateDescription => 'Матирайте царя с топ, защитен от офицер.';

  @override
  String get puzzleThemePawnEndgame => 'Пешечен Ендшпил';

  @override
  String get puzzleThemePawnEndgameDescription => 'Ендшпил само с пешки.';

  @override
  String get puzzleThemePin => 'Свръзка';

  @override
  String get puzzleThemePinDescription => 'Тактика, използваща свръзка, където една фигура не може да бъде преместена без да оголи за атака стоящата зад нея по-ценна фигура.';

  @override
  String get puzzleThemePromotion => 'Произвеждане';

  @override
  String get puzzleThemePromotePawnToQueenRookOrMinor => 'Promote one of your pawns to a queen, rook or minor piece.';

  @override
  String get puzzleThemeQueenEndgame => 'Дамски ендшпили';

  @override
  String get puzzleThemeQueenEndgameDescription => 'Ендшпил само с дами и пешки.';

  @override
  String get puzzleThemeQueenRookEndgame => 'Дама и топ';

  @override
  String get puzzleThemeQueenRookEndgameDescription => 'Ендшпил само с дами, топове и пешки.';

  @override
  String get puzzleThemeQueensideAttack => 'Атака на дамския фланг';

  @override
  String get puzzleThemeQueensideAttackDescription => 'Атака на противниковия цар след голяма рокада.';

  @override
  String get puzzleThemeQuietMove => 'Тих ход';

  @override
  String get puzzleThemeQuietMoveDescription => 'Ход, с който не се дава шах и не се залавя фигура, но осигурява неизбежна опасност при последващ ход.';

  @override
  String get puzzleThemeRookEndgame => 'Топовен ендшпил';

  @override
  String get puzzleThemeRookEndgameDescription => 'Ендшпил само с топове и пешки.';

  @override
  String get puzzleThemeSacrifice => 'Жертване';

  @override
  String get puzzleThemeSacrificeDescription => 'Тактика, включваща краткосрочното жертване на материал, с цел получаване на предимство след последваща редица от форсирани ходове.';

  @override
  String get puzzleThemeShort => 'Кратка задача';

  @override
  String get puzzleThemeShortDescription => 'Победа в два хода.';

  @override
  String get puzzleThemeSkewer => 'Линеен удар';

  @override
  String get puzzleThemeSkewerDescription => 'Мотив, включващ атакуването на силна фигура, с цел тя да се отмести и да позволи по-слаба фигура зад нея да бъде взета или атакувана - обратното на свръзка.';

  @override
  String get puzzleThemeSmotheredMate => 'Задушаващ мат';

  @override
  String get puzzleThemeSmotheredMateDescription => 'Шах и мат от кон, при който царят не може да бъде местен, защото е обграден (задушен) от свои фигури.';

  @override
  String get puzzleThemeSuperGM => 'Партии на Супер Гросмайстори';

  @override
  String get puzzleThemeSuperGMDescription => 'Задачи от игри играни от най-добрите играчи в света.';

  @override
  String get puzzleThemeTrappedPiece => 'Фигура в капан';

  @override
  String get puzzleThemeTrappedPieceDescription => 'Фигура, която не може да избегне вземане поради ограничени ходове.';

  @override
  String get puzzleThemeUnderPromotion => 'Подпроизвеждане на пешка';

  @override
  String get puzzleThemeUnderPromotionDescription => 'Произвеждане в кон, офицер или топ.';

  @override
  String get puzzleThemeVeryLong => 'Много дълги задачи';

  @override
  String get puzzleThemeVeryLongDescription => 'Четири или повече хода до победа.';

  @override
  String get puzzleThemeXRayAttack => 'Рентгенова атака';

  @override
  String get puzzleThemeXRayAttackDescription => 'Фигура атакува или защитава поле зад противникова фигура.';

  @override
  String get puzzleThemeZugzwang => 'Цугцванг';

  @override
  String get puzzleThemeZugzwangDescription => 'Опонентът има малко възможни ходове и всеки един от тях води до влошаване на положението му.';

  @override
  String get puzzleThemeMix => 'От всичко по малко';

  @override
  String get puzzleThemeMixDescription => 'По малко от всичко. Не знаете какво да очаквате, така че бъдете готови за всичко! Точно като в истинските игри.';

  @override
  String get puzzleThemePlayerGames => 'Партии на играча';

  @override
  String get puzzleThemePlayerGamesDescription => 'Разгледайте пъзели генерирани от вашите игри, или игрите на други играчи.';

  @override
  String puzzleThemePuzzleDownloadInformation(String param) {
    return 'Тези пъзели са публични и могат да бъдат изтеглени от $param.';
  }

  @override
  String get recapAwaitQuestion => 'С какво се занимаваше през тази година?';

  @override
  String recapRecapReady(String param) {
    return 'Твоят обзор за $param е готов!';
  }

  @override
  String get searchSearch => 'Търсене';

  @override
  String get searchSortBy => 'Подреди по';

  @override
  String get settingsSettings => 'Настройки';

  @override
  String get settingsCloseAccount => 'Закриване на регистрацията';

  @override
  String get settingsManagedAccountCannotBeClosed => 'Вашият акаунт се управлява и не може да бъде закрит.';

  @override
  String get settingsCantOpenSimilarAccount => 'Няма да Ви бъде позволено да направите нова регистрация със същото име, дори и с различна големина на буквите.';

  @override
  String get settingsCancelKeepAccount => 'Откажи и запази акаунта';

  @override
  String get settingsCloseAccountAreYouSure => 'Сигурни ли сте, че искате да затворите акаунта си?';

  @override
  String get settingsThisAccountIsClosed => 'Тази регистрация е закрита.';

  @override
  String get settingsWereSorryToSeeYouGo => 'We\'re sorry to see you go.';

  @override
  String get settingsCloseAccountForeverLabel => 'Close forever: make it impossible to reopen';

  @override
  String get settingsCloseAccountForeverWarning => 'Prevent reopening the account later. If you tick this box, even administrators will be unable to reopen your account at your request.';

  @override
  String get settingsDeleteYourAccount => 'Delete your account';

  @override
  String get settingsDeleteAccountWarning => 'Once you delete your account, it\'s removed from Lichess and our administrators won\'t be able to bring it back for you.';

  @override
  String settingsWouldYouLikeToXInstead(String param) {
    return 'Would you like to $param instead?';
  }

  @override
  String get settingsCloseYourAccount => 'close your account';

  @override
  String get settingsDeleteAccountConfirmText => 'I understand that deleted accounts aren\'t recoverable';

  @override
  String get challengeAFriend => 'Покана за игра';

  @override
  String get playAgainstComputer => 'Игра срещу компютъра';

  @override
  String get gameMode => 'Режим на игра';

  @override
  String get createLobbyGame => 'Създаване на игра';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => 'За да поканите някого на игра, дайте му този адрес';

  @override
  String get gameOver => 'Край на партията';

  @override
  String get waitingForOpponent => 'Изчакване на противник';

  @override
  String get orLetYourOpponentScanQrCode => 'Или дайте на противника си да сканира този QR код';

  @override
  String get reusableChallengeUrl => 'Връзка за многократна употреба';

  @override
  String get permanentLinkForAnyoneToChallengeYou => 'Постоянна връзка, чрез която всеки може да ви предизвика с точно тези настройки.';

  @override
  String get waiting => 'Изчакване';

  @override
  String get yourTurn => 'Вашият ход';

  @override
  String aiNameLevelAiLevel(String param1, String param2) {
    return '$param1 ниво $param2';
  }

  @override
  String get level => 'Ниво';

  @override
  String get strength => 'Сила';

  @override
  String get toggleTheChat => 'Превключи чата';

  @override
  String get chat => 'Чат';

  @override
  String get resign => 'Предавам се';

  @override
  String get checkmate => 'Шах и мат';

  @override
  String get stalemate => 'Пат';

  @override
  String get white => 'Бели';

  @override
  String get black => 'Черни';

  @override
  String get asWhite => 'с белите';

  @override
  String get asBlack => 'с черните';

  @override
  String get randomColor => 'Случаен цвят';

  @override
  String get createAGame => 'Създай игра';

  @override
  String get createTheGame => 'Създай играта';

  @override
  String get whiteIsVictorious => 'Белите победиха';

  @override
  String get blackIsVictorious => 'Черните победиха';

  @override
  String get youPlayTheWhitePieces => 'Вие играете с белите фигури';

  @override
  String get youPlayTheBlackPieces => 'Вие играете с черните фигури';

  @override
  String get itsYourTurn => 'Ваш ред е!';

  @override
  String get cheatDetected => 'Открита е измама';

  @override
  String get kingInTheCenter => 'Царят е в центъра';

  @override
  String get threeChecks => 'Три шаха';

  @override
  String get raceFinished => 'Надпреварата завърши';

  @override
  String get variantEnding => 'Край на варианта';

  @override
  String get newOpponent => 'Нов противник';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => 'Противникът иска да играе нова игра с вас';

  @override
  String get joinTheGame => 'Влез в играта';

  @override
  String get whitePlays => 'Белите на ход';

  @override
  String get blackPlays => 'Черните на ход';

  @override
  String get opponentLeftChoices => 'Другият играч напусна играта. Можете да изискате победа, реми, или да изчакате.';

  @override
  String get forceResignation => 'Обяви победа';

  @override
  String get forceDraw => 'Обяви реми';

  @override
  String get talkInChat => 'Моля бъдете учтиви в чата!';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'Първият човек който отвори този адрес ще играе с вас.';

  @override
  String get whiteResigned => 'Белите се предадоха';

  @override
  String get blackResigned => 'Черните се предадоха';

  @override
  String get whiteLeftTheGame => 'Белите напуснаха';

  @override
  String get blackLeftTheGame => 'Черните напуснаха';

  @override
  String get whiteDidntMove => 'Белите не направиха ход';

  @override
  String get blackDidntMove => 'Черните не направиха ход';

  @override
  String get whiteAborted => 'White aborted the game';

  @override
  String get blackAborted => 'Black aborted the game';

  @override
  String get requestAComputerAnalysis => 'Поискайте компютърен анализ';

  @override
  String get computerAnalysis => 'Компютърен анализ';

  @override
  String get computerAnalysisAvailable => 'Компютърният анализ е наличен';

  @override
  String get computerAnalysisDisabled => 'Компютърният анализ е изключен';

  @override
  String get analysis => 'Анализ';

  @override
  String depthX(String param) {
    return 'Дълбочина $param';
  }

  @override
  String get usingServerAnalysis => 'Използване на сървърен анализ';

  @override
  String get loadingEngine => 'Зареждане на програмата ...';

  @override
  String get calculatingMoves => 'Изчисляване на ходовете...';

  @override
  String get engineFailed => 'Грешка при зареждане на програмата';

  @override
  String get cloudAnalysis => 'Облачен анализ';

  @override
  String get goDeeper => 'По-детайлно';

  @override
  String get showThreat => 'Покажи заплаха';

  @override
  String get inLocalBrowser => 'в локалния браузър';

  @override
  String get toggleLocalEvaluation => 'Превключи локалната оценка';

  @override
  String get promoteVariation => 'Повиши вариацията';

  @override
  String get makeMainLine => 'Направи основна линия';

  @override
  String get deleteFromHere => 'Изтриване от тук';

  @override
  String get collapseVariations => 'Скрий вариациите';

  @override
  String get expandVariations => 'Покажи вариациите';

  @override
  String get forceVariation => 'Покажи като вариация';

  @override
  String get copyVariationPgn => 'Копирай варианта (PGN)';

  @override
  String get copyMainLinePgn => 'Копирай основния вариант (PGN)';

  @override
  String get move => 'Ход';

  @override
  String get variantLoss => 'Вариант на загуба';

  @override
  String get variantWin => 'Вариант на победа';

  @override
  String get insufficientMaterial => 'Недостатъчен материал';

  @override
  String get pawnMove => 'Ход с пешка';

  @override
  String get capture => 'Взимане';

  @override
  String get close => 'Затвори';

  @override
  String get winning => 'Печеливш';

  @override
  String get losing => 'Губещ';

  @override
  String get drawn => 'Реми';

  @override
  String get unknown => 'Неизвестно';

  @override
  String get database => 'База данни';

  @override
  String get whiteDrawBlack => 'Бели / Реми / Черни';

  @override
  String averageRatingX(String param) {
    return 'Среден рейтинг: $param';
  }

  @override
  String minRatingX(String param) {
    return 'Минимален рейтинг от $param';
  }

  @override
  String maxRatingX(String param) {
    return 'Максимален рейтинг от $param';
  }

  @override
  String get recentGames => 'Скорошни игри';

  @override
  String get topGames => 'Най-добрите игри';

  @override
  String masterDbExplanation(String param1, String param2, String param3) {
    return 'Два милиона турнирни игри от $param1+ FIDE играчи от $param2 до $param3';
  }

  @override
  String get dtzWithRounding => 'DTZ50\'\' със закръгляне, базирано на броя полуходове до следващото вземане на фигура или преместване на пешка';

  @override
  String get noGameFound => 'Няма намерени игри';

  @override
  String get maxDepthReached => 'Максималната дълбочина е достигната!';

  @override
  String get maybeIncludeMoreGamesFromThePreferencesMenu => 'Защо не включите повече игри в базата данни от менюто?';

  @override
  String get openings => 'Дебюти';

  @override
  String get openingExplorer => 'Изследовател на дебютите';

  @override
  String get openingEndgameExplorer => 'Изследовател на дебюти/ендшпили';

  @override
  String xOpeningExplorer(String param) {
    return '$param база данни';
  }

  @override
  String get playFirstOpeningEndgameExplorerMove => 'Изиграй първия ход от изследователя на дебютите/ендшпилите';

  @override
  String get winPreventedBy50MoveRule => 'Победата е предотвратена от 50-ходовото правило';

  @override
  String get lossSavedBy50MoveRule => 'Загубата е преодоляна от правилото за 50 хода';

  @override
  String get winOr50MovesByPriorMistake => 'Победа или 50 хода заради грешка';

  @override
  String get lossOr50MovesByPriorMistake => 'Загуба или 50 хода заради грешка';

  @override
  String get unknownDueToRounding => 'Победа/загуба е гарантирана само ако е следвана препоръчваната вариация от последното вземане на фигура или преместване на пешка, поради възможното закръгляне на оставащите ходове до петдесетходовото правила в Syzygy ендшпил базата.';

  @override
  String get allSet => 'Готово!';

  @override
  String get importPgn => 'Въведи PGN';

  @override
  String get delete => 'Изтрий';

  @override
  String get deleteThisImportedGame => 'Желаете ли да изтриете играта?';

  @override
  String get replayMode => 'Режим на повторение';

  @override
  String get realtimeReplay => 'В реално време';

  @override
  String get byCPL => 'По CPL';

  @override
  String get enable => 'Включване';

  @override
  String get bestMoveArrow => 'Показване на най-добър ход';

  @override
  String get showVariationArrows => 'Показване на стрелки за вариациите';

  @override
  String get visualMotifs => 'Визуални мотиви';

  @override
  String get undefendedPieces => 'Незащитени фигури';

  @override
  String get pinnedPieces => 'Вързани фигури';

  @override
  String get checkableKing => 'Цар, изложен на шах';

  @override
  String get multipleLines => 'Множество ходове';

  @override
  String get multipleLinesDescription => 'Задайте броя на линиите за анализ и стрелките за ходове на дъската';

  @override
  String get searchTime => 'Време за търсене';

  @override
  String get searchTimeDescription => 'Задайте времето за анализ на нови позиции';

  @override
  String get threads => 'Нишки';

  @override
  String get threadsDescription => 'Задайте стойност под броя на нишките на вашия процесор; отметките показват безопасен избор';

  @override
  String get threadsDescriptionMobile => 'Повече нишки хабят батерията по-бързо, но подобряват анализа';

  @override
  String get cpus => 'Процесори';

  @override
  String get memory => 'Памет';

  @override
  String get memoryDescription => 'По-високите стойности могат да подобрят производителността';

  @override
  String get infiniteAnalysis => 'Неограничен анализ';

  @override
  String get removesTheDepthLimit => 'Анализът ще е безкраен, а компютърът ви - топъл';

  @override
  String get blunder => 'Груба грешка';

  @override
  String get mistake => 'Грешка';

  @override
  String get inaccuracy => 'Неточност';

  @override
  String get moveTimes => 'Време за ход';

  @override
  String get flipBoard => 'Завърти дъската';

  @override
  String get toggleLocalEngine => 'Toggle local engine';

  @override
  String get engineSettings => 'Engine settings';

  @override
  String get engine => 'Engine';

  @override
  String get enginesFromStrongestToWeakest => 'Engines from strongest to weakest';

  @override
  String get illegalPosition => 'Illegal position';

  @override
  String get threefoldRepetition => 'Тройно повторение';

  @override
  String get claimADraw => 'Обяви реми';

  @override
  String get drawClaimed => 'Обявено е реми';

  @override
  String get offerDraw => 'Предложи реми';

  @override
  String get draw => 'Реми';

  @override
  String get drawByMutualAgreement => 'Реми по взаимно съгласие';

  @override
  String get fiftyMovesWithoutProgress => 'Петдесет хода без напредък';

  @override
  String get currentGames => 'Текущи игри';

  @override
  String joinedX(String param) {
    return 'Присъедини се $param';
  }

  @override
  String get viewInFullSize => 'Гледай на пълен екран';

  @override
  String get logOut => 'Излез';

  @override
  String get signIn => 'Влез';

  @override
  String get rememberMe => 'Запомни ме';

  @override
  String get youNeedAnAccountToDoThat => 'Трябва Ви регистрация, за да направите това';

  @override
  String get signUp => 'Регистрирайте се';

  @override
  String get computersAreNotAllowedToPlay => 'Не е позволено използването на компютърна помощ. Моля, не си помагайте с програми за шах, архиви или други играчи по време на игра. Също, създаването на множество регистрации е силно непрепоръчително и ще се накаже с бан.';

  @override
  String get games => 'Игри';

  @override
  String get forum => 'Форум';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 написа по темата $param2';
  }

  @override
  String get latestForumPosts => 'Последни съобщения във форума';

  @override
  String get players => 'Играчи';

  @override
  String get friends => 'Приятели';

  @override
  String get otherPlayers => 'други играчи';

  @override
  String get discussions => 'Разговори';

  @override
  String get today => 'Днес';

  @override
  String get yesterday => 'Вчера';

  @override
  String get minutesPerSide => 'Време в минути';

  @override
  String get variant => 'Вариант';

  @override
  String get variants => 'Варианти';

  @override
  String get variantsDescription => 'Още начини за игра';

  @override
  String get timeControl => 'Времева контрола';

  @override
  String get realTime => 'Определено време';

  @override
  String get correspondence => 'Кореспондентски';

  @override
  String get daysPerTurn => 'Дни за ход';

  @override
  String get oneDay => 'Един ден';

  @override
  String get time => 'Време';

  @override
  String get rating => 'Рейтинг';

  @override
  String get ratingStats => 'Рейтинг статистика';

  @override
  String get username => 'Потребителско име';

  @override
  String get usernameOrEmail => 'Потребител или имейл';

  @override
  String get changeUsername => 'Промяна на потребителско име';

  @override
  String get changeUsernameNotSame => 'Единствено могат да се заменят малки с главни букви. Например, \"johndoe\" с \"JohnDoe\".';

  @override
  String get changeUsernameDescription => 'Промяна на потребителско име. Може да се извърши само веднъж и можете да сменяте единствено малки и главни букви.';

  @override
  String get signupUsernameHint => 'Изберете прилично потребителско име. Няма да можете да го смените по-късно и всички регистрации с нецензурни имена биват затворени!';

  @override
  String get signupEmailPromise => 'Ще ви изпращаме имейли само относно вашия профил и никога няма да споделяме адреса ви с трети страни.';

  @override
  String get password => 'Парола';

  @override
  String get showPassword => 'Show password';

  @override
  String get changePassword => 'Промяна на паролата';

  @override
  String get changeEmail => 'Промяна на имейла';

  @override
  String get email => 'Имейл';

  @override
  String get passwordReset => 'Задаване на нова парола';

  @override
  String get forgotPassword => 'Забравена парола?';

  @override
  String get error_weakPassword => 'Тази парола е често срещана и несигурна.';

  @override
  String get error_namePassword => 'Моля, не използвайте потребителското си име като парола.';

  @override
  String get blankedPassword => 'Използвали сте същата парола в друг сайт и той е бил компрометиран. За да гарантираме сигурността на вашия акаунт в Lichess, трябва да зададете нова парола. Благодарим ви за разбирането.';

  @override
  String get youAreLeavingLichess => 'Напускате Lichess';

  @override
  String get neverTypeYourPassword => 'Никога не използвайте паролата си за Lichess в друг сайт!';

  @override
  String proceedToX(String param) {
    return 'Продължи към $param';
  }

  @override
  String get passwordSuggestion => 'Не използвайте парола предложена от друг човек. Понеже може да ви открадне профила.';

  @override
  String get emailSuggestion => 'Не използвайте имейл адрес на друг човек. Понеже може да ви открадне профила.';

  @override
  String get emailConfirmHelp => 'Помощ за потвърждение на имейл';

  @override
  String get emailConfirmNotReceived => 'Не сте получили имейл за потвърждение на регистрацията ви?';

  @override
  String get whatSignupUsername => 'Кое потребителско име сте използвали, за да се регистрирате?';

  @override
  String usernameNotFound(String param) {
    return 'Не успяхме да намерим потребител с това име: $param.';
  }

  @override
  String get usernameCanBeUsedForNewAccount => 'Можете да използвате това потребителско име, за да създадете нов акаунт';

  @override
  String emailSent(String param) {
    return 'Изпратихме имейл до $param.';
  }

  @override
  String get emailCanTakeSomeTime => 'Пристигането му може да отнеме известно време.';

  @override
  String get refreshInboxAfterFiveMinutes => 'Изчакайте 5 минути и презаредете вашата поща.';

  @override
  String get checkSpamOrJunkFolder => 'If you do not receive a confirmation email, check your Spam or Junk folder. Be sure to indicate messages from lichess.org as safe and \"not spam\", so you can stay informed of important communications.';

  @override
  String sendEmailForAccountVerification(String param) {
    return 'Ако не можете да откриете имейла за потвърждение, изпратете съобщение до $param и ние ще потвърдим профила ви вместо вас.';
  }

  @override
  String accountConfirmed(String param) {
    return 'Потребителят $param е успешно потвърден.';
  }

  @override
  String accountCanLogin(String param) {
    return 'Сега можете да влезете в системата като $param.';
  }

  @override
  String get accountConfirmationEmailNotNeeded => 'Не е необходимо да получавате имейл за потвърждение.';

  @override
  String accountClosed(String param) {
    return 'Регистрацията $param е закрита.';
  }

  @override
  String accountRegisteredWithoutEmail(String param) {
    return 'Акаунтът $param е регистриран без имейл.';
  }

  @override
  String get rank => 'Класация';

  @override
  String rankX(String param) {
    return 'Класация: $param';
  }

  @override
  String get gamesPlayed => 'Изиграни игри';

  @override
  String get ok => 'ОК';

  @override
  String get cancel => 'Отказ';

  @override
  String get whiteRanOutOfTime => 'White ran out of time';

  @override
  String get blackRanOutOfTime => 'Black ran out of time';

  @override
  String get drawOfferSent => 'Изпратено предложение за реми';

  @override
  String get drawOfferAccepted => 'Предложението за реми е прието';

  @override
  String get whiteOffersDraw => 'Белите предлагат реми';

  @override
  String get blackOffersDraw => 'Черните предлагат реми';

  @override
  String get whiteDeclinesDraw => 'Белите отказват реми';

  @override
  String get blackDeclinesDraw => 'Черните отказват реми';

  @override
  String get yourOpponentOffersADraw => 'Твоят противник предлага реми';

  @override
  String get accept => 'Приеми';

  @override
  String get decline => 'Откажи';

  @override
  String get playingRightNow => 'Играещи сега';

  @override
  String get eventInProgress => 'Играещи сега';

  @override
  String get finished => 'Приключи';

  @override
  String get abortGame => 'Отмени играта';

  @override
  String get gameAborted => 'Играта е отменена';

  @override
  String get standard => 'Обикновен';

  @override
  String get customPosition => 'От позиция';

  @override
  String get unlimited => 'Неограничено';

  @override
  String get unlimitedDescription => 'Мислете колкото ви е необходимо';

  @override
  String get mode => 'Начин';

  @override
  String get casual => 'Приятелски';

  @override
  String get rated => 'С рейтинг';

  @override
  String get casualTournament => 'Приятелски';

  @override
  String get ratedTournament => 'С рейтинг';

  @override
  String get thisGameIsRated => 'Тази игра е с рейтинг';

  @override
  String get rematch => 'Повторна';

  @override
  String get rematchOfferSent => 'Предложението за повторна е изпратено';

  @override
  String get rematchOfferAccepted => 'Предложението за повторна е прието';

  @override
  String get rematchOfferCanceled => 'Предложението за повторна е отхвърлено';

  @override
  String get rematchOfferDeclined => 'Предложението за повторна е отказано';

  @override
  String get cancelRematchOffer => 'Откажи предложението';

  @override
  String get viewRematch => 'Виж продължението';

  @override
  String get confirmMove => 'Потвърждаване на хода';

  @override
  String get play => 'Играй';

  @override
  String get inbox => 'Входящи';

  @override
  String get chatRoom => 'Стая за чатене';

  @override
  String get loginToChat => 'Влез в профила си за чат';

  @override
  String get youHaveBeenTimedOut => 'Времето ви за изчакване изтече.';

  @override
  String get spectatorRoom => 'Гледачница';

  @override
  String get composeMessage => 'Съставяне на съобщение';

  @override
  String get subject => 'Тема';

  @override
  String get send => 'Подаване';

  @override
  String get incrementInSeconds => 'Добавка в секунди';

  @override
  String get freeOnlineChess => 'Безплатен онлайн шах';

  @override
  String get exportGames => 'Изтегли партиите';

  @override
  String get ratingFilter => 'Рейтингов филтър';

  @override
  String get thisAccountViolatedTos => 'Този профил е нарушил Условията за Ползване на Lichess';

  @override
  String get openingExplorerAndTablebase => '& - Изследовател на дебютите';

  @override
  String get takeback => 'Върни ход';

  @override
  String get proposeATakeback => 'Предложи връщане на ход';

  @override
  String get whiteProposesTakeback => 'Белите предлагат връщане на хода';

  @override
  String get blackProposesTakeback => 'Черните предлагат връщане на хода';

  @override
  String get takebackPropositionSent => 'Предложение за връщане на ход изпратено';

  @override
  String get whiteDeclinesTakeback => 'Белите отказаха връщането на хода';

  @override
  String get blackDeclinesTakeback => 'Черните отказаха връщането на хода';

  @override
  String get whiteAcceptsTakeback => 'Белите приеха връщането на хода';

  @override
  String get blackAcceptsTakeback => 'Черните приеха връщането на хода';

  @override
  String get whiteCancelsTakeback => 'Белите отмениха предложението за връщане';

  @override
  String get blackCancelsTakeback => 'Черните отмениха предложението за връщане';

  @override
  String get yourOpponentProposesATakeback => 'Вашият противник предлага връщане';

  @override
  String get bookmarkThisGame => 'Отбележи тази игра';

  @override
  String get tournament => 'Турнир';

  @override
  String get tournaments => 'Турнири';

  @override
  String get tournamentPoints => 'Точки от турнири';

  @override
  String get viewTournament => 'Виж турнира';

  @override
  String get backToTournament => 'Продължи турнира';

  @override
  String get noDrawBeforeSwissLimit => 'В турнир по швейцарската система не можете да предложите реми при по-малко от 30 хода.';

  @override
  String get thematic => 'Тематичен';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'Вашият $param рейтинг е условен';
  }

  @override
  String get cannotFilterByUnstableRating => 'It is not possible to filter by rating because your rating is not stable.\nPlaying rated games will increase stability.';

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return 'Вашият $param1 рейтинг ($param2) е твърде висок';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return 'Вашият топ седмичен $param1 рейтинг ($param2) е твърде висок';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return 'Вашият $param1 рейтинг ($param2) е твърде висок';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '$param2 рейтинг ≥ $param1';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '$param2 рейтинг ≤ $param1';
  }

  @override
  String mustBeInTeam(String param) {
    return 'Трябва да сте в отбора $param';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'Не сте в отбора $param';
  }

  @override
  String get backToGame => 'Връщане към играта';

  @override
  String get siteDescription => 'Безплатна онлайн шах игра. Играй шах сега в изчистен интерфейс. Без нужда от регистрация, реклами или добавки. Играй шах с компютъра, с приятели или случайни противници.';

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 се присъедини към отбор $param2';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 създаде отбор $param2';
  }

  @override
  String get startedStreaming => 'започна да излъчва';

  @override
  String xStartedStreaming(String param) {
    return '$param започна излъчване';
  }

  @override
  String get averageElo => 'Среден рейтинг на играчите';

  @override
  String get location => 'Местоположение';

  @override
  String get filterGames => 'Подбери игри';

  @override
  String get reset => 'Преустанови';

  @override
  String get apply => 'Подаване';

  @override
  String get save => 'Запази';

  @override
  String get leaderboard => 'Табло с водачите';

  @override
  String get positionAsImage => 'Position as image';

  @override
  String get gameAsGIF => 'Запазване на партията като гифче';

  @override
  String get playerNames => 'Имена на играчите';

  @override
  String get moveAnnotations => 'Преместване на анотациите';

  @override
  String get pasteTheFenStringHere => 'Постави FEN низа тук';

  @override
  String get pasteThePgnStringHere => 'Постави PGN низа тук';

  @override
  String get orUploadPgnFile => 'Или качете PGN файл';

  @override
  String get selectImage => 'Select image';

  @override
  String get continueFromHere => 'Продължаване от тук';

  @override
  String get toStudy => 'Разучи';

  @override
  String get importGame => 'Добави игра';

  @override
  String get importGameExplanation => 'При поставяне на PGN може да разгледате играта с чата,\nда получите компютърен анализ и линк за споделяне.';

  @override
  String get importGameDataPrivacyWarning => 'Този PGN е публично достъпен. За да импортирате партия поверително, използвайте студия.';

  @override
  String get thisIsAChessCaptcha => 'Това е шахматна CAPTCHA.';

  @override
  String get clickOnTheBoardToMakeYourMove => 'Играйте хода си на дъската и докажете че сте човек.';

  @override
  String get captcha_fail => 'Моля решете шахматната captcha';

  @override
  String get notACheckmate => 'Не е шах-и-мат';

  @override
  String get whiteCheckmatesInOneMove => 'Белите на ход, мат в един ход';

  @override
  String get blackCheckmatesInOneMove => 'Черните на ход, мат в един ход';

  @override
  String get retry => 'Опитай отново';

  @override
  String get reconnecting => 'Свързване';

  @override
  String get noNetwork => 'Офлайн';

  @override
  String friendsOnlineAndPlaying(String param1, String param2) {
    return 'Friends online: $param1\nFriends playing: $param2';
  }

  @override
  String get favoriteOpponents => 'Предпочитани съперници';

  @override
  String get follow => 'Следвай';

  @override
  String get following => 'Следвам';

  @override
  String get unfollow => 'Не следвай';

  @override
  String followX(String param) {
    return 'Последвай $param';
  }

  @override
  String unfollowX(String param) {
    return 'Прекрати следването на $param';
  }

  @override
  String get block => 'Блокирай';

  @override
  String get blocked => 'Блокирани';

  @override
  String get unblock => 'Отблокирай';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1 започна да следва $param2';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'Още';

  @override
  String get memberSince => 'Член от';

  @override
  String lastSeenActive(String param) {
    return 'Последно влизане $param';
  }

  @override
  String get player => 'Играч';

  @override
  String get list => 'Списък';

  @override
  String get graph => 'Графика';

  @override
  String get required => 'Изисквано.';

  @override
  String get openTournaments => 'Отворени турнири';

  @override
  String get duration => 'Времетраене';

  @override
  String get winner => 'Победител';

  @override
  String get standings => 'Класиране';

  @override
  String get createANewTournament => 'Създаване на нов турнир';

  @override
  String get tournamentCalendar => 'Календар с турнирите';

  @override
  String get conditionOfEntry => 'Условие за участие:';

  @override
  String get advancedSettings => 'Разширени настройки';

  @override
  String get safeTournamentName => 'Изберете много безопасно име за турнира.';

  @override
  String get inappropriateNameWarning => 'Нещо дори и леко неуместно може да доведе до затваряне на вашия акаунт.';

  @override
  String get emptyTournamentName => 'Ако оставите празно името, тогава турнирът ще бъде кръстен на случайно избран гросмайстор.';

  @override
  String get makePrivateTournament => 'Ограничи достъпа до турнира с парола';

  @override
  String get join => 'Включи се';

  @override
  String get withdraw => 'Напусни';

  @override
  String get points => 'Точки';

  @override
  String get wins => 'Победи';

  @override
  String get losses => 'Загуби';

  @override
  String get startingIn => 'Започва след';

  @override
  String standByX(String param) {
    return 'Приготви се, $param, играчите ще бъдат съчетани!';
  }

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Възобновяване';

  @override
  String get stop => 'Stop';

  @override
  String get youArePlaying => 'Играете!';

  @override
  String get winRate => 'Победи';

  @override
  String get performance => 'Производителност';

  @override
  String get tournamentComplete => 'Турнирът завърши';

  @override
  String get movesPlayed => 'Изиграни ходове';

  @override
  String get whiteWins => 'Белите печелят';

  @override
  String get blackWins => 'Черните печелят';

  @override
  String get drawRate => 'Ремита';

  @override
  String get draws => 'Равенства';

  @override
  String get averageOpponent => 'Среден противник';

  @override
  String get boardEditor => 'Шахматен редактор';

  @override
  String get setTheBoard => 'Подреди дъската';

  @override
  String get popularOpenings => 'Популярни дебюти';

  @override
  String get endgamePositions => 'Ендшпилни позиции';

  @override
  String chess960StartPosition(String param) {
    return 'Начална позиция в Chess960: $param';
  }

  @override
  String get randomChess960Position => 'Случайна Chess960 позиция';

  @override
  String get startPosition => 'Начална позиция';

  @override
  String get clearBoard => 'Празна дъска';

  @override
  String get loadPosition => 'Зареди позиция';

  @override
  String get isPrivate => 'Лично';

  @override
  String reportXToModerators(String param) {
    return 'Докладвай $param на съдийте';
  }

  @override
  String profileCompletion(String param) {
    return 'Завършеност на профила: $param';
  }

  @override
  String xRating(String param) {
    return '$param рейтинг';
  }

  @override
  String get ifNoneLeaveEmpty => 'При липса оставете празно';

  @override
  String get profile => 'Профил';

  @override
  String get editProfile => 'Редактирай профила';

  @override
  String get realName => 'Истинско име';

  @override
  String get setFlair => 'Изберете вашето емоджи';

  @override
  String get flair => 'Емоджи';

  @override
  String get youCanHideFlair => 'Съществува настройка за скриване на емблемите в целия сайт.';

  @override
  String get biography => 'Животопис';

  @override
  String get countryRegion => 'Държава или регион';

  @override
  String get thankYou => 'Благодаря!';

  @override
  String get socialMediaLinks => 'Връзки към социални медии';

  @override
  String get oneUrlPerLine => 'Един URL на ред.';

  @override
  String get inlineNotation => 'Вградена нотация';

  @override
  String get makeAStudy => 'За по-сигурно съхранение и споделяне, обмислете създаването на студия.';

  @override
  String get clearLocalData => 'Clear local data';

  @override
  String get previouslyOnLichessTV => 'Приключили игри';

  @override
  String get onlinePlayers => 'Играчи на линия';

  @override
  String get activePlayers => 'Дейни играчи';

  @override
  String get bewareTheGameIsRatedButHasNoClock => 'Внимание, играта е с рейтинг, но без часовник!';

  @override
  String get success => 'Успех';

  @override
  String get automaticallyProceedToNextGameAfterMoving => 'Автоматично преминаване към следващата игра след хода';

  @override
  String get autoSwitch => 'Автоматично превключване';

  @override
  String get puzzles => 'Задачи';

  @override
  String get onlineBots => 'Онлайн ботове';

  @override
  String get aboutBotsOnLichess => 'About bots on Lichess';

  @override
  String get featuredBots => 'Featured bots';

  @override
  String get tryPlayingTheseInnovativeChessEngines => 'Try playing these innovative chess engines! They are our favourites.';

  @override
  String get communityBots => 'Community bots';

  @override
  String get moreChessEnginesCreatedByTheLichessCommunity => 'More chess engines created by the Lichess community. They are hosted by their creators, and might not always be online.';

  @override
  String get name => 'Име';

  @override
  String get description => 'Описание';

  @override
  String get descPrivate => 'Вътрешно описание';

  @override
  String get descPrivateHelp => 'Описание, което ще бъде видимо само от членовете на отбора. Ако е дадено, то ще замени публичното описание което членовете на отбора виждат.';

  @override
  String get no => 'Не';

  @override
  String get yes => 'Да';

  @override
  String get website => 'Уебсайт';

  @override
  String get mobile => 'Мобилен';

  @override
  String get help => 'Помощ:';

  @override
  String get createANewTopic => 'Създаване на нова тема';

  @override
  String get topics => 'Теми';

  @override
  String get posts => 'Публикации';

  @override
  String get lastPost => 'Последна публикация';

  @override
  String get views => 'Преглеждания';

  @override
  String get replies => 'Отговори';

  @override
  String get replyToThisTopic => 'Отговори по този въпрос';

  @override
  String get reply => 'Отговор';

  @override
  String get reopen => 'Reopen';

  @override
  String get quote => 'Quote';

  @override
  String get postEdited => 'edited';

  @override
  String get message => 'Съобщение';

  @override
  String get createTheTopic => 'Създай тема';

  @override
  String get reportAUser => 'Докладвай потребител';

  @override
  String get user => 'Потребител';

  @override
  String get reason => 'Причина';

  @override
  String get cheat => 'Измама';

  @override
  String get troll => 'Вредител';

  @override
  String get other => 'Друго';

  @override
  String get reportCheatBoostHelp => 'Поставете линкът към играта/игрите и обяснете какво не е наред с поведението на този потребител. Не казвайте само \"мами\", а ни кажете как стигнахте до това заключение.';

  @override
  String get reportUsernameHelp => 'Обяснете защо потребителското име е обидно. Не казвайте само \"обидно/неуместно е\", а ни кажете как стигнахте до това заключение - особено ако обидата е прикрита, не е на английски, или е историческа или културна препратка.';

  @override
  String get processReportFasterInEnglish => 'We can process your report faster if you write in English.';

  @override
  String by(String param) {
    return 'от $param';
  }

  @override
  String importedByX(String param) {
    return 'Внесени от $param';
  }

  @override
  String get thisTopicIsNowClosed => 'Темата е затворена';

  @override
  String get blog => 'Блог';

  @override
  String get notes => 'Белeжки';

  @override
  String get typePrivateNotesHere => 'Запишете лични бележки тук';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Напишете лична бележка относно този потребител';

  @override
  String get noNoteYet => 'Още няма бележки';

  @override
  String get invalidUsernameOrPassword => 'Грешен потребител или парола';

  @override
  String get incorrectPassword => 'Неправилна парола';

  @override
  String get invalidAuthenticationCode => 'Невалиден код за удостоверяване';

  @override
  String get clearField => 'Изчисти полето';

  @override
  String get orSeparator => 'Или';

  @override
  String get logInByEmail => 'Вход с имейл';

  @override
  String get emailLoginInstructions => 'We will send you an email containing a link to log you in.';

  @override
  String get emailMeALink => 'Изпрати ми препратка на имейла';

  @override
  String get currentPassword => 'Текуща парола';

  @override
  String get newPassword => 'Нова парола';

  @override
  String get newPasswordAgain => 'Нова парола (пак)';

  @override
  String get newPasswordsDontMatch => 'Новите пароли не съвпадат';

  @override
  String get newPasswordStrength => 'Сила на паролата';

  @override
  String get clockInitialTime => 'Начално време на часовника';

  @override
  String get clockIncrement => 'Добавено време на часовника';

  @override
  String get privacy => 'Поверителност';

  @override
  String get privacyPolicy => 'Политика за поверителност';

  @override
  String get letOtherPlayersFollowYou => 'Позволи на другите играчи да ви следват';

  @override
  String get letOtherPlayersChallengeYou => 'Позволи на други играчи да ви предизвикват';

  @override
  String get letOtherPlayersInviteYouToStudy => 'Позволи на други играчи да те канят в студия';

  @override
  String get sound => 'Звук';

  @override
  String get none => 'Не';

  @override
  String get fast => 'Бързо';

  @override
  String get normal => 'Средно';

  @override
  String get slow => 'Бавно';

  @override
  String get insideTheBoard => 'На дъската';

  @override
  String get outsideTheBoard => 'Извън дъската';

  @override
  String get allSquaresOfTheBoard => 'Всички полета на дъската';

  @override
  String get onSlowGames => 'При бавни игри';

  @override
  String get always => 'Винаги';

  @override
  String get never => 'Никога';

  @override
  String get defeatOnly => 'Defeat only';

  @override
  String get drawAndDefeat => 'Draw and defeat';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 играе в $param2';
  }

  @override
  String get victory => 'Победа';

  @override
  String get defeat => 'Загуба';

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1 срещу $param2 в $param3';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1 срещу $param2 в $param3';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1 срещу $param2 в $param3';
  }

  @override
  String get timeline => 'Уведомления';

  @override
  String get starting => 'Начало:';

  @override
  String get allInformationIsPublicAndOptional => 'Всички данни са обществени и са по избор.';

  @override
  String get biographyDescription => 'Разкажете за себе си, какво харесвате в шахмата, вашите любими дебюти, игри, играчи…';

  @override
  String get listBlockedPlayers => 'Покажи блокираните играчи';

  @override
  String get human => 'Човек';

  @override
  String get computer => 'Компютър';

  @override
  String get side => 'Страна';

  @override
  String get clock => 'Часовник';

  @override
  String get opponent => 'Противник';

  @override
  String get learnMenu => 'Научи';

  @override
  String get studyMenu => 'Студия';

  @override
  String get practice => 'Упражнявайте се';

  @override
  String get community => 'Общност';

  @override
  String get tools => 'Средства';

  @override
  String get increment => 'Прибавяне';

  @override
  String get error_unknown => 'Невалидна стойност';

  @override
  String get error_required => 'Полето се изисква';

  @override
  String get error_email => 'Адресът на имейла е невалиден';

  @override
  String get error_email_acceptable => 'Този имейл адрес е неприемлив. Моля проверете дали сте го въвели правилно и опитайте отново.';

  @override
  String get error_email_unique => 'Този имейл адрес е невалиден или вече се използва';

  @override
  String get error_email_different => 'Това е текущият Ви имейл адрес';

  @override
  String error_minLength(String param) {
    return 'Трябва да е поне $param символа';
  }

  @override
  String error_maxLength(String param) {
    return 'Трябва да е максимум $param символа';
  }

  @override
  String error_min(String param) {
    return 'Трябва да е поне $param';
  }

  @override
  String error_max(String param) {
    return 'Трябва да е максимум $param';
  }

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'Ако рейтингът е ± $param';
  }

  @override
  String get ifRegistered => 'Ако са регистрирани';

  @override
  String get onlyExistingConversations => 'Само съществуващи дискусии';

  @override
  String get onlyFriends => 'Само приятели';

  @override
  String get menu => 'Меню';

  @override
  String get castling => 'Рокада';

  @override
  String get whiteCastlingKingside => 'Бели O-O';

  @override
  String get blackCastlingKingside => 'Черни O-O';

  @override
  String tpTimeSpentPlaying(String param) {
    return 'Прекарано време в игра: $param';
  }

  @override
  String get watchGames => 'Гледай на живо';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'Време пред TV: $param';
  }

  @override
  String get watch => 'Гледай';

  @override
  String get videoLibrary => 'Видеотека';

  @override
  String get streamersMenu => 'Поточно предаващи';

  @override
  String get mobileApp => 'Приложение за мобилни';

  @override
  String get webmasters => 'Уебмайстори';

  @override
  String get about => 'Относно';

  @override
  String aboutX(String param) {
    return 'Относно $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceChessServer(String param1, String param2) {
    return '$param1 е шахматен сървър който е безплатен ($param2), свободен, без реклами и с отворен код.';
  }

  @override
  String get really => 'наистина';

  @override
  String get lichessUpdates => 'Lichess feed';

  @override
  String get contribute => 'Принос';

  @override
  String get changelog => 'Changelog';

  @override
  String get termsOfService => 'Условия';

  @override
  String get titleVerification => 'Потвърждение на титлата';

  @override
  String get sourceCode => 'Изходен код';

  @override
  String get blockAds => 'Block ads';

  @override
  String get simultaneousExhibitions => 'Сеанси';

  @override
  String get host => 'Домакин';

  @override
  String hostColorX(String param) {
    return 'Домакин: $param';
  }

  @override
  String get yourPendingSimuls => 'Предстоящите ви сеанси';

  @override
  String get createdSimuls => 'Нови сеанси';

  @override
  String get hostANewSimul => 'Бъди домакин на сеанс';

  @override
  String get signUpToHostOrJoinASimul => 'Регистрация за участие в сеанс';

  @override
  String get noSimulFound => 'Сеансът не е намерен';

  @override
  String get noSimulExplanation => 'Този сеанс не съществува.';

  @override
  String get returnToSimulHomepage => 'Връщане към Главната страница';

  @override
  String get aboutSimul => 'Сеансът включва един играч срещу няколко други наведнъж.';

  @override
  String get aboutSimulImage => 'От 50 противника, Fischer спечели 47 игри, изравни 2 и загуби 1.';

  @override
  String get aboutSimulRealLife => 'Понятието е взето от събития в действителния свят. В действителния свят при сеансите приемащият сеанса се движи от маса на маса, за да играе хода си.';

  @override
  String get aboutSimulRules => 'Когато едновременното предизвикателство започне, всеки играч започва игра с приемащия, който играе с белите. Предизвикателството свършва когато всички игри са завършели.';

  @override
  String get aboutSimulSettings => 'Сеансите са винаги без рейтинг. Искане на повторна игра, връщане на ход и добавяне на време са изключени.';

  @override
  String get create => 'Създай';

  @override
  String get creatingASimul => 'Creating a simul lets you play against multiple opponents at the same time.';

  @override
  String get simulVariantsHint => 'Ако изберете няколко варианта, всеки играч може да избере кой да играе.';

  @override
  String get simulClockHint => 'Fischer-засичане на времето. Колкото повече играчи приемеш, толкова повече време ти е нужно.';

  @override
  String get simulAddExtraTime => 'Можеш да си прибавиш време, за да се справиш с предизвикателството.';

  @override
  String get extraClockTimeForHost => 'Extra clock time for the host:';

  @override
  String get simulAddExtraTimePerPlayer => 'Добавете начално време на Вашия часовник за всеки играч, който се присъедини към сеанса.';

  @override
  String get simulHostExtraTimePerPlayer => 'Допълнително време на организатора за всеки играч';

  @override
  String get lichessTournaments => 'Lichess състезания';

  @override
  String get tournamentFAQ => 'ЧЗВ относно състезанието';

  @override
  String get timeBeforeTournamentStarts => 'Време до началото на турнира';

  @override
  String get averageCentipawnLoss => 'Средна загуба в стотни на пешка';

  @override
  String get accuracy => 'Точност';

  @override
  String get keyboardShortcuts => 'Клавиатурни комбинации';

  @override
  String get keyMoveBackwardOrForward => 'назад/напред';

  @override
  String get keyGoToStartOrEnd => 'към началото/края';

  @override
  String get keyGoToPreviousOrNextLine => 'go to previous/next line';

  @override
  String get keyCycleSelectedVariation => 'Превключи избрания вариант';

  @override
  String get keyShowOrHideComments => 'покажи/скрий коментарите';

  @override
  String get keyShowOrHideCurrentVariation => 'show/hide current variation';

  @override
  String get keyEnterOrExitVariation => 'влез/излез от вариацията';

  @override
  String get keyPreviousBranch => 'Предишно разклонение';

  @override
  String get keyNextBranch => 'Следващо разклонение';

  @override
  String get toggleVariationArrows => 'Превключване на стрелките за варианти';

  @override
  String get cyclePreviousOrNextVariation => 'Превключи между предходна/следваща вариация';

  @override
  String get toggleGlyphAnnotations => 'Превключване на анотациите за ходове';

  @override
  String get togglePositionAnnotations => 'Превключване на анотациите за позиция';

  @override
  String get toggleObservationAnnotations => 'Превключване на анотациите за наблюдение';

  @override
  String get variationArrowsInfo => 'Стрелките за вариантите позволяват да навигирате без използване на списъка с ходове.';

  @override
  String get playSelectedMove => 'изиграй избраният ход';

  @override
  String get newTournament => 'Нов турнир';

  @override
  String get tournamentHomeTitle => 'Шахматният турнир включва различни времеви контроли и варианти';

  @override
  String get tournamentHomeDescription => 'Играй в състезания по бърз шахмат! Участвай в разписаните състезания или създай свое собствено. Bullet, Blitz, Classical, Chess960, King of the Hill, Threecheck и още възможности предоставящи безкрайна шахматна забава.';

  @override
  String get tournamentNotFound => 'Турнирът не е намерен';

  @override
  String get tournamentDoesNotExist => 'Този турнир не съществува.';

  @override
  String get tournamentMayHaveBeenCanceled => 'Може да е отменен, ако всички участници са напуснали преди да е започнало.';

  @override
  String get returnToTournamentsHomepage => 'Връщане към началната страница';

  @override
  String weeklyPerfTypeRatingDistribution(String param) {
    return 'Седмично разпределение на $param рейтинга';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'Вашият $param1 рейтинг е $param2.';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'Вие сте по-добър от $param1 от $param2 играчите.';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 в по-добър от $param2 от $param3 играчите.';
  }

  @override
  String betterThanPercentPlayers(String param1, String param2) {
    return 'По-добър от $param1 от $param2 играчите';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'Нямате установен $param рейтинг.';
  }

  @override
  String get yourRating => 'Вашият рейтинг';

  @override
  String get cumulative => 'С натрупване';

  @override
  String get glicko2Rating => 'Рейтинг по Glicko-2';

  @override
  String get checkYourEmail => 'Проверете имейла си';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'Изпратихме Ви имейл. Натиснете върху връзката в имейла, за да задействате регистрацията си.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'Ако не намирате имейла, проверете и на другите места където може бъде, като например кошче, спам, социални или други папки.';

  @override
  String get ifYouDoNotGetTheEmail => 'Ако не получите потвърждението до 5 минути:';

  @override
  String get checkAllEmailFolders => 'Проверете папката \"Спам\" и други подобни папки';

  @override
  String verifyYourAddress(String param) {
    return 'Уверете се, че $param е вашият адрес';
  }

  @override
  String weHaveSentYouAnEmailTo(String param) {
    return 'Изпратихме имейл на $param. Натиснете връзката в имейла, за да промените паролата на Вашата регистрация.';
  }

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return 'Със записването си, се съгласявате да спазвате нашите $param.';
  }

  @override
  String readAboutOur(String param) {
    return 'Прочетете за нашата $param.';
  }

  @override
  String get networkLagBetweenYouAndLichess => 'Мрежово забавяне между вас и lichess';

  @override
  String get timeToProcessAMoveOnLichessServer => 'Времето, което отнема на lichess сървъра, за да обработи един ход';

  @override
  String get downloadAnnotated => 'Свали анотирана';

  @override
  String get downloadRaw => 'Свали необработена';

  @override
  String get downloadImported => 'Свали добавена';

  @override
  String get downloadMyGames => 'Download my games';

  @override
  String get downloadAllGames => 'Изтегли всички партии';

  @override
  String get downloadResults => 'Download results';

  @override
  String get crosstable => 'Таблица';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => 'Може още да скролираш върху дъската, за да местиш ходовете.';

  @override
  String get scrollOverComputerVariationsToPreviewThem => 'Задръжте курсора над компютърните вариации за да ги прегледате.';

  @override
  String get analysisShapesHowTo => 'Натисни shift едновременно с ляво или дясно копче за да рисуваш кръгове и стрелки върху дъската.';

  @override
  String get primaryColorArrowsHowTo => 'Ctrl или Shift = червено; Command, Alt или Meta = синьо; по един клавиш от двете = жълто.';

  @override
  String get letOtherPlayersMessageYou => 'Разреши на другите да ви пишат';

  @override
  String get receiveForumNotifications => 'Получаване на съобщения когато сте споменати във форума';

  @override
  String get shareYourInsightsData => 'Споделете измерванията върху вашата игра';

  @override
  String get withNobody => 'С никой';

  @override
  String get withFriends => 'С приятели';

  @override
  String get withEverybody => 'С всеки';

  @override
  String get kidMode => 'Детски режим';

  @override
  String get kidModeIsEnabled => 'Детският режим е включен.';

  @override
  String get kidModeExplanation => 'В името на безопасността. В детския режим цялата комуникация в сайта е изключена. Включете детския режим, за да защитите вашите деца и ученици от другите потребители.';

  @override
  String inKidModeTheLichessLogoGetsIconX(String param) {
    return 'В детския режим логото на Lichess става $param, за да сте сигурни в безопасността на своите деца.';
  }

  @override
  String get askYourChessTeacherAboutLiftingKidMode => 'Вашата сметка се управлява. Попитайте учителя си по шахмат за вдигане на детския режим.';

  @override
  String get enableKidMode => 'Включване на детски режим';

  @override
  String get disableKidMode => 'Изключване на детски режим';

  @override
  String get security => 'Сигурност';

  @override
  String activeSessionsDescription(String param1, String param2) {
    return 'This is a list of devices and applications that are logged into your account. If you notice any suspicious activity, make sure to <a href=\'$param1\'>check your recovery email address</a> and <a href=\'$param2\'>change your password</a>.';
  }

  @override
  String get sessions => 'Заседания';

  @override
  String get revokeAllSessions => 'отмени всички сесии';

  @override
  String get playChessEverywhere => 'Играй шах навсякъде';

  @override
  String get everybodyGetsAllFeaturesForFree => 'Всеки взима всички възможности безплатно';

  @override
  String get viewTheSolution => 'Виж решението';

  @override
  String get noChallenges => 'Няма предизвикателства.';

  @override
  String get browserNotificationsDenied => 'Notification popups disabled by browser setting';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 води $param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 се присъедини към $param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1 хареса $param2';
  }

  @override
  String get like => 'Like';

  @override
  String get liked => 'Liked';

  @override
  String get quickPairing => 'Бърза игра';

  @override
  String get lobby => 'Лоби';

  @override
  String get anonymous => 'Анонимен';

  @override
  String yourScore(String param) {
    return 'Резултатът ви: $param';
  }

  @override
  String get language => 'Език';

  @override
  String get allLanguages => 'Всички езици';

  @override
  String get background => 'Фон';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Светъл';

  @override
  String get dark => 'Тъмен';

  @override
  String get picture => 'Picture';

  @override
  String get deviceTheme => 'Тема на устройството';

  @override
  String get roundness => 'Roundness';

  @override
  String get backgroundImage => 'Background image';

  @override
  String get backgroundImageUrl => 'URL адрес на фоновия образ:';

  @override
  String get imageOpacity => 'Image opacity';

  @override
  String get board => 'Дъска';

  @override
  String get size => 'Размер';

  @override
  String get opacity => 'Прозрачност';

  @override
  String get brightness => 'Яркост';

  @override
  String get contrast => 'Контраст';

  @override
  String get hue => 'Цветови тон';

  @override
  String get boardReset => 'Възстановяване на стандартните цветовете';

  @override
  String get pieceSet => 'Дизайн на фигури';

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get embedInYourWebsite => 'Вграждане в уебсайта ви';

  @override
  String get usernameAlreadyUsed => 'Потребителското име е заето. Опитайте с друго име.';

  @override
  String get usernamePrefixInvalid => 'Потребителското име трябва да започва с буква.';

  @override
  String get usernameSuffixInvalid => 'Потребителското име трябва да завършва с буква или число.';

  @override
  String get usernameCharsInvalid => 'Потребителското име трябва да съдържа само букви, цифри, долни черти и тирета. Не се допускат последователни долни черти и тирета.';

  @override
  String get usernameUnacceptable => 'Това потребителско име не е приемливо.';

  @override
  String get playChessInStyle => 'Играй шах в стил';

  @override
  String get chessBasics => 'Основи на шаха';

  @override
  String get coaches => 'Треньори';

  @override
  String get invalidPgn => 'Невалиден PGN';

  @override
  String get invalidFen => 'Невалиден FEN';

  @override
  String get custom => 'По избор';

  @override
  String get notifications => 'Известия';

  @override
  String notificationsX(String param1) {
    return 'Известия: $param1';
  }

  @override
  String perfRatingLabel(String param) {
    return 'Rating: $param.';
  }

  @override
  String yourRatingIsX(String param) {
    return 'Вашият рейтинг е $param';
  }

  @override
  String get practiceWithComputer => 'Практикуване с компютър';

  @override
  String anotherWasX(String param) {
    return 'Друг ход бе $param';
  }

  @override
  String bestWasX(String param) {
    return 'Най-добър ход е $param';
  }

  @override
  String get youBrowsedAway => 'Навигирахте към друг изглед';

  @override
  String get resumePractice => 'Подновяване на упражнението';

  @override
  String get drawByFiftyMoves => 'Играта е реми по правилото за петдесетте хода.';

  @override
  String get theGameIsADraw => 'Партията е реми.';

  @override
  String get computerThinking => 'Компютърът размишлява...';

  @override
  String get seeBestMove => 'Вижте най-добрия ход';

  @override
  String get hideBestMove => 'Скриване на най-добрия ход';

  @override
  String get getAHint => 'Подсказка';

  @override
  String get evaluatingYourMove => 'Оценяване на хода...';

  @override
  String get whiteWinsGame => 'Белите побеждават';

  @override
  String get blackWinsGame => 'Черните побеждават';

  @override
  String get learnFromYourMistakes => 'Учете се от грешките си';

  @override
  String get learnFromThisMistake => 'Поучете се от тази грешка';

  @override
  String get skipThisMove => 'Пропускане на този ход';

  @override
  String get next => 'Напред';

  @override
  String xWasPlayed(String param) {
    return 'Предишен ход: $param';
  }

  @override
  String get findBetterMoveForWhite => 'Намерете по-добър ход за белите';

  @override
  String get findBetterMoveForBlack => 'Намерете по-добър ход за черните';

  @override
  String get resumeLearning => 'Възобновяване на обучението';

  @override
  String get youCanDoBetter => 'Можете да го направите по-добре';

  @override
  String get tryAnotherMoveForWhite => 'Опитайте друг ход за белите';

  @override
  String get tryAnotherMoveForBlack => 'Опитайте друг ход за черните';

  @override
  String get solution => 'Решение';

  @override
  String get waitingForAnalysis => 'Чакане на анализ';

  @override
  String get noMistakesFoundForWhite => 'Не са намерени грешки за белите';

  @override
  String get noMistakesFoundForBlack => 'Не са намерени грешки за черните';

  @override
  String get doneReviewingWhiteMistakes => 'Приключен преглед за грешки на белите';

  @override
  String get doneReviewingBlackMistakes => 'Приключен преглед за грешки на черните';

  @override
  String get doItAgain => 'Направете го пак';

  @override
  String get reviewWhiteMistakes => 'Преглед на грешки при белите';

  @override
  String get reviewBlackMistakes => 'Преглед на грешки при черните';

  @override
  String get advantage => 'Предимство';

  @override
  String get opening => 'Дебют';

  @override
  String get middlegame => 'Мителшпил';

  @override
  String get endgame => 'Ендшпил';

  @override
  String get conditionalPremoves => 'Предварителен ход под условие';

  @override
  String get addCurrentVariation => 'Добавяне на настоящата вариация';

  @override
  String get playVariationToCreateConditionalPremoves => 'Изиграйте вариация за да създадете предварителни ходове под условие';

  @override
  String get noConditionalPremoves => 'Без предварителни ходове под условие';

  @override
  String playX(String param) {
    return 'Играй $param';
  }

  @override
  String challengeX(String param) {
    return 'Предизвикай $param';
  }

  @override
  String get showUnreadLichessMessage => 'Получихте лично съобщение от Lichess.';

  @override
  String get readTheMessage => 'Read the message';

  @override
  String get sorry => 'Съжалявам :(';

  @override
  String get weHadToTimeYouOutForAWhile => 'Наложи се да Ви сложим в принудителна почивка за известно време.';

  @override
  String get why => 'Защо?';

  @override
  String get pleasantChessExperience => 'Стремим се да доставим приятно удоволствие от Шаха на всеки.';

  @override
  String get goodPractice => 'С тази цел трябва да подсигурим, че всички играчи спазват добри практики.';

  @override
  String get potentialProblem => 'Ако е налице потенциален проблем, показваме това съобщение.';

  @override
  String get howToAvoidThis => 'Как да се избегне това?';

  @override
  String get playEveryGame => 'Играйте всяка игра, която започнете.';

  @override
  String get tryToWin => 'Опитайте да спечелите (или поне да свършите наравно) всяка игра, която играете.';

  @override
  String get resignLostGames => 'Предавайте се, когато играта е загубена (не оставяйте часовникът просто да спре).';

  @override
  String get temporaryInconvenience => 'Извиняваме се за временното неудобство';

  @override
  String get wishYouGreatGames => 'и Ви желаем чудесни игри на lichess.org.';

  @override
  String get thankYouForReading => 'Благодарим, че прочетохте това!';

  @override
  String get lifetimeScore => 'Общ резултат';

  @override
  String get currentMatchScore => 'Текущ резултат';

  @override
  String get agreementAssistance => 'Съгласявам се, че никога няма да получавам помощ по време на игра (от компютър, книга, база данни или друг човек).';

  @override
  String get agreementNice => 'Съгласявам се, че винаги ще уважавам другите играчи.';

  @override
  String agreementMultipleAccounts(String param) {
    return 'Съгласявам се, че няма да се регистрирам няколко пъти (с изключение на причините изброени в $param).';
  }

  @override
  String get searchOrStartNewDiscussion => 'Търси или започни нов разговор';

  @override
  String get edit => 'Редактиране';

  @override
  String get ultraBullet => 'UltraBullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Blitz';

  @override
  String get rapid => 'Ускорен';

  @override
  String get classical => 'Класически';

  @override
  String get ultraBulletDesc => 'Изключително бързи игри: под 30 секунди';

  @override
  String get bulletDesc => 'Много бързи игри: под 3 минути';

  @override
  String get blitzDesc => 'Бързи игри: 3 до 8 минути';

  @override
  String get rapidDesc => 'Ускорен (Rapid) шахмат: 8 до 25 минути';

  @override
  String get classicalDesc => 'Класически игри: над 25 минути';

  @override
  String get correspondenceDesc => 'Кореспондентски игри: един или повече дни на ход';

  @override
  String get puzzleDesc => 'Инструктор шахматни тактики';

  @override
  String get important => 'Важно';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'Вашият въпрос може вече да има отговор $param1';
  }

  @override
  String get inTheFAQ => 'в Ч.З.В.';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return 'За да докладвате потребител за нечестна игра или лошо поведение, $param1';
  }

  @override
  String get useTheReportForm => 'използвайте формуляра за докладване';

  @override
  String toRequestSupport(String param1) {
    return 'За да поискате помощ, $param1';
  }

  @override
  String get tryTheContactPage => 'опитайте страницата за контакти';

  @override
  String makeSureToRead(String param1) {
    return 'Моля прочетете $param1';
  }

  @override
  String get theForumEtiquette => 'правилата за етикет на форума';

  @override
  String get pleaseBeNiceInTheForum => 'Моля бъдете учтиви във форума.';

  @override
  String get thisTopicIsArchived => 'Тази тема е архивирана и не може да получава повече мнения.';

  @override
  String joinTheTeamXToPost(String param1) {
    return 'Присъединете се към $param1, за да публикувате в този форум';
  }

  @override
  String teamNamedX(String param1) {
    return 'отбора $param1';
  }

  @override
  String get youCannotPostYetPlaySomeGames => 'Все още не можете да публикувате във форумите. Изиграйте няколко игри!';

  @override
  String get subscribe => 'Абонирай се';

  @override
  String get unsubscribe => 'Отпиши ме';

  @override
  String mentionedYouInX(String param1) {
    return 'Ви спомена в \"$param1\".';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1 Ви спомена в \"$param2\".';
  }

  @override
  String invitedYouToX(String param1) {
    return 'Ви покани на \"$param1\".';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1 Ви покани на \"$param2\".';
  }

  @override
  String get youAreNowPartOfTeam => 'Сега сте в отбора.';

  @override
  String youHaveJoinedTeamX(String param1) {
    return 'Присъединихте се към \"$param1\".';
  }

  @override
  String get congratsYouWon => 'Поздравления, спечелихте!';

  @override
  String gameVsX(String param1) {
    return 'Партия срещу $param1';
  }

  @override
  String resVsX(String param1, String param2) {
    return '$param1 срещу $param2';
  }

  @override
  String get lostAgainstTOSViolator => 'Изгубили сте партия срещу някой който е нарушил правилата за ползване на Lichess';

  @override
  String refundXpointsTimeControlY(String param1, String param2) {
    return 'Възстановяване: $param1 $param2 точки.';
  }

  @override
  String get timeAlmostUp => 'Времето почти изтече!';

  @override
  String get clickToRevealEmailAddress => '[Щракнете, за да видите имейл адреса]';

  @override
  String get download => 'Изтегли';

  @override
  String get coachManager => 'Настройки за треньори';

  @override
  String get streamerManager => 'Настройки за стриймъри';

  @override
  String get cancelTournament => 'Отмяна на турнира';

  @override
  String get tournDescription => 'Описание на турнира';

  @override
  String get tournDescriptionHelp => 'Искате да кажете нещо специално на участниците? Моля бъдете кратки. За връзки можете да използвате Markdown: [name](https://url)';

  @override
  String get ratedFormHelp => 'Игрите са с рейтинг и влияят на рейтинга на играчите';

  @override
  String get onlyMembersOfTeam => 'Само членове на отбора';

  @override
  String get noRestriction => 'Без ограничение';

  @override
  String get minimumRatedGames => 'Минимален брой игри с рейтинг';

  @override
  String get minimumAccountAge => 'Minimum account age';

  @override
  String get titledPlayersBypassRestriction => 'Titled players bypass this restriction.';

  @override
  String get minimumRating => 'Минимален рейтинг';

  @override
  String get maximumWeeklyRating => 'Максимален седмичен рейтинг';

  @override
  String positionInputHelp(String param) {
    return 'За започва всяка игра от зададена позиция, въведете валиден FEN код. \nТова работи само за стандартни игри, но не с варианти. Можете да използвате $param за да създадете FEN позиция и след това да копирате кода тук.\nЗа да започват игрите от обичайната позиция, оставете полето празно.';
  }

  @override
  String get cancelSimul => 'Отмени сеанса';

  @override
  String get simulHostcolor => 'Цвят на домакина във всяка игра';

  @override
  String get estimatedStart => 'Очаквано време на започване';

  @override
  String simulFeatured(String param) {
    return 'Показва се на $param';
  }

  @override
  String simulFeaturedHelp(String param) {
    return 'Показвайте сеанса си всички на $param. Изключете за частни сеанси.';
  }

  @override
  String get simulDescription => 'Описание на сеанса';

  @override
  String get simulDescriptionHelp => 'Има ли нещо което искате да кажете на участниците?';

  @override
  String youCanFormatTextUsing(String param) {
    return 'You can format text using $param.';
  }

  @override
  String get embedsAvailable => 'Постави URL на партия или на глава от студия, за да ги вградиш.';

  @override
  String get inYourLocalTimezone => 'Във Вашата часова зона';

  @override
  String get tournChat => 'Чат в турнира';

  @override
  String get noChat => 'Без чат';

  @override
  String get onlyTeamLeaders => 'Само организаторите на отбора';

  @override
  String get onlyTeamMembers => 'Само членовете на отбора';

  @override
  String get moveListNavigation => 'Move list navigation';

  @override
  String get mouseTricks => 'Миши трик';

  @override
  String get toggleLocalAnalysis => 'Превключване на локален компютърен анализ';

  @override
  String get toggleAllAnalysis => 'Превключване на целия компютърен анализ';

  @override
  String get playComputerMove => 'Изиграй най-добрия компютърен ход';

  @override
  String get analysisOptions => 'Параметри на анализа';

  @override
  String get focusChat => 'Фокусирай текста';

  @override
  String get showHelpDialog => 'Показване на този диалогов прозорец за помощ';

  @override
  String get reopenYourAccount => 'Отворете отново акаунта Ви';

  @override
  String get reopenYourAccountDescription => 'Ако сте затворили акаунта си, но си промените решението, получавате един шанс да си върнете акаунта.';

  @override
  String get emailAssociatedToaccount => 'Имейл адресът асоцииран с този акаунт';

  @override
  String get sentEmailWithLink => 'Изпратихме Ви имейл с линк.';

  @override
  String get tournamentEntryCode => 'Код за участие в турнира';

  @override
  String get hangOn => 'Внимание!';

  @override
  String gameInProgress(String param) {
    return 'Имате текуща игра с $param.';
  }

  @override
  String get abortTheGame => 'Прекъсване на играта';

  @override
  String get resignTheGame => 'Предаване';

  @override
  String get youCantStartNewGame => 'You can\'t start a new game while it\'s your turn.';

  @override
  String get since => 'От';

  @override
  String get until => 'До';

  @override
  String get lichessDbExplanation => 'Игри с рейтинг измежду всички Lichess играчи';

  @override
  String get switchSides => 'Смени страната';

  @override
  String get closingAccountWithdrawAppeal => 'Закриването на регистрацията Ви ще оттегли Вашето обжалване';

  @override
  String get ourEventTips => 'Нашите съвети за организиране на събития';

  @override
  String get instructions => 'Инструкции';

  @override
  String get showMeEverything => 'Покажи ми всичко';

  @override
  String get lichessPatronInfo => 'Lichess is a charity and entirely free/libre open source software. We depend on user donations to support our operating costs, development, and content. Without our generous community, we would not be able to keep the site running. Thank you for joining us!';

  @override
  String get nothingToSeeHere => 'Засега тук няма нищо.';

  @override
  String get stats => 'Статистика';

  @override
  String get accessibility => 'Достъпност';

  @override
  String get enableBlindMode => 'Включи режима за незрящи';

  @override
  String get disableBlindMode => 'Изключи режима за незрящи';

  @override
  String get copyToClipboard => 'Копиране в клипборда';

  @override
  String get online => 'онлайн';

  @override
  String get offline => 'офлайн';

  @override
  String get search => 'Търсене';

  @override
  String get clearSearch => 'Изчистване на търсенето';

  @override
  String searchInX(String param) {
    return 'Search in \"$param\"';
  }

  @override
  String thereAreNoResultsForX(String param) {
    return 'Няма резултати за \"$param\"';
  }

  @override
  String get tags => 'Етикети';

  @override
  String get enPassant => 'Ан пасан';

  @override
  String get settings => 'Settings';

  @override
  String get verifyingYourDevice => 'Verifying your device...';

  @override
  String get chessOpenings => 'Chess openings';

  @override
  String get boards => 'Boards';

  @override
  String get write => 'Write';

  @override
  String get preview => 'Preview';

  @override
  String get done => 'Done';

  @override
  String opponentLeftCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Опонентът напусна играта. Можете да заявите победа след $count секунди.',
      one: 'Противникът напусна играта. Можете да заявите победа след $count секунди.',
    );
    return '$_temp0';
  }

  @override
  String mateInXHalfMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Мат в $count полухода',
      one: 'Мат в $count полуход',
    );
    return '$_temp0';
  }

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Груби грешки',
      one: '$count Груба грешка',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Грешки',
      one: '$count Грешка',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Неточности',
      one: '$count Неточност',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count играчи',
      one: '$count играч',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Партии',
      one: '$count Партия',
    );
    return '$_temp0';
  }

  @override
  String ratingXOverYGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рейтинг базирано на $param2 игри',
      one: '$count рейтинг базирано на $param2 игра',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Отбелязани',
      one: '$count Отбелязани',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дни',
      one: '$count ден',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минути',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Класирането се обновява на всеки $count минути',
      one: 'Класирането се обновява всяка минута',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пъзели',
      one: '$count задача',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count игри с вас',
      one: '$count игри с вас',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count оценени',
      one: '$count оценена',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count победи',
      one: '$count победи',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count загуби',
      one: '$count загуби',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count равенства',
      one: '$count равенства',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count текущи',
      one: '$count текуща',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дай $count sec',
      one: 'Дай $count sec',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count точки от турнира',
      one: '$count точка от турнира',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count студии',
      one: '$count студия',
    );
    return '$_temp0';
  }

  @override
  String nbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сеанса',
      one: '$count сеанс',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count оценени игри',
      one: '≥ $count оценена игра',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count $param2 оценени игри',
      one: '≥ $count $param2 оценена игра',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Трябва да изиграете още $count оценени $param2 игри',
      one: 'Трябва да изиграете още $count оценена $param2 игра',
    );
    return '$_temp0';
  }

  @override
  String needNbMoreGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Трябва да изиграете още $count оценени игри',
      one: 'Трябва да изиграете още $count оценена игра',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Добавени игри',
      one: '$count Добавени игри',
    );
    return '$_temp0';
  }

  @override
  String nbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приятели онлайн',
      one: '$count приятел онлайн',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count последователи',
      one: '$count последователи',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count следва',
      one: '$count следва',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count игри в ход',
      one: '$count игра в ход',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Max: $count знака.',
      one: 'Max: $count знака.',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блокирани играчи',
      one: '$count блокирани играчи',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Съобщения във форума',
      one: '$count Съобщения във форума',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisWeek(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 играчи тази седмица.',
      one: '$count $param2 играч тази седмица.',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Преведена на $count езика!',
      one: 'Преведена на $count езика!',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунди за първия ход',
      one: '$count секунда за първия ход',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунди',
      one: '$count секунда',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'и запиши $count като предварителен ход',
      one: 'и запиши $count като предварителен ход',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => 'Направете ход, за да започнете';

  @override
  String get stormYouPlayTheWhitePiecesInAllPuzzles => 'Играете с белите фигури във всички задачи';

  @override
  String get stormYouPlayTheBlackPiecesInAllPuzzles => 'Играете с черните фигури във всички задачи';

  @override
  String get stormPuzzlesSolved => 'решени пъзели';

  @override
  String get stormNewDailyHighscore => 'Нов дневен рекорд!';

  @override
  String get stormNewWeeklyHighscore => 'Нов седмичен рекорд!';

  @override
  String get stormNewMonthlyHighscore => 'Нов месечен рекорд!';

  @override
  String get stormNewAllTimeHighscore => 'Нов рекорд за всички времена!';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return 'Предишният рекорд беше $param';
  }

  @override
  String get stormPlayAgain => 'Играйте отново';

  @override
  String stormHighscoreX(String param) {
    return 'Рекорд: $param';
  }

  @override
  String get stormScore => 'Резултат';

  @override
  String get stormMoves => 'Ходове';

  @override
  String get stormAccuracy => 'Точност';

  @override
  String get stormCombo => 'Комбо';

  @override
  String get stormTime => 'Време';

  @override
  String get stormTimePerMove => 'Време на ход';

  @override
  String get stormHighestSolved => 'Най-сложната решена';

  @override
  String get stormPuzzlesPlayed => 'Изиграни задачи';

  @override
  String get stormNewRun => 'Нов опит (натисни: Интервал)';

  @override
  String get stormEndRun => 'Приключване на опита (натисни: Enter)';

  @override
  String get stormHighscores => 'Рекорди';

  @override
  String get stormViewBestRuns => 'Вижте най-добрите опити';

  @override
  String get stormBestRunOfDay => 'Най-добрият опит за деня';

  @override
  String get stormRuns => 'Опити';

  @override
  String get stormGetReady => 'Пригответе се!';

  @override
  String get stormWaitingForMorePlayers => 'Изчакване на още играчи...';

  @override
  String get stormRaceComplete => 'Надпреварата приключи!';

  @override
  String get stormSpectating => 'Наблюдаване';

  @override
  String get stormJoinTheRace => 'Влезте в надпреварата!';

  @override
  String get stormStartTheRace => 'Започни надпреварата';

  @override
  String stormYourRankX(String param) {
    return 'Вашето класиране: $param';
  }

  @override
  String get stormWaitForRematch => 'Изчакайте за реванш';

  @override
  String get stormNextRace => 'Следваща надпревара';

  @override
  String get stormJoinRematch => 'Започнете реванша';

  @override
  String get stormWaitingToStart => 'Изчакване на започването';

  @override
  String get stormCreateNewGame => 'Създайте нова игра';

  @override
  String get stormJoinPublicRace => 'Участвайте в публична надпревара';

  @override
  String get stormRaceYourFriends => 'Състезавайте се с приятели';

  @override
  String get stormSkip => 'пропусни';

  @override
  String get stormSkipHelp => 'Можете да пропуснете един ход на състезание:';

  @override
  String get stormSkipExplanation => 'Пропуснете този ход за да запазите комбинацията си! Можете да го направите само веднъж на състезание.';

  @override
  String get stormFailedPuzzles => 'Сгрешени задачи';

  @override
  String get stormSlowPuzzles => 'Бавни задачи';

  @override
  String get stormSkippedPuzzle => 'Пропусната задача';

  @override
  String get stormThisWeek => 'Тази седмица';

  @override
  String get stormThisMonth => 'Този месец';

  @override
  String get stormAllTime => 'За всички времена';

  @override
  String get stormClickToReload => 'Натиснете за да презаредите';

  @override
  String get stormThisRunHasExpired => 'Времето за този опит изтече!';

  @override
  String get stormThisRunWasOpenedInAnotherTab => 'Този опит беше отворен в друг таб!';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count опита',
      one: '1 опит',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изиграни $count опита от $param2',
      one: 'Изигран един опит от $param2',
    );
    return '$_temp0';
  }

  @override
  String get streamerLichessStreamers => 'Lichess стриймъри';

  @override
  String get studyPrivate => 'Лични';

  @override
  String get studyMyStudies => 'Моите студии';

  @override
  String get studyStudiesIContributeTo => 'Студии, в които участвам';

  @override
  String get studyMyPublicStudies => 'Моите публични студии';

  @override
  String get studyMyPrivateStudies => 'Моите лични студии';

  @override
  String get studyMyFavoriteStudies => 'Моите любими студии';

  @override
  String get studyWhatAreStudies => 'Какво представляват студиите?';

  @override
  String get studyAllStudies => 'Всички студии';

  @override
  String studyStudiesCreatedByX(String param) {
    return 'Студии, създадени от $param';
  }

  @override
  String get studyNoneYet => 'Все още няма.';

  @override
  String get studyHot => 'Популярни';

  @override
  String get studyDateAddedNewest => 'Дата на добавяне (най-нови)';

  @override
  String get studyDateAddedOldest => 'Дата на добавяне (най-стари)';

  @override
  String get studyRecentlyUpdated => 'Скоро обновени';

  @override
  String get studyMostPopular => 'Най-популярни';

  @override
  String get studyAlphabetical => 'Азбучно';

  @override
  String get studyRelevant => 'Релевантни';

  @override
  String get studyAddNewChapter => 'Добавяне на нов раздел';

  @override
  String get studyAddMembers => 'Добави членове';

  @override
  String get studyInviteToTheStudy => 'Покани в студията';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'Моля канете само хора, които познавате и които биха искали да се присъединят.';

  @override
  String get studySearchByUsername => 'Търсене по потребителско име';

  @override
  String get studySpectator => 'Зрител';

  @override
  String get studyContributor => 'Сътрудник';

  @override
  String get studyRemove => 'Remove';

  @override
  String get studyLeaveTheStudy => 'Напусни казуса';

  @override
  String get studyYouAreNowAContributor => 'Вече си сътрудник';

  @override
  String get studyYouAreNowASpectator => 'Вече си зрител';

  @override
  String get studyPgnTags => 'PGN тагове';

  @override
  String get studyLike => 'Харесай';

  @override
  String get studyNewTag => 'Нов таг';

  @override
  String get studyCommentThisPosition => 'Коментирай позицията';

  @override
  String get studyCommentThisMove => 'Коментирай хода';

  @override
  String get studyAnnotateWithGlyphs => 'Анотация със специални символи';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => 'Тази глава е твърде къса и не може да бъде анализирана.';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'Само сътрудниците в студията могат да поискат компютърен анализ.';

  @override
  String get studyMakeSureTheChapterIsComplete => 'Уверете се, че главата е завършена. Можете да пуснете анализ само веднъж.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'Всички синхронизирани членове остават на същата позиция';

  @override
  String get studyShareChanges => 'Споделете промените със зрителите и ги запазете на сървъра';

  @override
  String get studyPlaying => 'Играе се';

  @override
  String get studyShowResults => 'Резултати';

  @override
  String get studyShowEvalBar => 'Ленти за оценка';

  @override
  String get studyNext => 'Следваща';

  @override
  String get studyShareAndExport => 'Сподели';

  @override
  String get studyCloneStudy => 'Клонирай';

  @override
  String get studyStudyPgn => 'PGN на студията';

  @override
  String get studyChapterPgn => 'PGN на главата';

  @override
  String get studyCopyChapterPgn => 'Копирай PGN';

  @override
  String get studyCopyRawChapterPgn => 'Копирай чистия PGN';

  @override
  String get studyDownloadGame => 'Изтегли партия';

  @override
  String get studyStudyUrl => 'URL на студията';

  @override
  String get studyCurrentChapterUrl => 'URL на настоящата глава';

  @override
  String get studyPasteToEmbedChapterInForumOrBlog => 'You can paste this in the forum or your Lichess blog to embed the chapter.';

  @override
  String get studyStartAtInitialPosition => 'Започни от начална позиция';

  @override
  String studyStartAtX(String param) {
    return 'Започни от $param';
  }

  @override
  String get studyEmbedInYourWebsite => 'Вгради в твоя сайт или блог';

  @override
  String get studyReadMoreAboutEmbedding => 'Прочети повече за вграждането';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'Само публични казуси могат да бъдат вграждани!';

  @override
  String get studyOpen => 'Отвори';

  @override
  String studyXBroughtToYouByY(String param1, String param2) {
    return '$param1, предоставени от $param2';
  }

  @override
  String get studyStudyNotFound => 'Студията не е намерена';

  @override
  String get studyEditChapter => 'Промени глава';

  @override
  String get studyNewChapter => 'Нова глава';

  @override
  String studyImportFromChapterX(String param) {
    return 'Импортиране от $param';
  }

  @override
  String get studyOrientation => 'Ориентация';

  @override
  String get studyAnalysisMode => 'Режим на анализ';

  @override
  String get studyPinnedChapterComment => 'Коментар на главата';

  @override
  String get studySaveChapter => 'Запази глава';

  @override
  String get studyClearAnnotations => 'Изтрий анотациите';

  @override
  String get studyClearVariations => 'Изчисти вариациите';

  @override
  String get studyDeleteChapter => 'Изтрий глава';

  @override
  String get studyDeleteThisChapter => 'Изтриване на главата? Това е необратимо!';

  @override
  String get studyClearAllCommentsInThisChapter => 'Изтрий всички коментари, специални символи и нарисувани форми в главата?';

  @override
  String get studyRightUnderTheBoard => 'Точно под дъската';

  @override
  String get studyNoPinnedComment => 'Никакви';

  @override
  String get studyNormalAnalysis => 'Нормален анализ';

  @override
  String get studyHideNextMoves => 'Скриване на следващите ходове';

  @override
  String get studyInteractiveLesson => 'Интерактивен урок';

  @override
  String studyChapterX(String param) {
    return 'Глава: $param';
  }

  @override
  String get studyEmpty => 'Празна';

  @override
  String get studyStartFromInitialPosition => 'Започни от начална позиция';

  @override
  String get studyEditor => 'Редактор';

  @override
  String get studyStartFromCustomPosition => 'Започни от избрана позиция';

  @override
  String get studyLoadAGameByUrl => 'Зареди партии от URL';

  @override
  String get studyLoadAPositionFromFen => 'Зареди позиция от FEN';

  @override
  String get studyLoadAGameFromPgn => 'Зареди партии от PGN';

  @override
  String get studyAutomatic => 'Автоматичен';

  @override
  String get studyUrlOfTheGame => 'URL на партиите, по една на линия';

  @override
  String get studyCreateChapter => 'Създай';

  @override
  String get studyCreateStudy => 'Създай казус';

  @override
  String get studyEditStudy => 'Редактирай казус';

  @override
  String get studyVisibility => 'Видимост';

  @override
  String get studyPublic => 'Публични';

  @override
  String get studyUnlisted => 'Несподелени';

  @override
  String get studyInviteOnly => 'Само с покани';

  @override
  String get studyAllowCloning => 'Позволи клониране';

  @override
  String get studyNobody => 'Никой';

  @override
  String get studyOnlyMe => 'Само за мен';

  @override
  String get studyContributors => 'Сътрудници';

  @override
  String get studyMembers => 'Членове';

  @override
  String get studyEveryone => 'Всички';

  @override
  String get studyEnableSync => 'Разреши синхронизиране';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'Да: дръж всички на същата позиция';

  @override
  String get studyNoLetPeopleBrowseFreely => 'Не: позволи свободно разглеждане';

  @override
  String get studyPinnedStudyComment => 'Коментар на казуса';

  @override
  String get studyStart => 'Начало';

  @override
  String get studyClearChat => 'Изтрий чат съобщенията';

  @override
  String get studyDeleteTheStudyChatHistory => 'Изтриване на чат историята? Това е необратимо!';

  @override
  String get studyDeleteStudy => 'Изтрий казуса';

  @override
  String studyConfirmDeleteStudy(String param) {
    return 'Изтриване на целия казус? Това е необратимо! Въведете името на казуса за да потвърдите: $param';
  }

  @override
  String get studyWhereDoYouWantToStudyThat => 'Къде да бъде проучено това?';

  @override
  String get studyGoodMove => 'Добър ход';

  @override
  String get studyBrilliantMove => 'Отличен ход';

  @override
  String get studyInterestingMove => 'Интересен ход';

  @override
  String get studyDubiousMove => 'Съмнителен ход';

  @override
  String get studyOnlyMove => 'Единствен ход';

  @override
  String get studyZugzwang => 'Цугцванг';

  @override
  String get studyEqualPosition => 'Равна позиция';

  @override
  String get studyUnclearPosition => 'Неясна позиция';

  @override
  String get studyWhiteIsSlightlyBetter => 'Белите са малко по-добре';

  @override
  String get studyBlackIsSlightlyBetter => 'Черните са малко по-добре';

  @override
  String get studyWhiteIsBetter => 'Белите са по-добре';

  @override
  String get studyBlackIsBetter => 'Черните са по-добре';

  @override
  String get studyWhiteIsWinning => 'Белите печелят';

  @override
  String get studyBlackIsWinning => 'Черните печелят';

  @override
  String get studyNovelty => 'Нововъведeние';

  @override
  String get studyDevelopment => 'Развитие';

  @override
  String get studyInitiative => 'Инициатива';

  @override
  String get studyAttack => 'Атака';

  @override
  String get studyCounterplay => 'Контра атака';

  @override
  String get studyTimeTrouble => 'Проблем с времето';

  @override
  String get studyWithCompensation => 'С компенсация';

  @override
  String get studyWithTheIdea => 'С идеята';

  @override
  String get studyNextChapter => 'Следваща глава';

  @override
  String get studyPrevChapter => 'Предишна глава';

  @override
  String get studyStudyActions => 'Опции за учене';

  @override
  String get studyTopics => 'Теми';

  @override
  String get studyMyTopics => 'Моите теми';

  @override
  String get studyPopularTopics => 'Популярни теми';

  @override
  String get studyManageTopics => 'Управление на темите';

  @override
  String get studyBack => 'Обратно';

  @override
  String get studyPlayAgain => 'Играйте отново';

  @override
  String get studyWhatWouldYouPlay => 'Какво бихте играли в тази позиция?';

  @override
  String get studyYouCompletedThisLesson => 'Поздравления! Вие завършихте този урок.';

  @override
  String studyPerPage(String param) {
    return '$param на страница';
  }

  @override
  String get studyGetTheTour => 'Нужда от помощ? Направи обиколка!';

  @override
  String get studyWelcomeToLichessStudyTitle => 'Добре дошли в Lichess Study!';

  @override
  String get studyWelcomeToLichessStudyText => 'Това е споделена дъска за анализ.<br><br>Използвай я за анализиране и анотиране на партии,<br>обсъждане на позиции с приятели,<br>и разбира се, за шахматни уроци!<br><br>Това е мощен инструмент, нека отделим време, за да видим как работи.';

  @override
  String get studySharedAndSaveTitle => 'Споделено и запазено';

  @override
  String get studySharedAndSavedText => 'Другите членове виждат твоите ходове в реално време!<br>Освен това, всичко се запазва завинаги.';

  @override
  String get studyStudyMembersTitle => 'Членове на студията';

  @override
  String studyStudyMembersText(String param1, String param2) {
    return '$param1 Зрителите могат да разглеждат студията и да разговарят в чата.<br><br>$param2 Сътрудниците могат да правят ходове и да обновяват студията.';
  }

  @override
  String studyAddMembersText(String param) {
    return 'Кликни върху бутона $param.<br>След това реши кой може да сътрудничи и кой не.';
  }

  @override
  String get studyStudyChaptersTitle => 'Глави на студията';

  @override
  String get studyStudyChaptersText => 'Една студия може да съдържа няколко глави.<br>Всяка глава има собствена начална позиция и дърво с ходове.';

  @override
  String get studyCommentPositionTitle => 'Коментирай позиция';

  @override
  String studyCommentPositionText(String param) {
    return 'Кликни върху бутона $param или кликни с десен бутон върху списъка с ходове вдясно.<br>Коментарите се споделят и запазват.';
  }

  @override
  String get studyAnnotatePositionTitle => 'Анотирай позиция';

  @override
  String get studyAnnotatePositionText => 'Кликни върху бутона !? или кликни с десен бутон върху списъка с ходове вдясно.<br>Анотационните символи се споделят и запазват.';

  @override
  String get studyConclusionTitle => 'Благодарим за отделеното време';

  @override
  String get studyConclusionText => 'Можеш да намериш своите <a href=\'/study/mine/hot\'>предишни студии</a> в страницата на профила си.<br>Има също и <a href=\'//lichess.org/blog/V0KrLSkAAMo3hsi4/study-chess-the-lichess-way\'>блог публикация за студиите</a>.<br>Напредналите потребители може да натиснат „?“ за преглед на клавишните комбинации.<br>Приятно забавление!';

  @override
  String get studyCreateChapterTitle => 'Нека създадем глава към студията';

  @override
  String get studyCreateChapterText => 'Една студия може да има няколко глави.<br>Всяка глава има различно дърво с ходове<br>и може да бъде създадена по различни начини.';

  @override
  String get studyFromInitialPositionTitle => 'От начална позиция';

  @override
  String get studyFromInitialPositionText => 'Просто начална подредба на дъската за нова партия.<br>Подходящо за изследване на дебюти.';

  @override
  String get studyCustomPositionTitle => 'От позиция';

  @override
  String get studyCustomPositionText => 'Подреди дъската по свой начин.<br>Подходящо за изследване на ендшпили.';

  @override
  String get studyLoadGameFromTheWebTitle => 'Load a game from the web';

  @override
  String get studyLoadGameFromTheWebText => 'Paste a game URL<br>(like lichess.org/game/7fHIU0XI)<br>to load game moves in the chapter.';

  @override
  String get studyFromFenStringTitle => 'От FEN нотация';

  @override
  String get studyFromFenStringText => 'Постави позиция във FEN формат<br><i>4k3/4rb2/8/7p/8/5Q2/1PP5/1K6 w</i><br>за да започнеш главата от конкретна позиция.';

  @override
  String get studyFromPgnGameTitle => 'От PGN нотация';

  @override
  String get studyFromPgnGameText => 'Постави партия в PGN формат.<br>за да заредиш ходове, коментари и варианти в главата.';

  @override
  String get studyVariantsAreSupportedTitle => 'Студиите поддържат варианти';

  @override
  String get studyVariantsAreSupportedText => 'Да, можеш да изучаваш crazyhouse<br>и всички варианти в Lichess!';

  @override
  String get studyChapterConclusionText => 'Главите се запазват завинаги.<br>Приятно организиране на твоето шахматно съдържание!';

  @override
  String get studyDoubleDefeat => 'Взаимна загуба';

  @override
  String get studyBlackDefeatWhiteCanNotWin => 'Черните са победени, но белите не могат да спечелят';

  @override
  String get studyWhiteDefeatBlackCanNotWin => 'Белите са победени, но черните не могат да спечелят';

  @override
  String get studyAnalysisEditor => 'Analysis editor';

  @override
  String get studyClearLocal => 'Clear local analysis?';

  @override
  String get studyClearPublished => 'Clear published analysis?';

  @override
  String get studyRequestAServerAnalysis => 'Request a server analysis';

  @override
  String get studyAnalyzeOnYourDevice => 'Analyse on your device';

  @override
  String get studySearchChapters => 'Search chapters';

  @override
  String get studySearchGames => 'Search games';

  @override
  String studyNbChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Глави',
      one: '$count Глава',
    );
    return '$_temp0';
  }

  @override
  String studyNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Игри',
      one: '$count Игра',
    );
    return '$_temp0';
  }

  @override
  String studyNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Членове',
      one: '$count Член',
    );
    return '$_temp0';
  }

  @override
  String studyPasteYourPgnTextHereUpToNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paste games as PGN text here. For each game, a new chapter is created. The study can have up to $count chapters.',
      one: 'Paste your PGN text here, up to $count game.',
    );
    return '$_temp0';
  }

  @override
  String get teamTeam => 'Отбор';

  @override
  String get teamTeamUpdates => 'Team updates';

  @override
  String get teamIncorrectEntryCode => 'Грешен код за включване.';

  @override
  String teamBattleOfNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Битка между $count отбора',
      one: 'Битка между $count отбор',
    );
    return '$_temp0';
  }

  @override
  String teamNbLeadersPerTeam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лидери на отбор',
      one: 'Един лидер на отбор',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'Двуфакторно удостоверяване';

  @override
  String get tfaAuthenticationCode => 'Код за удостоверяване';

  @override
  String get tfaOpenTwoFactorApp => 'Отворете приложението за двуфакторно удостоверяване на устройството Ви за да намерите кода за удостоверяване и да потвърдите самоличността си.';

  @override
  String get timeagoJustNow => 'току що';

  @override
  String get timeagoRightNow => 'точно сега';

  @override
  String get timeagoCompleted => 'завършено';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count секунди',
      one: 'след $count секунда',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count минути',
      one: 'след $count минута',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count часа',
      one: 'след $count час',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count дни',
      one: 'след $count ден',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count седмици',
      one: 'след $count седмица',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count месеца',
      one: 'след $count месец',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'след $count години',
      one: 'след $count година',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'преди $count минути',
      one: 'преди $count минута',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Преди $count часа',
      one: 'преди $count час',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Преди $count дни',
      one: 'преди $count ден',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'преди $count седмици',
      one: 'преди $count седмица',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'преди $count месеца',
      one: 'преди $count месец',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'преди $count години',
      one: 'преди $count година',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'остават $count минути',
      one: 'остава $count минутa',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'остават $count часа',
      one: 'остава $count час',
    );
    return '$_temp0';
  }

  @override
  String get ublogCommunity => 'Общност';

  @override
  String ublogXBlog(String param) {
    return 'Блогът на $param';
  }

  @override
  String get ublogLatestBlogPosts => 'Последни публикации в блога';

  @override
  String get variantStandard => 'Стандартен';

  @override
  String get variantStandardTitle => 'Стандартни правила на шаха (ФИДЕ)';

  @override
  String get variantChess960 => 'Шах960';

  @override
  String get variantChess960Title => 'Началната подредба на фигурите на последния ред е произволна.';

  @override
  String get variantKingOfTheHill => 'Цар на хълма';

  @override
  String get variantKingOfTheHillTitle => 'Докарай царя си до центъра, за да спечелиш партията.';

  @override
  String get variantThreeCheck => 'Три шаха';

  @override
  String get variantThreeCheckTitle => 'Дай шах на противника 3 пъти, за да спечелиш.';

  @override
  String get variantAntichess => 'Антишах';

  @override
  String get variantAntichessTitle => 'Спечели, като загубиш всичките си фигури или останеш в пат.';

  @override
  String get variantAtomic => 'Атомен шах';

  @override
  String get variantAtomicTitle => 'Взриви противниковия цар, за да спечелиш.';

  @override
  String get variantHorde => 'Орда';

  @override
  String get variantHordeTitle => 'Едната страна разполага с войска от пешки срещу нормална армия.';

  @override
  String get variantRacingKings => 'Препускащи царе';

  @override
  String get variantRacingKingsTitle => 'Стигни пръв с царя си до другия край на дъската, за да спечелиш.';

  @override
  String get variantCrazyhouse => 'Крейзихаус';

  @override
  String get variantCrazyhouseTitle => 'Вместо ход, можеш да поставиш пленена фигура обратно на дъската.';

  @override
  String get variantFromPosition => 'От позиция';

  @override
  String get variantFromPositionTitle => 'Стандартен шах от зададена позиция';
}
