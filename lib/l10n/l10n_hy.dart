// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Armenian (`hy`).
class AppLocalizationsHy extends AppLocalizations {
  AppLocalizationsHy([String locale = 'hy']) : super(locale);

  @override
  String get mobileAcceptDraw => 'Accept draw?';

  @override
  String get mobileAccount => 'Account';

  @override
  String get mobileAccountPreferences => 'Հաշվի նախընտրություններ';

  @override
  String get mobileAccountPreferencesHelp => 'These preferences are applied to your Lichess account and will be used across all devices.';

  @override
  String get mobileAddToStudy => 'Add to study';

  @override
  String get mobileAllGames => 'All games';

  @override
  String get mobileAllowTakebacksAndHints => 'Allow takebacks and hints';

  @override
  String get mobileAppLogs => 'App logs';

  @override
  String get mobileAmoledBlack => 'Amoled black';

  @override
  String get mobileAreYouSure => 'Are you sure?';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Are you sure you want to download the NNUE file ($param)?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Board position in landscape mode';

  @override
  String get mobileBoardSettings => 'Board settings';

  @override
  String get mobileBronsteinDelay => 'Bronstein delay';

  @override
  String get mobileCancelTakebackOffer => 'Cancel takeback offer';

  @override
  String get mobileChallengeCreated => 'Challenge created: You will be notified when the game starts.\nYou can access it from the home tab.';

  @override
  String get mobileChallengeFromPosition => 'Challenge from position';

  @override
  String get mobileChapterName => 'Chapter Name';

  @override
  String get mobileChessEngine => 'Chess engine';

  @override
  String get mobileChooseCustomBackground => 'Choose a custom background';

  @override
  String get mobileClearButton => 'Clear';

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
  String get mobileCorrespondenceClearSavedMove => 'Clear saved move';

  @override
  String get mobileCustomizeButton => 'Customize';

  @override
  String get mobileCustomizeHomeTip => 'Tip: You can add more widgets to the Home Screen or remove those you don\'t need!';

  @override
  String get mobileCustomizeHomeTipDismiss => 'Dismiss';

  @override
  String get mobileDeleteAllLogsConfirmation => 'Do you want to delete all logs?';

  @override
  String get mobileDangerZone => 'Danger zone';

  @override
  String get mobileDeleteYourAccount => 'Delete your account';

  @override
  String get mobileDisplayModeCompact => 'Compact';

  @override
  String get mobileDisplayModeDetailed => 'Detailed';

  @override
  String get mobileDoYouAcceptChallenge => 'Do you accept the challenge?';

  @override
  String get mobileDownloadMyGames => 'Download my games';

  @override
  String get mobileFeedbackButton => 'Feedback';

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
    return 'Good day, $param';
  }

  @override
  String get mobileGoodDayWithoutName => 'Good day';

  @override
  String mobileGoodEvening(String param) {
    return 'Good evening, $param';
  }

  @override
  String get mobileGoodEveningWithoutName => 'Good evening';

  @override
  String get mobileGoodMoveButThereIsBetter => 'Good move, but there\'s better';

  @override
  String get mobileHello => 'Hello';

  @override
  String get mobileHomeTab => 'Գլխավոր էջ';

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
  String get mobileMustBeLoggedIn => 'You must be logged in to view this page.';

  @override
  String get mobileNbOfflinePuzzles => 'Offline puzzles';

  @override
  String get mobileNewGame => 'New game';

  @override
  String get mobileNextMistake => 'Next mistake';

  @override
  String get mobileNoSearchResults => 'No results';

  @override
  String get mobileNotFollowingAnyUser => 'You are not following any users.';

  @override
  String get mobileOkButton => 'Լավ';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'Opening Explorer is not available offline.';

  @override
  String get mobileOrImportPgnFile => 'Or import a PGN file';

  @override
  String get mobileOverTheBoard => 'Երկուսով խաղատախտակի առջև';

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
  String get mobilePerfShortPuzzle => 'Puzzle';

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
    return 'Players with \"$param\"';
  }

  @override
  String get mobilePositionLeft => 'Ձախից';

  @override
  String get mobilePositionRight => 'Աջից';

  @override
  String get mobilePracticeMode => 'Practice mode';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Magnify dragged piece';

  @override
  String get mobilePreviousPage => 'Previous';

  @override
  String get mobilePuzzleHistoryDescription => 'Review your past puzzle attempts.';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'Do you want to end this run?';

  @override
  String get mobilePuzzleStormFilterNothingToShow => 'Nothing to show, please change the filters';

  @override
  String get mobilePuzzleStormNothingToShow => 'Nothing to show. Play some runs of Puzzle Storm.';

  @override
  String get mobilePuzzleStormSubtitle => 'Solve as many puzzles as possible in 3 minutes.';

  @override
  String get mobilePuzzleThemesSubtitle => 'Play puzzles from your favorite openings, or choose a theme.';

  @override
  String get mobilePuzzlesTab => 'խնդիրներ';

  @override
  String get mobileRateThisApp => 'Rate this app';

  @override
  String get mobileRecentSearches => 'Recent searches';

  @override
  String get mobileRemoveBookmark => 'Remove bookmark';

  @override
  String get mobileSelectAStudy => 'Select a study';

  @override
  String get mobileSendMeACode => 'Send me a code';

  @override
  String get mobileServerAnalysis => 'Server analysis';

  @override
  String get mobileSettingsClockPosition => 'Ժամացույցի դիրքը';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Presets';

  @override
  String get mobileSettingsDraggedPieceTarget => 'Dragged piece target';

  @override
  String get mobileSettingsDraggedTargetCircle => 'Circle';

  @override
  String get mobileSettingsDraggedTargetSquare => 'Square';

  @override
  String get mobileSettingsDrawnShapeColor => 'Drawn shape color';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'This color is used for shapes drawn by hand using two fingers.';

  @override
  String get mobileSettingsHomeWidgets => 'Home widgets';

  @override
  String get mobileSettingsImmersiveMode => 'Immersive mode';

  @override
  String get mobileSettingsImmersiveModeSubtitle => 'Hide system UI while playing. Use this if you are bothered by the system\'s navigation gestures at the edges of the screen. Applies to game and puzzle screens.';

  @override
  String get mobileSettingsMaterialDifferenceCapturedPieces => 'Captured pieces';

  @override
  String get mobileSettingsPickAnImage => 'Pick an image';

  @override
  String get mobileSettingsPickAnImageBlur => 'Blur the image';

  @override
  String get mobileSettingsPickAnImageHelp => 'Custom background works only in dark mode. A dark image is recommended.';

  @override
  String get mobileSettingsPickAnImageHideBoard => 'Hide board';

  @override
  String get mobileSettingsPickAnImageShowBoard => 'Show board';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Swipe to display other backgrounds';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Either tap or drag';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Tap two squares';

  @override
  String get mobileSettingsPreferencesSaved => 'Your preferences have been saved in your Lichess account. They will be synchronized across all your devices.';

  @override
  String get mobileSettingsShapeDrawing => 'Shape drawing';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Draw shapes using two fingers: maintain one finger on an empty square and drag another finger to draw a shape.';

  @override
  String get mobileSettingsShowBorder => 'Show border';

  @override
  String get mobileSettingsTouchFeedback => 'Touch feedback';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'When enabled, the device will vibrate shortly when you move or capture a piece.';

  @override
  String get mobileShare => 'Share';

  @override
  String get mobileShareChallengeUrl => 'Share challenge URL';

  @override
  String get mobileShareGamePGN => 'Տարածել PGN -ն';

  @override
  String get mobileShareGameURL => 'Տարածել խաղի հղումը';

  @override
  String get mobileShareLocalAnalysisPgn => 'Share local analysis PGN';

  @override
  String get mobileSharePositionAsFEN => 'Share position as FEN';

  @override
  String get mobileSharePuzzle => 'Share this puzzle';

  @override
  String get mobileShowComments => 'Show comments';

  @override
  String get mobileShowEngineLines => 'Show engine lines';

  @override
  String get mobileShowEvaluationGauge => 'Show evaluation gauge';

  @override
  String get mobileShowResult => 'Show result';

  @override
  String get mobileSignInWithBrowser => 'Sign in with the browser';

  @override
  String get mobileSignInWithEmail => 'Sign in with an email';

  @override
  String get mobileSimpleDelay => 'Simple delay';

  @override
  String get mobileSmallBoard => 'Small board';

  @override
  String get mobileSomethingWentWrong => 'Something went wrong.';

  @override
  String get mobileSortFriends => 'Sort friends';

  @override
  String get mobileStopShowingThreat => 'Stop showing threat';

  @override
  String get mobileSystemColors => 'System colors';

  @override
  String get mobileTablebaseOffline => 'Tablebase is not available offline.';

  @override
  String get mobileTheme => 'Theme';

  @override
  String get mobileToBeAnnounced => 'To be announced';

  @override
  String get mobileTooManyLoginAttempts => 'Too many attempts. Please try again later.';

  @override
  String get mobileTournamentCompleted => 'Completed';

  @override
  String get mobileTournamentJumpToMyPage => 'Jump to my page';

  @override
  String mobileUnsupportedVariant(String param) {
    return '$param տարբերակն այս թարմացումը չի ապահովում.';
  }

  @override
  String get mobileUseSymmetricPieces => 'Use symmetric pieces';

  @override
  String get mobileViewGame => 'View Game';

  @override
  String get mobileViewLicenses => 'View licences';

  @override
  String get mobileWaitingForOpponentToJoin => 'Waiting for opponent to join...';

  @override
  String get mobileWatchTab => 'Դիտել';

  @override
  String get mobileWeWillEmailYouCode => 'We will email you a code to sign in with.';

  @override
  String get mobileYouCannotChallengeYourself => 'You cannot challenge yourself';

  @override
  String get activityActivity => 'Գործունեություն';

  @override
  String get activityHostedALiveStream => 'Անցկացվել է ուղիղ միացում';

  @override
  String activityRankedInSwissTournament(String param1, String param2) {
    return 'Վարկանիշը ≥ $param1 $param2-ում';
  }

  @override
  String get activitySignedUp => 'Գրանցում lichess.org-ում';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supported lichess.org for $count months as a $param2',
      one: 'Supported lichess.org for $count month as a $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPracticedNbPositions(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Practised $count positions on $param2',
      one: 'Practised $count position on $param2',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Լուծվել է $count տակտիկական գլուխկոտրուկ',
      one: 'Լուծվել է $count տակտիկական գլուխկոտրուկ',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count $param2 games',
      one: 'Played $count $param2 game',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Posted $count messages in $param2',
      one: 'Posted $count message in $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Կատարված է $count քայլ',
      one: 'Կատարված է $count քայլ',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'նամակագրությամբ $count խաղում',
      one: 'նամակագրությամբ $count խաղում',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ավարտված է նամակագրությամբ $count խաղ',
      one: 'Ավարտված է նամակագրությամբ $count խաղ',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbVariantGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Completed $count $param2 correspondence games',
      one: 'Completed $count $param2 correspondence game',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Started following $count players',
      one: 'Started following $count player',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gained $count new followers',
      one: 'Gained $count new follower',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hosted $count simultaneous exhibitions',
      one: 'Hosted $count simultaneous exhibition',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Participated in $count simultaneous exhibitions',
      one: 'Participated in $count simultaneous exhibition',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ստեղծվել են $count նոր ստուդիաներ',
      one: 'Ստեղծվել է $count նոր ստուդիա',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ավարտված են $count «Արենա» մրցաշարերը',
      one: 'Ավարտված է $count «Արենա» մրցաշարը',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param2, String param3, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count տեղ ($param2 % լավագույն)՝ $param4 մրցաշարում $param3 խաղերի արդյունքով',
      one: '$count տեղ ($param2 % լավագույն)՝ $param4 մրցաշարում $param3 խաղերի արդյունքով',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbSwissTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Competed in $count Swiss tournaments',
      one: 'Competed in $count Swiss tournament',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ընդունվել է $count թիմ',
      one: 'Ընդունվել է $count թիմ',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaArenaTournaments => '«Արենա» մրցաշարեր';

  @override
  String get arenaIsItRated => 'Ի՞նչ կլինի վարկանիշիս հետ';

  @override
  String get arenaWillBeNotified => 'Դուք կտեղեկացվեք մրցաշարի սկզբի մասին, այնպես որ հանգիստ սպասեք:';

  @override
  String get arenaIsRated => 'Այս մրցաշարում վարկանիշի հաշվարկ կա, այնպես որ այն կազդի Ձեր վարկանիշի վրա:';

  @override
  String get arenaIsNotRated => 'Այս մրցաշարը առանց վարկանիշի է և այն չի ազդի Ձեր վարկանիշի վրա:';

  @override
  String get arenaSomeRated => 'Որոշ մրցաշարեր վարկանիշի հաշվարկով են և կազդեն Ձեր վարկանիշի վրա:';

  @override
  String get arenaHowAreScoresCalculated => 'Ինչպե՞ս են հաշվարկվում միավորները';

  @override
  String get arenaHowAreScoresCalculatedAnswer => 'Հաղթանակը գնահատվում է 2 միավոր, ոչ-ոքին՝ 1, իսկ պարտության համար միավոր չի տրվում:\nԵթե հաղթում եք երկու խաղում անընդմեջ՝ ակտիվանում է միավորների կրկնապատկումը, որը ցուցադրվում է կրակի պատկերով:\nՀաջորդ խաղերում նույնպես միավորները կկրկնապատկվեն՝ մինչև առաջին պարտություն:\nԱյսինքն` հաղթանակը 4 միավոր է, ոչ-ոքին՝ 2 , իսկ պարտությունը՝ 0:\n\nՕրինակ, երկու հաղթանակը և ոչ-ոքին իրար հետ ընդհանուր կդառնան 6 միավոր՝ 2 + 2 + (2 х 1)։';

  @override
  String get arenaBerserk => 'Բերսերքն Արենայում';

  @override
  String get arenaBerserkAnswer => 'Եթե խաղից առաջ խաղացողը սեղմում է Բերսերքի կոճակը, ապա կորցնում է իր ժամանակի կեսը, սակայն հաղթանակի դեպքում ստանում է լրացուցիչ միավոր:\n\nԺամանակի ավելացման դեպքում էլ Բերսերքը չեղարկում է այդ ավելացումը (1+2-ը բացառություն է՝ այն դառնում է 1+0)։\n\nԲերսերքը հասանելի չէ 0 րոպեով սկսվող պարտիաներում՝ (0+1, 0+2)։\n\nԲերսերքը կտա Ձեզ հավելյալ միավոր, եթե պարտիայում կատարվել է ամենաքիչը 7 քայլ:';

  @override
  String get arenaHowIsTheWinnerDecided => 'Ինչպե՞ս է որոշվում հաղթողը';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'Հաղթող է ճանաչվում այն մասնակիցը, ով հատկացված ժամանակում կհավաքի ամենաշատ միավորները:';

  @override
  String get arenaHowArePlayersPaired => 'How are players paired?';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'Մրցաշարի սկզբում զույգերը կազմվում են ըստ անհատական վարկանիշների:\nԽաղի ավարտից հետո սեղմեք «Դեպի մրցաշար» վերադարձի կոճակը, որից հետո Դուք կստանաք նոր մրցակից՝ ըստ Ձեր զբաղեցրած դիրքի: Վիճակահանությունը կտևի ոչ այդքան երկար, սակայն բոլորի հետ խաղալ չեք կարող, միայն Ձեր մոտակայքում գտնվող խաղացողներից կկազմվի զույգը:\nԽաղացեք արագ և վերադարձեք մրցաշարի հիմնական էջ, որպեսզի խաղաք շատ խաղեր և հավաքեք շատ միավորներ:';

  @override
  String get arenaHowDoesItEnd => 'Ինչպե՞ս է ավարտվում մրցաշարը';

  @override
  String get arenaHowDoesItEndAnswer => 'Մրցաշարում գործում է ժամանակի հետհաշվարկ։ Երբ այն հասնում է զրոյի, մրցաշարային միավորները սառեցվում են, և հայտարարվում է հաղթողը։ Այդ պահին խաղացվող բոլոր պարտիաները պետք է ավարտվեն (և եթե մրցաշարը վարկանիշային է, կազդեն վարկանիշի վրա), բայց մրցաշարում դրանք չեն հաշվարկվի։';

  @override
  String get arenaOtherRules => 'Կարևոր այլ կանոններ';

  @override
  String get arenaThereIsACountdown => 'Ժամանակի հետհաշվարկը մինչև Ձեր առաջին քայլն է։ Եթե ​​այդ ընթացքում քայլ չկատարեք, ապա հաղթանակը կշնորհվի մրցակցին։';

  @override
  String get arenaThisIsPrivate => 'Սա փակ մրցաշար է';

  @override
  String arenaShareUrl(String param) {
    return 'Խաղացողների հրավիրելու համար տարածիր այս հղումը՝ $param';
  }

  @override
  String arenaDrawStreakStandard(String param) {
    return 'Ոչ-ոքիների շարք. եթե խաղացողն «Արենայում» ունի մի քանի հաջորդական ոչ-ոքի, ապա միավոր տրվում է միայն առաջին ոչ-ոքիի համար կամ այն ոչ-ոքիի համար, որը կտևի ավելին, քան $param քայլը ստանդարտ տարբերակում։ Ոչ-ոքիների շարքը կարելի է ընդհատել միայն հաղթանակով, բայց ոչ պարտությամբ կամ մեկ այլ ոչ-ոքիով։';
  }

  @override
  String get arenaDrawStreakVariants => 'Ոչ-ոքի ավարտված պարտիաների նվազագույն քայլերի քանակը, որի համար տրվում են միավորներ. կախված է խաղի տարբերակից։ Ներքևի աղյուսակում բերված են յուրաքանչյուր տարբերակի համար սահմանային արժեքները։';

  @override
  String get arenaVariant => 'Տարբերակ';

  @override
  String get arenaMinimumGameLength => 'Քայլերի նվազագույն քանակ';

  @override
  String get arenaHistory => '«Արենայի» պատմություն';

  @override
  String get arenaNewTeamBattle => 'Նոր միջակումբային մրցաշար';

  @override
  String get arenaStartDate => 'Start date';

  @override
  String get arenaEntryConditions => 'Entry conditions';

  @override
  String get arenaCustomStartDate => 'Սկսելու հատուկ ամսաթիվ';

  @override
  String get arenaCustomStartDateHelp => 'Ձեր ժամագոտում։ Դա կանխորոշում է «Մրցաշարի մեկնարկին մնացել է» կարգավորումը';

  @override
  String get arenaAllowBerserk => 'Թույլատրել Բերսերքը';

  @override
  String get arenaAllowBerserkHelp => 'Խաղացողներին թույլատրում է ստանալ լրացուցիչ միավորներ, եթե նրանք կրճատեն իրենց խաղաժամանակը կիսով չափ';

  @override
  String get arenaAllowChatHelp => 'Խաղացողներին թույլատրել քննարկումը զրուցարանում';

  @override
  String get arenaArenaStreaks => '«Արենայի» շարքեր';

  @override
  String get arenaArenaStreaksHelp => 'Երկու անընդմեջ հաղթանակից հետո յուրաքանչյուր հաջորդ հաղթանակը տալիս է ոչ թե 2, այլ 4 միավոր։';

  @override
  String get arenaNoBerserkAllowed => 'Բերսերկ չի թույլատրվում';

  @override
  String get arenaNoArenaStreaks => 'Առանց Արենայի շարքեր';

  @override
  String get arenaAveragePerformance => 'Միջին պերֆորմանս';

  @override
  String get arenaAverageScore => 'Միավորների միջին քանակ';

  @override
  String get arenaMyTournaments => 'Իմ մրցաշարերը';

  @override
  String get arenaEditTournament => 'Edit tournament';

  @override
  String get arenaEditTeamBattle => 'Edit team battle';

  @override
  String get arenaDefenderLabel => 'Defender:';

  @override
  String get arenaPickYourTeam => 'Pick your team';

  @override
  String get arenaWhichTeamWillYouRepresentInThisBattle => 'Which team will you represent in this battle?';

  @override
  String get arenaYouMustJoinOneOfTheseTeamsToParticipate => 'You must join one of these teams to participate!';

  @override
  String get arenaCreated => 'Created';

  @override
  String get arenaRecentlyPlayed => 'Last played';

  @override
  String get arenaBestResults => 'Best results';

  @override
  String get arenaTournamentStats => 'Tournament stats';

  @override
  String get arenaRankAverageHelp => 'Your rank average represents your typical finishing position, relative to the total number of players in each tournament.\nThis is a measure of your tournament placement, not your general rating.\n\nFor example, a rank average of 3% means you typically finish in the top 3% (such as 30th place out of 1,000 players).';

  @override
  String get arenaMedians => 'medians';

  @override
  String arenaAllAveragesAreX(String param) {
    return 'All averages on this page are $param.';
  }

  @override
  String get arenaTotal => 'Total';

  @override
  String get arenaPointsAvg => 'Points average';

  @override
  String get arenaPointsSum => 'Points sum';

  @override
  String get arenaRankAvg => 'Rank average';

  @override
  String get arenaTournamentWinners => 'Tournament winners';

  @override
  String get arenaTournamentShields => 'Tournament shields';

  @override
  String get arenaOnlyTitled => 'Only titled players';

  @override
  String get arenaOnlyTitledHelp => 'Require an official title to join the tournament';

  @override
  String get arenaTournamentPairingsAreNowClosed => 'The tournament pairings are now closed.';

  @override
  String get arenaBerserkRate => 'Berserk rate';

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
      other: 'Ոչ-ոքին առաջին $count քայլերին միավոր չի բերի։',
      one: 'Ոչ-ոքին առաջին $count քայլերին միավոր չի բերի։',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Դիտել բոլոր $count ակումբները',
      one: 'Դիտել ակումբը',
    );
    return '$_temp0';
  }

  @override
  String get broadcastBroadcasts => 'Հեռարձակումներ';

  @override
  String get broadcastMyBroadcasts => 'Իմ հեռարձակումները';

  @override
  String get broadcastLiveBroadcasts => 'Մրցաշարի ուղիղ հեռարձակումներ';

  @override
  String get broadcastBroadcastCalendar => 'Broadcast calendar';

  @override
  String get broadcastNewBroadcast => 'Նոր ուղիղ հեռարձակում';

  @override
  String get broadcastSubscribedBroadcasts => 'Բաժանորդագրված հեռարձակումներ';

  @override
  String get broadcastAboutBroadcasts => 'About broadcasts';

  @override
  String get broadcastHowToUseLichessBroadcasts => 'How to use Lichess Broadcasts.';

  @override
  String get broadcastTheNewRoundHelp => 'The new round will have the same members and contributors as the previous one.';

  @override
  String get broadcastAddRound => 'Ավելացնել խաղափուլ';

  @override
  String get broadcastOngoing => 'Ընթացիկ';

  @override
  String get broadcastUpcoming => 'Առաջիկայում սպասվող';

  @override
  String get broadcastRoundName => 'Խաղափուլի անվանում';

  @override
  String get broadcastTournamentName => 'Մրցաշարի անվանում';

  @override
  String get broadcastTournamentDescription => 'Իրադարձության համառոտ նկարագրություն';

  @override
  String get broadcastFullDescription => 'Իրադարձության ամբողջական նկարագրություն';

  @override
  String broadcastFullDescriptionHelp(String param1, String param2) {
    return 'Optional long description of the event. You can use $param1 for additional formatting options. Length must be less than $param2 characters.';
  }

  @override
  String get broadcastSourceSingleUrl => 'PGN Source URL';

  @override
  String get broadcastSourceUrlHelp => 'URL that Lichess will check to get PGN updates. It must be publicly accessible from the Internet.';

  @override
  String get broadcastSourceGameIds => 'Up to 64 Lichess game IDs, separated by spaces.';

  @override
  String broadcastStartDateTimeZone(String param) {
    return 'Start date in the tournament local timezone: $param';
  }

  @override
  String get broadcastStartDateHelp => 'Լրացուցիչ, եթե գիտեք, թե երբ է սկսվելու իրադարձությունը';

  @override
  String get broadcastCurrentGameUrl => 'Ընթացիկ պարտիայի URL-հասցեն';

  @override
  String get broadcastDownloadAllRounds => 'Բեռնել բոլոր խաղափուլերը';

  @override
  String get broadcastShareThisBroadcastByUrl => 'Share this broadcast by URL';

  @override
  String get broadcastDownloadPgn => 'Download PGN';

  @override
  String get broadcastResetRound => 'Հեռացնել այս խաղափուլը';

  @override
  String get broadcastDeleteRound => 'Հեռացնել այս խաղափուլը';

  @override
  String get broadcastPermanentlyDeleteRound => 'Permanently delete this round and all its games?';

  @override
  String get broadcastDeleteAllGamesOfThisRound => 'Delete all games of this round. The source will need to be active in order to re-create them.';

  @override
  String get broadcastEditRoundStudy => 'Խմբագրել խաղափուլի ստուդիան';

  @override
  String get broadcastDeleteTournament => 'Հեռացնել այս մրցաշարը';

  @override
  String get broadcastPermanentlyDeleteTournament => 'Permanently delete this tournament, including all rounds and games?';

  @override
  String get broadcastShowScores => 'Show player scores based on game results';

  @override
  String get broadcastReplacePlayerTags => 'Optional: replace player names, ratings and titles';

  @override
  String get broadcastFideFederations => 'FIDE federations';

  @override
  String get broadcastTop10Rating => 'Top 10 rating';

  @override
  String get broadcastFidePlayers => 'FIDE players';

  @override
  String get broadcastFidePlayerNotFound => 'FIDE player not found';

  @override
  String get broadcastFideProfile => 'FIDE profile';

  @override
  String get broadcastFederation => 'Federation';

  @override
  String get broadcastAge => 'Age';

  @override
  String get broadcastUnrated => 'Unrated';

  @override
  String get broadcastRecentTournaments => 'Recent tournaments';

  @override
  String get broadcastOpenLichess => 'Open in Lichess';

  @override
  String get broadcastTeams => 'Teams';

  @override
  String get broadcastBoards => 'Boards';

  @override
  String get broadcastOverview => 'Overview';

  @override
  String get broadcastSubscribeTitle => 'Subscribe to be notified when each round starts. You can toggle bell or push notifications for broadcasts in your account preferences.';

  @override
  String get broadcastUploadImage => 'Upload tournament image';

  @override
  String get broadcastNoBoardsYet => 'No boards yet. These will appear once games are uploaded.';

  @override
  String get broadcastNoPlayersYet => 'No players yet. They will appear once games are uploaded.';

  @override
  String broadcastBoardsCanBeLoaded(String param) {
    return 'Boards can be loaded with a source or via the $param';
  }

  @override
  String broadcastStartsAfter(String param) {
    return 'Starts after $param';
  }

  @override
  String get broadcastStartVerySoon => 'The broadcast will start very soon.';

  @override
  String get broadcastNotYetStarted => 'The broadcast has not yet started.';

  @override
  String get broadcastOfficialWebsite => 'Official website';

  @override
  String get broadcastOfficialStandings => 'Official standings';

  @override
  String get broadcastRegulations => 'Regulations';

  @override
  String broadcastIframeHelp(String param) {
    return 'Find more options on the $param.';
  }

  @override
  String get broadcastWebmastersPage => 'Webmasters page';

  @override
  String get broadcastEmbedThisBroadcast => 'Embed this broadcast in your website';

  @override
  String get broadcastRatingDiff => 'Rating diff';

  @override
  String get broadcastGamesThisTournament => 'Games in this tournament';

  @override
  String get broadcastScore => 'Score';

  @override
  String get broadcastStandingsDisclaimer => 'Standings are calculated using broadcasted games and may differ from official results.';

  @override
  String get broadcastAllTeams => 'All teams';

  @override
  String get broadcastTournamentFormat => 'Tournament format';

  @override
  String get broadcastTournamentLocation => 'Event location';

  @override
  String get broadcastTopPlayers => 'Top players';

  @override
  String get broadcastTimezone => 'Time zone';

  @override
  String get broadcastFideRatingCategory => 'FIDE rating category';

  @override
  String get broadcastOptionalDetails => 'Optional details';

  @override
  String get broadcastPastBroadcasts => 'Past broadcasts';

  @override
  String get broadcastAllBroadcastsByMonth => 'View all broadcasts by month';

  @override
  String get broadcastBackToLiveMove => 'Back to live move';

  @override
  String get broadcastSinceHideResults => 'Since you chose to hide the results, all the preview boards are empty to avoid spoilers.';

  @override
  String get broadcastLiveboard => 'Live board';

  @override
  String get broadcastCommunityBroadcast => 'Community broadcast';

  @override
  String broadcastCreatedAndManagedBy(String param) {
    return 'Created and managed by $param.';
  }

  @override
  String get broadcastMatchPoints => 'Match Points';

  @override
  String get broadcastGamePoints => 'Game Points';

  @override
  String get broadcastMatches => 'Matches';

  @override
  String get broadcastMatchHistory => 'Match History';

  @override
  String get broadcastTeamResults => 'Team Results';

  @override
  String broadcastTermsAutomaticallyTranslated(String param) {
    return 'The following term(s) will be automatically translated: $param.';
  }

  @override
  String broadcastRoundX(String param) {
    return 'Round $param';
  }

  @override
  String get broadcastDefaultRoundNameHelp => 'Keeping the default name will automatically translate it to all other languages.';

  @override
  String get broadcastOpenTournament => 'Open';

  @override
  String get broadcastWomenTournament => 'Women';

  @override
  String get broadcastMenTournament => 'Men';

  @override
  String get broadcastGirlsTournament => 'Girls';

  @override
  String get broadcastBoysTournament => 'Boys';

  @override
  String broadcastOpenUnderXAgeTournament(String param) {
    return 'Open U$param';
  }

  @override
  String broadcastGirlsUnderXAgeTournament(String param) {
    return 'Girls U$param';
  }

  @override
  String broadcastBoysUnderXAgeTournament(String param) {
    return 'Boys U$param';
  }

  @override
  String get broadcastQuarterfinals => 'Quarterfinals';

  @override
  String get broadcastSemifinals => 'Semifinals';

  @override
  String get broadcastFinals => 'Finals';

  @override
  String get broadcastTiebreaks => 'Tiebreaks';

  @override
  String broadcastGameX(String param) {
    return 'Game $param';
  }

  @override
  String get broadcastKnockouts => 'Knockouts';

  @override
  String get broadcastPinPlayer => 'Pin player';

  @override
  String broadcastUnderXAgeTournament(String param) {
    return 'U$param';
  }

  @override
  String broadcastUnderXEloTournament(String param) {
    return 'U$param';
  }

  @override
  String get broadcastMentionPositionInChat => 'Mention this position in chat';

  @override
  String broadcastNbBroadcasts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count broadcasts',
      one: '$count broadcast',
    );
    return '$_temp0';
  }

  @override
  String broadcastNbViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viewers',
      one: '$count viewer',
    );
    return '$_temp0';
  }

  @override
  String challengeChallengesX(String param1) {
    return 'Մարտահրավերներ: $param1';
  }

  @override
  String get challengeChallengeToPlay => 'Ուղարկել խաղի մարտահրավեր';

  @override
  String get challengeChallengeDeclined => 'Մարտահրավերը մերժված է';

  @override
  String get challengeChallengeAccepted => 'Մարտահրավերն ընդունված է';

  @override
  String get challengeChallengeCanceled => 'Մարտահրավերը կասեցված է';

  @override
  String get challengeRegisterToSendChallenges => 'Գրանցվեք՝ մրցակիցներին խաղի հրավիրելու համար։';

  @override
  String challengeYouCannotChallengeX(String param) {
    return 'Դուք չեք կարող խաղին հրավիրել $param-ին։';
  }

  @override
  String challengeXDoesNotAcceptChallenges(String param) {
    return '$param-ը չի ընդունում մարտահրավերները։';
  }

  @override
  String challengeYourXRatingIsTooFarFromY(String param1, String param2) {
    return 'Ձեր $param1 վարկանիշը շատ հեռու է $param2-ից։';
  }

  @override
  String challengeCannotChallengeDueToProvisionalXRating(String param) {
    return 'Հնարավոր չէ հրավիրել խաղի՝ $param վարկանիշի անհավաստիության պատճառով։';
  }

  @override
  String challengeXOnlyAcceptsChallengesFromFriends(String param) {
    return '$param-ն մարտահրավերներ է ընդունում միայն ընկերներից։';
  }

  @override
  String get challengeDeclineGeneric => 'Այս պահին մարտահրավերներ չեմ ընդունում։';

  @override
  String get challengeDeclineLater => 'Այս պահին մարտահրավերներ չեմ ընդունում, խնդրում եմ, հրավիրեք ինձ ավելի ուշ։';

  @override
  String get challengeDeclineTooFast => 'Այդ ժամակարգն ինձ համար շատ արագ է, խնդրում եմ, հրավիրեք ինձ ավելի երկար ժամակարգով խաղի։';

  @override
  String get challengeDeclineTooSlow => 'Այդ ժամակարգն ինձ համար շատ դանդաղ է, խնդրում եմ, հրավիրեք ինձ ավելի կարճ ժամակարգով խաղի։';

  @override
  String get challengeDeclineTimeControl => 'Այդպիսի ժամակարգով մարտահրավերներ չեմ ընդունում։';

  @override
  String get challengeDeclineRated => 'Հրավիրեք ինձ վարկանիշային խաղի, խնդրում եմ։';

  @override
  String get challengeDeclineCasual => 'Հրավիրեք ինձ ընկերական խաղի, խնդրում եմ։';

  @override
  String get challengeDeclineStandard => 'Ես չեմ ընդունում ոչ դասական շախմատի մարտահրավերներ հենց հիմա։';

  @override
  String get challengeDeclineVariant => 'Ես չեմ ցանկանում շախմատի այս տարբերակը խաղալ հիմա։';

  @override
  String get challengeDeclineNoBot => 'Ես չեմ ընդունում բոտերի մարտահրավերները։';

  @override
  String get challengeDeclineOnlyBot => 'Ես ընդունում եմ միայն բոտերի մարտահրավերները։';

  @override
  String get challengeInviteLichessUser => 'Կամ հրավիրեք Lichess-ի օգտատիրոջ.';

  @override
  String get coachLichessCoaches => 'Lichess-ի մարզիչներ';

  @override
  String get coachLocation => 'Տեղակայում';

  @override
  String get coachLanguages => 'Լեզուներ';

  @override
  String get coachRating => 'Վարկանիշ';

  @override
  String get coachHourlyRate => 'Ժամավարձը';

  @override
  String get coachAvailability => 'Հասանելիությունը';

  @override
  String get coachAccepting => 'Ընդունում եմ աշակերտների';

  @override
  String get coachNotAccepting => 'Ժամանակավորապես չեմ ընդունում աշակերտների';

  @override
  String get coachSendPM => 'Ուղարկել անձնական հաղորդագրություն';

  @override
  String get coachAboutMe => 'Իմ մասին';

  @override
  String get coachPlayingExperience => 'Խաղացողի ստաժը';

  @override
  String get coachTeachingExperience => 'Մարզչի ստաժը';

  @override
  String get coachOtherExperiences => 'Այլ նվաճումներ';

  @override
  String get coachBestSkills => 'Լավագույն ունակություններ';

  @override
  String get coachTeachingMethod => 'Դասավանդման մեթոդիկան';

  @override
  String get coachPublicStudies => 'Հանրային ստուդիաները';

  @override
  String get coachYoutubeVideos => 'Youtube տեսանյութեր';

  @override
  String get coachAllCountries => 'All countries';

  @override
  String get coachLastLogin => 'Last login';

  @override
  String get coachLichessRating => 'Lichess rating';

  @override
  String get contactContact => 'Կոնտակտներ';

  @override
  String get contactContactLichess => 'Lichess-ի կոնտակտներ';

  @override
  String get coordinatesCoordinates => 'Կոորդինատներ';

  @override
  String get coordinatesCoordinateTraining => 'Կոորդինատների մտապահում';

  @override
  String coordinatesAverageScoreAsWhiteX(String param) {
    return 'Միջին հաշիվը սպիտակներով՝ $param';
  }

  @override
  String coordinatesAverageScoreAsBlackX(String param) {
    return 'Միջին հաշիվը սևերով՝ $param';
  }

  @override
  String get coordinatesKnowingTheChessBoard => 'Շախմատի կոորդինատները իմանալը շատ կարևոր հմտություն է:';

  @override
  String get coordinatesMostChessCourses => 'Շախմատային դասընթացներում և խնդիրներում լայնորեն կիրառվում է նոտագրությունը:';

  @override
  String get coordinatesTalkToYourChessFriends => 'Հեշտանում է ընկերների հետ խոսելը, երբ երկուսն էլ հասկանում են «շախմատի լեզուն»:';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => 'Պարտիաներ վերլուծելն ավելի արդյունավետ է, եթե կոորդինատներով դաշտերը փնտելու վրա ժամանակ չի ծախսվում:';

  @override
  String get coordinatesACoordinateAppears => 'Կոորդինատները հայտնվում են տախտակին, և Ձեզ անհրաժեշտ է նշել դրանց համապատասխանող դաշտը։';

  @override
  String get coordinatesASquareIsHighlightedExplanation => 'Դաշտը լուսավորված է տախտակի վրա, և դուք պետք է մուտքագրեք դրա կոորդինատները (օրինակ ՝ \"e4\"):';

  @override
  String get coordinatesYouHaveThirtySeconds => 'Դուք ունեք 30 վայրկյան՝ հնարավորինս շատ դաշտեր ճիշտ նշելու համար:';

  @override
  String get coordinatesGoAsLongAsYouWant => 'Գնացեք այնքան հեռու, որքան կարող եք: Ժամանակը սահմանափակ չէ:';

  @override
  String get coordinatesShowCoordinates => 'Ցույց տալ կոորդինատները';

  @override
  String get coordinatesShowCoordsOnAllSquares => 'Coordinates on every square';

  @override
  String get coordinatesShowPieces => 'Ցույց տալ խաղաքարերը';

  @override
  String get coordinatesStartTraining => 'Սկսել ուսուցումը';

  @override
  String get coordinatesFindSquare => 'Գտնել դաշտը';

  @override
  String get coordinatesNameSquare => 'Անվանել դաշտը';

  @override
  String get coordinatesPracticeOnlySomeFilesAndRanks => 'Practice only some files & ranks';

  @override
  String get coordinatesEnterTheCoordinate => 'Enter the coordinate';

  @override
  String coordinatesPressEnterToStart(String param) {
    return 'Press $param to start';
  }

  @override
  String get learnLearnChess => 'Սովորեք շախմատ';

  @override
  String get learnByPlaying => 'խաղալով';

  @override
  String learnProgressX(String param) {
    return 'Հաղթահարված է` $param';
  }

  @override
  String get learnResetMyProgress => 'Զրոյացնել առաջխաղացումս';

  @override
  String get learnYouWillLoseAllYourProgress => 'Դուք կկորցնեք Ձեր բոլոր միավորները';

  @override
  String get learnPlay => 'Խաղա՛լ';

  @override
  String get learnChessPieces => 'Խաղաքարեր';

  @override
  String get learnTheRook => 'Նավակ';

  @override
  String get learnItMovesInStraightLines => 'Այն տեղաշարժվում է ուղիղ գծերով';

  @override
  String get learnRookIntro => 'Նավակը ուժեղ խաղաքար է: Պատրա՞ստ եք ղեկավարել նրան։';

  @override
  String get learnRookGoal => 'Սեղմեք նավակի վրա` աստղին հասցնելու համար։';

  @override
  String get learnGrabAllTheStars => 'Հավաքե՛ք բոլոր աստղերը։';

  @override
  String get learnTheFewerMoves => 'Ինչքան քիչ քայլ եք կատարում, այնքան շատ միավոր եք ստանում:';

  @override
  String get learnUseTwoRooks => 'Օգտագործեք երկու նավակ, որպեսզի արագացնեք ամենը';

  @override
  String get learnRookComplete => 'Շնորհավորում ենք: Դուք արդեն վարպետացել եք նավակի հարցում:';

  @override
  String get learnTheBishop => 'Փիղ';

  @override
  String get learnItMovesDiagonally => 'Տեղաշարժվում է անկյունագծերով';

  @override
  String get learnBishopIntro => 'Հաջորդը մենք կսովորենք, թե ինչպես է մանևրում փիղը';

  @override
  String get learnYouNeedBothBishops => 'Մեկ սպիտակադաշտ փիղ,\nմեկ սևադաշտ փիղ:\nՁեզ երկուսն էլ անհրաժեշտ են';

  @override
  String get learnBishopComplete => 'Շնորհավորում ենք, Դուք արդեն տիրապետում եք փղի քայլերին:';

  @override
  String get learnTheQueen => 'Թագուհի';

  @override
  String get learnQueenCombinesRookAndBishop => 'Թագուհի = նավակ + փիղ';

  @override
  String get learnQueenIntro => 'Շախմատի ամենաուժեղ խաղաքարը: Նորին Մեծություն Թագուհին։';

  @override
  String get learnQueenComplete => 'Շնորհավորում ենք: Թագուհին գաղտանզերծված է Ձեզ համար:';

  @override
  String get learnTheKing => 'Արքա';

  @override
  String get learnTheMostImportantPiece => 'Ամենակարևոր խաղաքարը';

  @override
  String get learnKingIntro => 'Դուք արքան եք: Եթե զոհվեք ճակատամարտում՝ խաղը կավարտվի։';

  @override
  String get learnTheKingIsSlow => 'Արքան դանդաղաշարժ է։';

  @override
  String get learnLastOne => 'Վերջինը';

  @override
  String get learnKingComplete => 'Հիմա կարող ես ղեկավարել հրամանատարին:';

  @override
  String get learnTheKnight => 'Ձի';

  @override
  String get learnItMovesInAnLShape => 'Այն քայլում է L տառի նման';

  @override
  String get learnKnightIntro => 'Ահա և խնդիր քեզ համար: Ձին խորամանկ խաղաքար է։';

  @override
  String get learnKnightsHaveAFancyWay => 'Ձիերը բավականին արտասովոր թռիչքներ են կատարում։';

  @override
  String get learnKnightsCanJumpOverObstacles => 'Ձիերը կարող են ցատկել արգելքների վրայով։ Ցատկե՜ք և հավաքե՜ք աստղերը։';

  @override
  String get learnKnightComplete => 'Շնորհավորո՜ւմ ենք։ Դուք յուրացրիք «ձիավարությունը»։';

  @override
  String get learnThePawn => 'Զինվոր';

  @override
  String get learnItMovesForwardOnly => 'Քայլում է միայն առաջ';

  @override
  String get learnPawnIntro => 'Զինվորները թույլ են, սակայն ունեն մեծ ներուժ։';

  @override
  String get learnPawnsMoveOneSquareOnly => 'Զինվորները քայլում են միայն մեկ վանդակ առաջ։ Բայց, հասնելով խաղատախտակի մյուս ծայրին, վերածվում են ուժեղ խաղաքարի։';

  @override
  String get learnMostOfTheTimePromotingToAQueenIsBest => 'Մեծ մասամբ զինվորը լավ է վերածել թագուհու։\nԲայց երբեմն ձիու վերածելն ավելի նպատակահարմար է լինում։';

  @override
  String get learnPawnsMoveForward => 'Զինվորները քայլում են առաջ, բայց հարվածում են անկյունագծերով։';

  @override
  String get learnCaptureThenPromote => 'Հարվածեք, այնուհետև վերածեք';

  @override
  String get learnUseAllThePawns => 'Օգտագործե՛ք բոլոր զինվորները։ Պարտադիր չէ դրանք վերածելը։';

  @override
  String get learnAPawnOnTheSecondRank => '2-րդ հորիզոնականում գտնվող զինվորը կարող է մեկ քայլով առաջ գնալ երկու վանդակ։';

  @override
  String get learnGrabAllTheStarsNoNeedToPromote => 'Հավաքե՛ք բոլոր աստղերը։ Պարտադիր չէ բոլոր զինվորները վերածելը։';

  @override
  String get learnPawnComplete => 'Շնորհավորում ենք: Զինվորները ձեզնից գաղտնիքներ չունեն։';

  @override
  String get learnPawnPromotion => 'Զինվորի վերածումը';

  @override
  String get learnYourPawnReachedTheEndOfTheBoard => 'Ձեր զինվորը հասել է խաղատախտակի եզրին։';

  @override
  String get learnItNowPromotesToAStrongerPiece => 'Այժմ այն կվերածվի ուժեղ խաղաքարի։';

  @override
  String get learnSelectThePieceYouWant => 'Ընտրե՛ք այն խաղաքարը, որը ցանկանում եք։';

  @override
  String get learnFundamentals => 'Հիմնական մակարդակ';

  @override
  String get learnCapture => 'Խաղաքարի հարվածում';

  @override
  String get learnTakeTheEnemyPieces => 'Վերցրեք մրցակցի խաղաքարերը';

  @override
  String get learnCaptureIntro => 'Գտե՛ք մրցակցի անպաշտպան խաղաքարերը և վերցրե՛ք։';

  @override
  String get learnTakeTheBlackPieces => 'Վերցրե՛ք սև խաղաքարերը։';

  @override
  String get learnTakeTheBlackPiecesAndDontLoseYours => 'Վերցրե՛ք բոլոր սև խաղաքարերը։ Եվ չկորցնեք ձերը։';

  @override
  String get learnCaptureComplete => 'Շնորհավորո՜ւմ ենք։ Այժմ դուք գիտե՜ք, ինչպես պայքարել շախմատի խաղաքարերով։';

  @override
  String get learnProtection => 'Պաշտպանություն';

  @override
  String get learnKeepYourPiecesSafe => 'Պաշտպանեք ձեր խաղաքարերը';

  @override
  String get learnProtectionIntro => 'Որոշե՛ք` ձեր որ խաղաքարերն է գրոհել մրցակիցը և պաշտպանե՛ք դրանք։';

  @override
  String get learnProtectionComplete => 'Շնորհավորո՜ւմ ենք։ Այն խաղաքարը, որը դուք տանուլ չեք տվել, շահած խաղաքար է։';

  @override
  String get learnEscape => 'Ձեզ գրոհո՜ւմ են։ Խուսափե՜ք սպառնալիքից։';

  @override
  String get learnNoEscape => 'Փախչել հնարավոր չէ, բայց կարելի՜ է պաշտպանել։';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'Թույլ մի՛ տվեք վերցնել ոչ մի անպաշտպան խաղաքար։';

  @override
  String get learnCombat => 'Պայքար';

  @override
  String get learnCaptureAndDefendPieces => 'Հարվածեք և պաշտպանեք խաղաքարերը';

  @override
  String get learnCombatIntro => 'Լավ զինվորը գիտի ինչպես հարձակվելը, այնպես էլ պաշտպանվելը։';

  @override
  String get learnCombatComplete => 'Շնորհավորո՜ւմ ենք։ Այժմ դուք գիտե՜ք, ինչպես պայքարել շախմատի խաղաքարերով։';

  @override
  String get learnCheckInOne => 'Շախ';

  @override
  String get learnAttackTheOpponentsKing => 'Գրոհեք հակառակորդի արքան';

  @override
  String get learnCheckInOneIntro => 'Շախ հայտարարելու համար հարձակվե՛ք մրցակցի արքայի վրա։ Նա ստիպված պետք է պաշտպանվի։';

  @override
  String get learnCheckInOneGoal => 'Թիրախավորե՛ք մրցակցի արքային մեկ քայլով։';

  @override
  String get learnCheckInOneComplete => 'Շնորհավորո՜ւմ ենք։ Դուք շախ հայտարարեցիք մրցակցին` ստիպելով պաշտպանել արքային։';

  @override
  String get learnOutOfCheck => 'Ազատում շախից';

  @override
  String get learnDefendYourKing => 'Պաշտպանեք ձեր արքան';

  @override
  String get learnOutOfCheckIntro => 'Ձեզ շա՛խ։ Դուք պետք է հեռանաք կամ ծածկվեք գրոհից։';

  @override
  String get learnEscapeWithTheKing => 'Արքան փախչո՜ւմ է։';

  @override
  String get learnTheKingCannotEscapeButBlock => 'Արքան չի կարող հեռանալ, բայց դուք կարող եք պաշտպանել նրան։';

  @override
  String get learnYouCanGetOutOfCheckByTaking => 'Դուք կարող եք ազատվել շախից` վերցնելով գրոհող խաղաքարը։';

  @override
  String get learnThisKnightIsCheckingThroughYourDefenses => 'Ձին շախ է տալիս արքային նրա պաշտպանության միջով։';

  @override
  String get learnEscapeOrBlock => 'Հեռացրե՛ք արքան գրոհի տակից կամ պաշտպանե՛ք նրան։';

  @override
  String get learnOutOfCheckComplete => 'Շնորհավորո՜ւմ ենք։ Ձեր արքան հնարավոր չէ վերցնել, բայց համոզվեք, որ դուք կարող եք նրան պաշտպանել շախից։';

  @override
  String get learnMateInOne => 'Մատ 1 քայլից';

  @override
  String get learnDefeatTheOpponentsKing => 'Ջախջախեք մրցակցի արքան';

  @override
  String get learnMateInOneIntro => 'Դուք կհաղթեք, եթե ձեր մրցակիցը չկարողանա պաշտպանվել շախից։';

  @override
  String get learnAttackYourOpponentsKing => 'Գրոհե՛ք մրցակցի արքային այնպես, որ նրան հնարավոր չլինի պաշտպանել։';

  @override
  String get learnMateInOneComplete => 'Շնորհավորո՛ւմ ենք։ Հենց այսպես էլ Դուք կհաղթեք պարտիաներում։';

  @override
  String get learnIntermediate => 'Միջին մակարդակ';

  @override
  String get learnBoardSetup => 'Խաղաքարերի դասավորությունը';

  @override
  String get learnHowTheGameStarts => 'Շախմատային պարտիայի սկիզբը';

  @override
  String get learnBoardSetupIntro => 'Մարտի պատրաստ երկու բանակները հանդիպել են դեմ առ դեմ։';

  @override
  String get learnThisIsTheInitialPosition => 'Սա շախմատի սկզբնական դիրքն է։ Շարունակելու համար կատարեք որևէ քայլ։';

  @override
  String get learnFirstPlaceTheRooks => 'Սկզբում տեղադրեք նավակները։ Նրանք գտնվում են անկյուններում։';

  @override
  String get learnThenPlaceTheKnights => 'Այնուհետև տեղադրեք ձիերը։ Նրանք գտնվում են նավակների կողքին։';

  @override
  String get learnPlaceTheBishops => 'Տեղադրեք փղերը։ Նրանց տեղը ձիերի կողքին է։';

  @override
  String get learnPlaceTheQueen => 'Տեղադրեք թագուհին։ Նա սիրում է իր գույնը։';

  @override
  String get learnPlaceTheKing => 'Տեղադրեք արքան։ Նա կանգնում է թագուհու կողքին։';

  @override
  String get learnPawnsFormTheFrontLine => 'Զինվորները խաղաքարերի առաջ շարվել են մեկ գծով։\nՇարունակելու համար կատարեք որևէ քայլ։';

  @override
  String get learnBoardSetupComplete => 'Շնորհավորո՜ւմ ենք։ Այժմ դուք գիտե՜ք, թե ինչպես պետք է շարեք խաղաքարերը շախմատի տախտակին։';

  @override
  String get learnCastling => 'Փոխատեղում';

  @override
  String get learnEnPassant => 'Կողանցիկ հարված';

  @override
  String get learnTheSpecialKingMove => 'Արքայի յուրահատուկ քայլ';

  @override
  String get learnCastlingIntro => 'Արքան տեղափոխեք ապահով տեղ, և նավակը դուրս բերեք մարտի։';

  @override
  String get learnCastleKingSide => 'Տեղաշարժեք ձեր արքան երկու վանդակ դեպի արքայական թևի նավակը՝ կարճ փոխատեղում կատարելու համար։';

  @override
  String get learnCastleQueenSide => 'Տեղաշարժեք ձեր արքան երկու վանդակ դեպի թագուհու թևի նավակը՝ երկար փոխատեղում կատարելու համար։';

  @override
  String get learnTheKnightIsInTheWay => 'Ձին արդեն ճանապարհ է ընկել։ Արեք ձիով քայլ, այնուհետև կատարեք կարճ փոխատեղում։';

  @override
  String get learnCastleKingSideMovePiecesFirst => 'Կարճ փոխատեղո՜ւմ։ Սկզբում պետք է դուրս բերեք խաղաքարերը։';

  @override
  String get learnCastleQueenSideMovePiecesFirst => 'Երկար փոխատեղո՜ւմ։ Սկզբում պետք է դուրս բերեք խաղաքարերը։';

  @override
  String get learnYouCannotCastleIfMoved => 'Դուք չեք կարող կատարել փոխատեղում, եթե դրան մասնակցող արքան կամ նավակը արդեն քայլել են։';

  @override
  String get learnYouCannotCastleIfAttacked => 'Դուք չեք կարող կատարել փոխատեղում, եթե փոխատեղման ճանապարհին արքան հայտնվում է շախի տակ։ Նախ պաշտպանեք ճանապարհը, ապա փոխատեղեք։';

  @override
  String get learnFindAWayToCastleKingSide => 'Գտե՛ք կարճ փոխատեղում կատարելու եղանակը։';

  @override
  String get learnFindAWayToCastleQueenSide => 'Գտե՛ք երկար փոխատեղում կատարելու եղանակը։';

  @override
  String get learnCastlingComplete => 'Շնորհավորո՜ւմ ենք։ Գրեթե բոլոր պարտիաներում պետք է կատարել փոխատեղում։';

  @override
  String get learnTheSpecialPawnMove => 'Զինվորի յուրահատուկ քայլ';

  @override
  String get learnEnPassantIntro => 'Երբ մրցակցի զինվորը շարժվում է երկու վանդակ առաջ, Դուք կարող եք այն վերցնել, ասես այն առաջ է եկել մեկ վանդակ։';

  @override
  String get learnBlackJustMovedThePawnByTwoSquares => 'Սևերի զինվորը հենց նոր երկու դաշտ առաջ եկավ։ Վերցրե՛ք այն կողանցիկ հարվածով։';

  @override
  String get learnEnPassantOnlyWorksImmediately => 'Զինվորը հնարավոր է վերցնել կողանցիկ հարվածով անմիջապես այդ զինվորով քայլ կատարելուց հետո։';

  @override
  String get learnEnPassantOnlyWorksOnFifthRank => 'Կողանցիկ հարվածը հնարավոր է, եթե Ձեր զինվորը 5-րդ հորիզոնականում է։';

  @override
  String get learnTakeAllThePawnsEnPassant => 'Վերցրե՛ք բոլոր զինվորները կողանցիկ հարվածով։';

  @override
  String get learnEnPassantComplete => 'Շնորհավորո՜ւմ ենք։ Դուք արդեն կարող եք կատարել կողանցիկ հարված։';

  @override
  String get learnStalemate => 'Պատ';

  @override
  String get learnTheGameIsADraw => 'Խաղն ավարտվում է ոչ-ոքի։';

  @override
  String get learnStalemateIntro => 'Եթե այն խաղացողը, որի քայլի հերթն է, անելու քայլ չունի, և նրա արքան շախի տակ չէ, այդ իրավիճակը կոչվում է  «պատ»։ Խաղն ավարտվում է ոչ-ոքի․ ոչ ոք չի հաղթել, ոչ ոք չի պարտվել։';

  @override
  String get learnStalemateGoal => 'Պատ սևերին․\n- Սևերը քայլ անել չեն կարող։\n- Սևերի արքան շախի տակ չէ։';

  @override
  String get learnStalemateComplete => 'Շնորհավորո՜ւմ ենք։ Ավելի լավ է ստանալ պատ, քան մատ։';

  @override
  String get learnAdvanced => 'Առաջադեմ մակարդակ';

  @override
  String get learnPieceValue => 'Խաղաքարերի արժեքը';

  @override
  String get learnEvaluatePieceStrength => 'Գնահատեք խաղաքարի ուժը';

  @override
  String get learnPieceValueIntro => 'Բարձր շարժունակությամբ խաղաքարերն ունեն ավելի բարձր արժեք։\nԹագուհի = 9\nՆավակ = 5\nՓիղ = 3\nՁի = 3\nԶինվոր = 1\nԱրքան անգի՜ն է։ Նրա կորուստը նշանակում է պարտություն։';

  @override
  String get learnQueenOverBishop => 'Գրոհե՛ք ավելի բարձր արժեքով խաղաքարերը։\nԹագուհի > Փիղ';

  @override
  String get learnPieceValueExchange => 'Վերցրե՛ք ամենաարժեքավոր խաղաքարը։\nՄի՛ փոխանակեք արժեքավոր խաղաքարը պակաս արժեքավորի հետ։';

  @override
  String get learnPieceValueLegal => 'Վերցրե՛ք \nամենաարժեքավոր խաղաքարը։\nՀամոզվե՛ք, որ քայլը հնարավոր է։';

  @override
  String get learnTakeThePieceWithTheHighestValue => 'Գրոհե՛ք ավելի բարձր արժեքով խաղաքարերը։';

  @override
  String get learnPieceValueComplete => 'Շնորհավորո՜ւմ ենք։ Դուք գիտեք խաղաքարերի արժեքները։\nԹագուհի = 9\nՆավակ = 5\nՓիղ = 3\nՁի = 3\nԶինվոր = 1';

  @override
  String get learnCheckInTwo => 'Շախ երկու քայլից';

  @override
  String get learnTwoMovesToGiveCheck => 'Շախ հայտարարելու համար տրվում է երկու քայլ';

  @override
  String get learnCheckInTwoIntro => 'Գտե՛ք երկքայլանի կոմբինացիա, որպեսզի մրցակցի արքային շախ հայտարարեք։';

  @override
  String get learnCheckInTwoGoal => 'Երկու քայլում ստեղծե՛ք սպառնալիք մրցակցի արքային։';

  @override
  String get learnCheckInTwoComplete => 'Շնորհավորո՜ւմ ենք։ Դուք շախ հայտարարեցիք մրցակցին` ստիպելով պաշտպանել արքային։';

  @override
  String get learnWhatNext => 'Հետո՞';

  @override
  String get learnYouKnowHowToPlayChess => 'Դուք սովորեցիք շախմատ խաղալ, շնորհավորում ենք: Ցանկանո՞ւմ եք դառնալ ավելի ուժեղ խաղացող։';

  @override
  String get learnRegister => 'Գրանցում';

  @override
  String get learnGetAFreeLichessAccount => 'Գրանցվե՛ք Lichess-ում անվճար';

  @override
  String get learnPractice => 'Զբաղվել, Պարապել';

  @override
  String get learnLearnCommonChessPositions => 'Ուսումնասիրեք  շախմատային ընդհանուր շախմատային դիրքերը';

  @override
  String get learnPuzzles => 'Խնդիրներ';

  @override
  String get learnExerciseYourTacticalSkills => 'Մարզեք Ձեր մարտավարական ունակությունները';

  @override
  String get learnVideos => 'Տեսանյութեր';

  @override
  String get learnWatchInstructiveChessVideos => 'Դիտեք ուսուցանող տեսանյութերը';

  @override
  String get learnPlayPeople => 'Խաղացողներ';

  @override
  String get learnOpponentsFromAroundTheWorld => 'Խաղացեք ամբողջ աշխարհի շախմատիստների հետ';

  @override
  String get learnPlayMachine => 'Համակարգիչ';

  @override
  String get learnTestYourSkillsWithTheComputer => 'Ստուգեք Ձեր հմտությունները համակարգչով';

  @override
  String get learnLetsGo => 'Գնացի՜նք։';

  @override
  String learnStageX(String param) {
    return 'Դաս $param';
  }

  @override
  String get learnAwesome => 'Անհավանակա՜ն է։';

  @override
  String get learnExcellent => 'Գերազա՜նց է։';

  @override
  String get learnGreatJob => 'Հիանալի՜ աշխատանք։';

  @override
  String get learnPerfect => 'Հրաշալի՜ է։';

  @override
  String get learnOutstanding => 'Հիասքա՜նչ է։';

  @override
  String get learnWayToGo => 'Առա՛ջ։';

  @override
  String get learnYesYesYes => 'Այո՛, այո՛, այո՛։';

  @override
  String get learnYoureGoodAtThis => 'Կեցցե՛ք։';

  @override
  String get learnNailedIt => 'Հաջողվե՜ց։';

  @override
  String get learnRightOn => 'Հենց այդպե՛ս։';

  @override
  String learnStageXComplete(String param) {
    return '$param դասը յուրացված է';
  }

  @override
  String get learnNext => 'Հաջորդը';

  @override
  String learnNextX(String param) {
    return 'Հաջորդ: $param';
  }

  @override
  String get learnBackToMenu => 'Վերադառնալ ցանկ';

  @override
  String get learnPuzzleFailed => 'Առաջադրանքը ձախողվե՛ց';

  @override
  String get learnRetry => 'Կրկնել';

  @override
  String get patronDonate => 'Նվիրաբերել';

  @override
  String get patronLichessPatron => 'Lichess-ի հովանավոր';

  @override
  String get patronBecomePatron => 'Դառնալ Lichess-ի հովանավոր';

  @override
  String perfStatPerfStats(String param) {
    return '$param վիճակագրություն';
  }

  @override
  String get perfStatViewTheGames => 'Դիտել պարտիաները';

  @override
  String get perfStatProvisional => 'նախնական';

  @override
  String get perfStatNotEnoughRatedGames => 'Ճշգրիտ վարկանիշն իմանալու համար վարկանիշային պարտիաների քանակը բավարար չէ։';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'Աճը վերջին $param խաղերի ընթացքում.';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'Վարկանիշի շեղումը` $param։';
  }

  @override
  String perfStatRatingDeviationTooltip(String param1, String param2, String param3) {
    return 'Ցածրագույն արժեքը նշանակում է, որ վարկանիշն ավելի կայուն է։ Եթե այդ ցուցանիշը գերազանցում է $param1-ը, ապա վարկանիշը համարվում է մոտավոր։ Վարկանիշի ցանկերում ընդգրկվելու համար այդ ցուցանիշը պետք է փոքր լինի $param2-ից (դասական շախմատ) կամ $param3-ից (տարբերակներ)։';
  }

  @override
  String get perfStatTotalGames => 'Ընդամենը պարտիաներ';

  @override
  String get perfStatRatedGames => 'Վարկանիշային պարտիաներ';

  @override
  String get perfStatTournamentGames => 'Մրցաշարային պարտիաներ';

  @override
  String get perfStatBerserkedGames => 'Բերսերկով պարտիաներ';

  @override
  String get perfStatTimeSpentPlaying => 'Ընդհանուր խաղաժամանակ';

  @override
  String get perfStatAverageOpponent => 'Մրցակիցների միջին վարկանիշը';

  @override
  String get perfStatVictories => 'Հաղթանակներ';

  @override
  String get perfStatDefeats => 'Պարտություններ';

  @override
  String get perfStatDisconnections => 'Անջատումներ';

  @override
  String get perfStatNotEnoughGames => 'Խաղացված պարտիաների քանակն անբավարար է';

  @override
  String perfStatHighestRating(String param) {
    return 'Բարձրագույն վարկանիշ` $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'Ցածրագույն վարկանիշ` $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '$param1-ից $param2';
  }

  @override
  String get perfStatWinningStreak => 'Անընդմեջ հաղթանակներ';

  @override
  String get perfStatLosingStreak => 'Անընդմեջ պարտություններ';

  @override
  String perfStatLongestStreak(String param) {
    return 'Ամենաերկար շարքը` $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'Ընթացիկ շարքը` $param';
  }

  @override
  String get perfStatBestRated => 'Հաղթանակներ ամենաբարձր վարկանիշ ունեցողների նկատմամբ';

  @override
  String get perfStatGamesInARow => 'Անընդմեջ խաղացված պարտիաներ';

  @override
  String get perfStatLessThanOneHour => 'Պարտիաների միջև դադարը` մեկ ժամից պակաս';

  @override
  String get perfStatMaxTimePlaying => 'Առավելագույն խաղաժամանակ';

  @override
  String get perfStatNow => 'հիմա';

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
  String get preferencesPreferences => 'Կարգավորումներ';

  @override
  String get preferencesDisplay => 'Ցուցադրել';

  @override
  String get preferencesPrivacy => 'Գաղտնիություն';

  @override
  String get preferencesNotifications => 'Ծանուցումներ';

  @override
  String get preferencesPieceAnimation => 'Խաղաքարերի ձևավորում';

  @override
  String get preferencesMaterialDifference => 'Ցուցադրել նյութական տարբերությունը';

  @override
  String get preferencesBoardHighlights => 'Խաղատախտակի բնութագիր (վերջին քայլը և շախը)';

  @override
  String get preferencesPieceDestinations => 'Ցույց տալ թույլատրելի քայլերը';

  @override
  String get preferencesBoardCoordinates => 'Խաղատախտակի համակարգում (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => 'քայլերի ցուցակը խաղի ժամանակ';

  @override
  String get preferencesPgnPieceNotation => 'Շախմատային նոտագրություն';

  @override
  String get preferencesChessPieceSymbol => 'Շախմատային խաղաքարի պատկերանշան';

  @override
  String get preferencesPgnLetter => 'Խաղաքարի տառը (K, Q, R, B, N)';

  @override
  String get preferencesZenMode => 'Ձեն ռեժիմ';

  @override
  String get preferencesShowPlayerRatings => 'Ցուցադրել խաղացողի վարկանիշը';

  @override
  String get preferencesShowFlairs => 'Show player flairs';

  @override
  String get preferencesExplainShowPlayerRatings => 'Հնարավորություն է տալիս թաքցնելու կայքի բոլոր վարկանիշները՝ խաղի վրա կենտրոնանալու համար։ Պարտիաները մնում են վարկանիշային, պարզապես Դուք դա չեք տեսնի։';

  @override
  String get preferencesDisplayBoardResizeHandle => 'Ցույց տալ խաղատախտակի չափսի փոփոխության պատկերագիրը';

  @override
  String get preferencesOnlyOnInitialPosition => 'Միայն սկզբնական դիրքում';

  @override
  String get preferencesInGameOnly => 'Միայն խաղի մեջ';

  @override
  String get preferencesExceptInGame => 'Except in-game';

  @override
  String get preferencesChessClock => 'շախմատի ժամացույց';

  @override
  String get preferencesTenthsOfSeconds => 'ցուցադրել վայրկյանները';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => 'Երբ ժամանակը մնացել է <10 վայրկյան';

  @override
  String get preferencesHorizontalGreenProgressBars => 'Հորիզոնական կանաչ գծով';

  @override
  String get preferencesSoundWhenTimeGetsCritical => 'ձայնով, երբ ժամանակը վերջանում է';

  @override
  String get preferencesGiveMoreTime => 'Ավելացնել ժամանակ';

  @override
  String get preferencesGameBehavior => 'Խաղի կարգավորումներ';

  @override
  String get preferencesHowDoYouMovePieces => 'Ինչպե՞ս տեղաշարժել խաղաքարերը։';

  @override
  String get preferencesClickTwoSquares => 'Երկու վանդակները սեղմելով';

  @override
  String get preferencesDragPiece => 'Խաղաքարը տեղափոխելով';

  @override
  String get preferencesBothClicksAndDrag => 'Երկուսն էլ';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'Նախնական քայլ (քանի դեռ մրցակիցը մտածում է)';

  @override
  String get preferencesTakebacksWithOpponentApproval => 'քայլը հետ վերցնելու առաջարկ (հակառակորդի թույլտվությամբ)';

  @override
  String get preferencesInCasualGamesOnly => 'Միայն ընկերական խաղերում';

  @override
  String get preferencesPromoteToQueenAutomatically => 'Ավտոմատ փոխակերպվել թագուհու';

  @override
  String get preferencesExplainPromoteToQueenAutomatically => 'Hold the ctrl key while promoting to temporarily disable auto-promotion';

  @override
  String get preferencesWhenPremoving => 'Նախաքայլ անելիս';

  @override
  String get preferencesClaimDrawOnThreefoldRepetitionAutomatically => 'Քայլերի եռակի կրկնության դեպքում ինքնաբերաբար պահանջել ոչ-ոքի';

  @override
  String get preferencesWhenTimeRemainingLessThanThirtySeconds => 'Երբ մնում է < 30 վայրկյանից քիչ';

  @override
  String get preferencesMoveConfirmation => 'Քայլի հաստատում';

  @override
  String get preferencesExplainCanThenBeTemporarilyDisabled => 'Can be disabled during a game with the board menu';

  @override
  String get preferencesInCorrespondenceGames => 'Նամակագրական խաղեր';

  @override
  String get preferencesCorrespondenceAndUnlimited => 'Նամակագրական և առանց ժամանակի սահմանափակման';

  @override
  String get preferencesConfirmResignationAndDrawOffers => 'Հաստատել պարտությունը և ոչ-ոքիի առաջարկը';

  @override
  String get preferencesCastleByMovingTheKingTwoSquaresOrOntoTheRook => 'Փոխատեղման եղանակը';

  @override
  String get preferencesCastleByMovingTwoSquares => 'Արքան տեղափոխել երկու վանդակ';

  @override
  String get preferencesCastleByMovingOntoTheRook => 'Արքան տեղափոխել նավակի վրա';

  @override
  String get preferencesInputMovesWithTheKeyboard => 'Քայլերը մուտքագրել ստեղնաշարով';

  @override
  String get preferencesInputMovesWithVoice => 'Քայլերի ներմուծումը ձայնի միջոցով';

  @override
  String get preferencesSnapArrowsToValidMoves => 'Սլաքներով ցույց տալ միայն թույլատրելի քայլերը';

  @override
  String get preferencesSayGgWpAfterLosingOrDrawing => 'Պարտությունից կամ ոչ-ոքիից հետո զրուցարանում գրել. «Good game, well played»';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => 'Ձեր նախընտրությունները պահպանված են';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => 'Քայլերը դիտելու համար մկնիկի անիվը պտտեք խաղատախտակի վրա';

  @override
  String get preferencesCorrespondenceEmailNotification => 'Daily email listing your correspondence games';

  @override
  String get preferencesNotifyStreamStart => 'Streamer goes live';

  @override
  String get preferencesNotifyDirectMessage => 'New direct message';

  @override
  String get preferencesNotifyForumMentions => 'Forum mentions';

  @override
  String get preferencesNotifyStudyInvites => 'Study invites';

  @override
  String get preferencesNotifyGameEvent => 'Նամակագրական խաղին առնչվող թարմացումներ';

  @override
  String get preferencesNotifyChallenge => 'Challenges';

  @override
  String get preferencesNotifyTournamentStartReminders => 'Tournaments start reminders';

  @override
  String get preferencesNotifyBroadcasts => 'Broadcasts';

  @override
  String get preferencesNotifyTimeAlarm => 'Նամակագրական խաղում ժամանակը շուտով կսպառվի';

  @override
  String get preferencesNotifyBell => 'Lichess-ի ձայնային տեղեկացում';

  @override
  String get preferencesNotifyPush => 'Device notification when you\'re not on Lichess';

  @override
  String get preferencesNotifyWeb => 'Դիտարկիչ';

  @override
  String get preferencesNotifyDevice => 'Սարք';

  @override
  String get preferencesBellNotificationSound => 'Ծանուցումների զանգակի ձայնը';

  @override
  String get preferencesBlindfold => 'Blindfold';

  @override
  String get preferencesShowClockOnTheLeft => 'Show on the left on mobile devices';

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
  String get puzzlePuzzles => 'Խնդիրներ';

  @override
  String get puzzlePuzzleThemes => 'Խնդիրների թեմաներ';

  @override
  String get puzzleRecommended => 'Խորհուրդ է տրվում';

  @override
  String get puzzlePhases => 'Խաղի փուլեր';

  @override
  String get puzzleMotifs => 'Մոտիվներ';

  @override
  String get puzzleAdvanced => 'Առաջադեմ';

  @override
  String get puzzleLengths => 'Քայլերի քանակը';

  @override
  String get puzzleMates => 'Մատեր';

  @override
  String get puzzleMateThemes => 'Mate themes';

  @override
  String get puzzleGoals => 'Նպատակներ';

  @override
  String get puzzleOrigin => 'Պարտիաներից';

  @override
  String get puzzleSpecialMoves => 'Հատուկ քայլեր';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'Հավանեցի՞ք խնդիրը։';

  @override
  String get puzzleUpVote => 'Խնդիրը հավանեցի';

  @override
  String get puzzleDownVote => 'Խնդիրը չհավանեցի';

  @override
  String get puzzleYourPuzzleRatingWillNotChange => 'Խնդիրներ լուծելու Ձեր վարկանիշը չի փոփոխվի։ Խնդիրների լուծումը մրցություն չէ։ Վարկանիշը հնարավորություն է տալիս ավելի լավ ընտրել խնդիրները ըստ Ձեր մակարդակի։';

  @override
  String get puzzleFindTheBestMoveForWhite => 'Գտե՛ք սպիտակների լավագույն քայլը։';

  @override
  String get puzzleFindTheBestMoveForBlack => 'Գտե՛ք սևերի լավագույն քայլը։';

  @override
  String get puzzleToGetPersonalizedPuzzles => 'Անհատական խնդիրներ ստանալու համար.';

  @override
  String puzzlePuzzleId(String param) {
    return 'Խնդիր № $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => 'Օրվա խնդիրը';

  @override
  String get puzzleDailyPuzzle => 'Ամենօրյա Խնդիր';

  @override
  String get puzzleClickToSolve => 'Սեղմեք լուծելու համար';

  @override
  String get puzzleGoodMove => 'Լավ քայլ է';

  @override
  String get puzzleBestMove => 'Լավագո՛ւյն քայլը';

  @override
  String get puzzleKeepGoing => 'Շարունակեք…';

  @override
  String get puzzlePuzzleSuccess => 'Խնդիրը լուծված է';

  @override
  String get puzzlePuzzleComplete => 'Խնդիրը լուծված է';

  @override
  String get puzzleByOpenings => 'Ըստ դեբյուտների';

  @override
  String get puzzlePuzzlesByOpenings => 'Դեբյուտային խնդիրներ';

  @override
  String get puzzleOpeningsYouPlayedTheMost => 'Դեբյուտներ, որոնք դուք խաղացել եք վարկանիշային կուսակցությունների մեծ մասում';

  @override
  String get puzzleUseFindInPage => 'Օգտագործեք \"Գտել էջում \" զննարկչի ընտրացանկում՝ ձեր նախընտրած դեբյուտը գտնելու՛ համար:';

  @override
  String get puzzleUseCtrlF => 'Օգտագործեք Ctrl + f ՝ Ձեր նախընտրած դեբյուտը գտնելու՛ համար։';

  @override
  String get puzzleNotTheMove => 'Վատ քայլ է';

  @override
  String get puzzleTrySomethingElse => 'Փորձեք այլ կերպ։';

  @override
  String puzzleRatingX(String param) {
    return 'Վարկանիշ՝ $param';
  }

  @override
  String get puzzleHidden => 'թաքցրած է';

  @override
  String puzzleFromGameLink(String param) {
    return '$param պարտիայից';
  }

  @override
  String get puzzleContinueTraining => 'Շարունակել մարզումը';

  @override
  String get puzzleDifficultyLevel => 'Բարդության մակարդակը';

  @override
  String get puzzleNormal => 'Միջին';

  @override
  String get puzzleEasier => 'Հեշտ';

  @override
  String get puzzleEasiest => 'Շատ հեշտ';

  @override
  String get puzzleHarder => 'Բարդ';

  @override
  String get puzzleHardest => 'Շատ բարդ';

  @override
  String get puzzleExample => 'Օրինակ';

  @override
  String get puzzleAddAnotherTheme => 'Ավելացնել այլ մոտիվ';

  @override
  String get puzzleNextPuzzle => 'Հաջորդ խնդիրը';

  @override
  String get puzzleJumpToNextPuzzleImmediately => 'Անմիջապես անցնել հաջորդ խնդրին';

  @override
  String get puzzlePuzzleDashboard => 'Խնդիրների վահանակ';

  @override
  String get puzzleImprovementAreas => 'Թույլ կողմեր';

  @override
  String get puzzleStrengths => 'Ուժեղ կողմեր';

  @override
  String get puzzleHistory => 'Խնդիրների պատմություն';

  @override
  String get puzzleSolved => 'լուծված';

  @override
  String get puzzleFailed => 'անհաջող';

  @override
  String get puzzleStreakDescription => 'Լուծե՛ք աստիճանաբար բարդացող խնդիրները և ստեղծե՛ք հաղթական շարք։ Այստեղ չկա ժամացույց, այնպես որ՝ մի՛ շտապեք։ Մեկ անհաջող քայլ, և խաղն ավարտված է։ Բայց մեկ խաղաշարի ընթացքում կարելի է բաց թողնել մեկ քայլ։';

  @override
  String puzzleYourStreakX(String param) {
    return 'Ձեր շարքը՝ $param';
  }

  @override
  String get puzzleStreakSkipExplanation => 'Բաց թողնել այս քայլը՝ շարքը պահպանելու համար։ Կարելի է օգտագործել միայն մեկ անգամ։';

  @override
  String get puzzleContinueTheStreak => 'Շարունակել շարքը';

  @override
  String get puzzleNewStreak => 'Նոր շարք';

  @override
  String get puzzleFromMyGames => 'Իմ պարտիաներից';

  @override
  String get puzzleLookupOfPlayer => 'Փնտրել խնդիրներ խաղացողի պարտիաներից';

  @override
  String get puzzleSearchPuzzles => 'Փնտրել խնդիրներ';

  @override
  String get puzzleFromMyGamesNone => 'Տվյալների բազայում Ձեր պարտիաներից խնդիրներ չկան, բայց Lichess-ը Ձեզ հետ հույսեր է կապում։ Խաղացե՛ք ավելի շատ արագ կամ դասական ժամակարգով պարտիաներ, և խնդիրներ ունեցող խաղացողների ցանկում հայտնվելու Ձեր հնարավորությունները կմեծանան։';

  @override
  String get puzzlePuzzleDashboardDescription => 'Մարզվե՛ք, վերլուծե՛ք, բարելավե՛ք';

  @override
  String puzzlePercentSolved(String param) {
    return '$param ճիշտ է';
  }

  @override
  String get puzzleNoPuzzlesToShow => 'Ոչինչ չկա, սկսելու համար լուծե՛ք մի քանի խնդիր։';

  @override
  String get puzzleImprovementAreasDescription => 'Մարզե՛ք այս թեմաները՝ Ձեր առաջընթացը բարելավելու համար։';

  @override
  String get puzzleStrengthDescription => 'Դուք ցուցադրում եք լավագույն արդյունքները այս թեմաներում';

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Փորձել են լուծել $count անգամ',
      one: 'Փորձել են լուծել $count անգամ',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsBelowYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count միավոր ցածր՝ խնդիրների լուծման Ձեր վարկանիշից',
      one: 'Մեկ միավոր ցածր՝ խնդիրների լուծման Ձեր վարկանիշից',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsAboveYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count միավոր բարձր խնդիրների լուծման Ձեր վարկանիշից',
      one: 'Մեկ միավոր բարձր խնդիրների լուծման Ձեր վարկանիշից',
    );
    return '$_temp0';
  }

  @override
  String puzzlePuzzlesFoundInUserGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puzzles found in games by $param2',
      one: 'One puzzle found in games by $param2',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count լուծված է',
      one: '$count լուծված Է',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count կրկնել',
      one: '$count կրկնել',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvancedPawn => 'Առաջ գնացած զինվոր';

  @override
  String get puzzleThemeAdvancedPawnDescription => 'Զինվորը վերածվելու կամ զինվորը վերածվելու սպառնալիքի հետ կապված մարտավարություն։';

  @override
  String get puzzleThemeAdvantage => 'Առավելություն';

  @override
  String get puzzleThemeAdvantageDescription => 'Օգտագործեք որոշիչ առավելություն ստանալու Ձեր հնարավորությունը (200-ից 600 սանտիզինվոր)';

  @override
  String get puzzleThemeAnastasiaMate => 'Անաստասիայի մատ';

  @override
  String get puzzleThemeAnastasiaMateDescription => 'Ձին և նավակը (կամ թագուհին) մրցակցի արքային մատ են անում խաղատախտակի եզրի և մրցակցի այլ խաղաքարի միջև։';

  @override
  String get puzzleThemeArabianMate => 'Արաբական մատ';

  @override
  String get puzzleThemeArabianMateDescription => 'Ձին և նավակը մրցակցի արքային մատ են անում խաղատախտակի անկյունում։';

  @override
  String get puzzleThemeAttackingF2F7 => 'Գրոհ f2-ի կամ f7-ի վրա';

  @override
  String get puzzleThemeAttackingF2F7Description => 'f2 կամ f7 զինվորների վրա ուղղված գրոհ, օրինակ, Ֆեգատելլոյի գրոհում (տապակած լյարդի սկզբնախաղում)։';

  @override
  String get puzzleThemeAttraction => 'Հրապուրում';

  @override
  String get puzzleThemeAttractionDescription => 'Փոխանակում կամ զոհաբերություն, որը ստիպում կամ մղում է մրցակցի խաղաքարին զբաղեցնել դաշտը, որից հետո հնարավոր է դառնում հետագա մարտավարական հնարքը։';

  @override
  String get puzzleThemeBackRankMate => 'Մատ վերջին հորիզոնականում';

  @override
  String get puzzleThemeBackRankMateDescription => 'Մատ արքային նրա իսկ հորիզոնականում, երբ նա շրջափակված է իր իսկ խաղաքարերով։';

  @override
  String get puzzleThemeBalestraMate => 'Balestra mate';

  @override
  String get puzzleThemeBalestraMateDescription => 'A bishop delivers the checkmate, while a queen blocks the remaining escape squares';

  @override
  String get puzzleThemeBlindSwineMate => 'Blind Swine mate';

  @override
  String get puzzleThemeBlindSwineMateDescription => 'Two rooks team up to mate the king in an area of 2 by 2 squares.';

  @override
  String get puzzleThemeBishopEndgame => 'Փղային վերջնախաղ';

  @override
  String get puzzleThemeBishopEndgameDescription => 'Միայն փղերով և զինվորներով վերջնախաղ։';

  @override
  String get puzzleThemeBodenMate => 'Բոդենի մատ';

  @override
  String get puzzleThemeBodenMateDescription => 'Խաչվող անկյունագծերում գտնվող երկու փղերը մատ են հայտարարում մրցակցի արքային, որը շրջափակված է սեփական խաղաքարերով։';

  @override
  String get puzzleThemeCastling => 'Փոխատեղում';

  @override
  String get puzzleThemeCastlingDescription => 'Արքայի տեղափոխումն ապահով տեղ և նավակի դուրսբերումը մարտի։';

  @override
  String get puzzleThemeCapturingDefender => 'Պաշտպանի վերացում';

  @override
  String get puzzleThemeCapturingDefenderDescription => 'Այլ խաղաքարը պաշտպանող խաղաքարի շահում կամ փոխանակում՝ հետագայում անպաշտպան մնացած խաղաքարի շահումով։';

  @override
  String get puzzleThemeCollinearMove => 'Collinear move';

  @override
  String get puzzleThemeCollinearMoveDescription => 'Two opposing pieces face each other, and one slides along the line of attack without capturing the enemy piece.';

  @override
  String get puzzleThemeCornerMate => 'Corner mate';

  @override
  String get puzzleThemeCornerMateKnightDeliversDescription => 'Confine the king to the corner using a rook or queen, and use a knight to deliver the checkmate.';

  @override
  String get puzzleThemeCrushing => 'Ջախջախում';

  @override
  String get puzzleThemeCrushingDescription => 'Օգտագործեք մրցակցի վրիպումը՝ ջախջախիչ առավելություն (600 և ավելի սանտիզինվոր) ստանալու համար';

  @override
  String get puzzleThemeDiscoveredCheck => 'Discovered check';

  @override
  String get puzzleThemeDiscoveredCheckDescription => 'Move a piece to reveal a check from a hidden attacking piece, which often leads to a decisive advantage.';

  @override
  String get puzzleThemeDoubleBishopMate => 'Մատ երկու փղով';

  @override
  String get puzzleThemeDoubleBishopMateDescription => 'Հարակից անկյունագծերում գտնվող երկու փղերը մատ են հայտարարում մրցակցի արքային, որը շրջափակված է սեփական խաղաքարերով։';

  @override
  String get puzzleThemeDovetailMate => '«Ծիծեռնակի պոչ» մատ';

  @override
  String get puzzleThemeDovetailMateDescription => 'Մատ թագուհով կողքին կանգնած արքային, որի նահանջի միակ երկու դաշտերը զբաղեցնում են սեփական խաղաքարերը։';

  @override
  String get puzzleThemeEquality => 'Հավասարեցում';

  @override
  String get puzzleThemeEqualityDescription => 'Պարտված դիրքից հավասարեցրեք խաղը. պարտիան ավարտեք ոչ-ոքի կամ ստացեք նյութական հավասարություն (200 սանտիզինվորից պակաս)';

  @override
  String get puzzleThemeKingsideAttack => 'Գրոհ արքայական թևում';

  @override
  String get puzzleThemeKingsideAttackDescription => 'Գրոհ մրցակցի՝ կարճ կողմում փոխատեղում կատարած արքայի վրա։';

  @override
  String get puzzleThemeClearance => 'Գծի կամ դաշտի ազատում';

  @override
  String get puzzleThemeClearanceDescription => 'Որպես կանոն, տեմպով կատարվող քայլ, որն ազատում է դաշտը, գիծը կամ անկյունագիծը՝ մարտավարական մտահղացումն իրագործելու նպատակով։';

  @override
  String get puzzleThemeDefensiveMove => 'Պաշտպանական քայլ';

  @override
  String get puzzleThemeDefensiveMoveDescription => 'Ճշգրիտ քայլ կամ քայլերի հաջորդականություն, որոնք անհրաժեշտ են նյութական կամ առավելության կորստից խուսափելու համար։';

  @override
  String get puzzleThemeDeflection => 'Շեղում';

  @override
  String get puzzleThemeDeflectionDescription => 'Քայլ, որը մրցակցի խաղաքարը շեղում է կարևոր խնդրից, օրինակ, հանգուցային դաշտի պաշտպանությունից։';

  @override
  String get puzzleThemeDiscoveredAttack => 'Բացված հարձակում';

  @override
  String get puzzleThemeDiscoveredAttackDescription => 'Քայլ խաղաքարով, որ ծածկում է հեռահար խաղաքարի գրոհի գիծը։ Օրինակ, քայլ ձիով, որով բացվում է գիծը նրա հետևում կանգնած նավակի համար։';

  @override
  String get puzzleThemeDoubleCheck => 'Կրկնակի շախ';

  @override
  String get puzzleThemeDoubleCheckDescription => 'Շախ միաժամանակ երկու խաղաքարով՝ բաց հարձակման միջոցով։ Հնարավոր չէ վերցնել երկու գրոհող խաղաքարերը և հնարավոր չէ ծածկվել դրանցից, հետևաբար արքան կարող է միայն հեռանալ շախից։';

  @override
  String get puzzleThemeEndgame => 'Վերջնախաղ';

  @override
  String get puzzleThemeEndgameDescription => 'Մարտավարություն խաղի վերջնամասում։';

  @override
  String get puzzleThemeEnPassant => 'Կողանցիկ հարված';

  @override
  String get puzzleThemeEnPassantAdjacentCaptureDescription => 'A tactic involving the en passant rule, where a pawn can capture an opposing pawn that has just moved next to it with its initial two-square move.';

  @override
  String get puzzleThemeEpauletteMate => 'Epaulette mate';

  @override
  String get puzzleThemeEpauletteMateDescription => 'Two adjacent escape squares for a checked king are occupied by other pieces.';

  @override
  String get puzzleThemeExposedKing => 'Մերկ արքա';

  @override
  String get puzzleThemeExposedKingDescription => 'Անպաշտպան կամ թույլ պաշտպանված արքան հաճախ դառնում է մատային գրոհի զոհը։';

  @override
  String get puzzleThemeFork => 'Պատառաքաղ';

  @override
  String get puzzleThemeForkOpposingPiecesDescription => 'A move where a piece attacks two or more opposing pieces simultaneously.';

  @override
  String get puzzleThemeHangingPiece => 'Անպաշտպան խաղաքար';

  @override
  String get puzzleThemeHangingPieceDescription => 'Մարտավարություն, որի ժամանակ մրցակցի խաղաքարը պաշտպանված չէ կամ լավ պաշտպանված չէ և կարող է վերցվել։';

  @override
  String get puzzleThemeHookMate => 'Հուք մատ';

  @override
  String get puzzleThemeHookMateOpposingPawnDescription => 'Checkmate using a rook, knight, and pawn, where an opposing pawn blocks the king\'s escape.';

  @override
  String get puzzleThemeInterference => 'Ծածկում';

  @override
  String get puzzleThemeInterferenceDescription => 'Քայլ, որով ծածկվում է մրցակցի հեռահար խաղաքարերի համագործակցության գիծը, որի արդյունքում այդ խաղաքարերը կամ նրանցից մեկը դառնում են անպաշտպան։ Օրինակ, ձին կանգնում է նավակների միջև գտնվող պաշտպանված վանդակին։';

  @override
  String get puzzleThemeIntermezzo => 'Միջանկյալ քայլ';

  @override
  String get puzzleThemeIntermezzoDescription => 'Սպասելի քայլ կատարելու փոխարեն, սկզբում կատարվում է այլ, անմիջական սպառնալիք ստեղծող քայլ, որին մրցակիցը պետք է պատասխանի։ Հայտնի է նաև  «Zwischenzug» կամ «Intermezzo» անուններով։';

  @override
  String get puzzleThemeKillBoxMate => '«Մահացու տուփ» մատ';

  @override
  String get puzzleThemeKillBoxMateDescription => 'Նավակը տեղադրվում է մրցակցի արքայի կողքին՝ թագուհու պաշտպանության տակ, որը միաժամանակ կանխում է արքայի փախուստը։ Նավակը և թագուհին մրցակցի արքան վերցնում են 3x3 «մահացու տուփի» մեջ։';

  @override
  String get puzzleThemePillsburysMate => 'Pillsbury\'s mate';

  @override
  String get puzzleThemePillsburyMateRookAndBishopDescription => 'A rook delivers checkmate to the king, while a bishop helps confine it.';

  @override
  String get puzzleThemeMorphysMate => 'Morphy\'s mate';

  @override
  String get puzzleThemeMorphyMateBishopAndRookDescription => 'A bishop delivers checkmate to the king, while a rook helps confine it.';

  @override
  String get puzzleThemeSwallowstailMate => 'Swallow\'s tail mate';

  @override
  String get puzzleThemeSwallowstailMateDescription => 'A checkmate pattern that visually resembles the appearance of a swallow’s tail, similar to a V shape.';

  @override
  String get puzzleThemeTriangleMate => 'Triangle mate';

  @override
  String get puzzleThemeTriangleMateDescription => 'The queen and rook, one square away from the enemy king, are on the same rank or file, separated by one square, forming a triangle.';

  @override
  String get puzzleThemeVukovicMate => 'Վուկովիչի մատ';

  @override
  String get puzzleThemeVukovicMateDescription => 'Նավակը և ձին համատեղ մատ են անում արքային։ Մեկ խաղաքարով պաշտպանված նավակը մատ է անում, իսկ ձին կտրում է մրցակցի արքայի նահանջի դաշտերը։';

  @override
  String get puzzleThemeKnightEndgame => 'Ձիու վերջնախաղ';

  @override
  String get puzzleThemeKnightEndgameDescription => 'Միայն ձիերով և զինվորներով վերջնախաղ։';

  @override
  String get puzzleThemeLong => 'Եռաքայլ խնդիր';

  @override
  String get puzzleThemeLongDescription => 'Երեք քայլ մինչև հաղթանակ։';

  @override
  String get puzzleThemeMaster => 'Վարպետների պարտիաներ';

  @override
  String get puzzleThemeMasterDescription => 'Խնդիրներ տիտղոսակիր խաղացողների մասնակցությամբ պարտիաներից։';

  @override
  String get puzzleThemeMasterVsMaster => 'Երկու վարպետների պարտիաներ';

  @override
  String get puzzleThemeMasterVsMasterDescription => 'Խնդիրներ երկու տիտղոսակիր խաղացողների մասնակցությամբ պարտիաներից։';

  @override
  String get puzzleThemeMate => 'Մատ';

  @override
  String get puzzleThemeMateDescription => 'Ավարտեք խաղը գեղեցիկ';

  @override
  String get puzzleThemeMateIn1 => 'Մատ 1 քայլից';

  @override
  String get puzzleThemeMateIn1Description => 'Արեք մատ մեկ քայլից։';

  @override
  String get puzzleThemeMateIn2 => 'Մատ 2 քայլից';

  @override
  String get puzzleThemeMateIn2Description => 'Արեք մատ երկու քայլից։';

  @override
  String get puzzleThemeMateIn3 => 'Մատ 3 քայլից';

  @override
  String get puzzleThemeMateIn3Description => 'Արեք մատ երեք քայլից։';

  @override
  String get puzzleThemeMateIn4 => 'Մատ 4 քայլից';

  @override
  String get puzzleThemeMateIn4Description => 'Արեք մատ չորս քայլից։';

  @override
  String get puzzleThemeMateIn5 => 'Մատ 5 և ավելի քայլից';

  @override
  String get puzzleThemeMateIn5Description => 'Գտեք դեպի մատը տանող քայլերի հաջորդականությունը։';

  @override
  String get puzzleThemeMiddlegame => 'Միջնախաղ';

  @override
  String get puzzleThemeMiddlegameDescription => 'Մարտավարություն խաղի երկրորդ փուլում։';

  @override
  String get puzzleThemeOneMove => 'Մեկքայլանի խնդիր';

  @override
  String get puzzleThemeOneMoveDescription => 'Խնդիր, որտեղ պետք է անել միայն մեկ հաղթող քայլ։';

  @override
  String get puzzleThemeOpening => 'Սկզբնախաղ';

  @override
  String get puzzleThemeOpeningDescription => 'Մարտավարություն խաղի առաջին փուլում։';

  @override
  String get puzzleThemeOperaMate => 'Opera mate';

  @override
  String get puzzleThemeOperaMateDescription => 'Check the king with a rook and use a bishop to defend the rook.';

  @override
  String get puzzleThemePawnEndgame => 'Զինվորային վերջնախաղ';

  @override
  String get puzzleThemePawnEndgameDescription => 'Վերջնախաղ զինվորներով։';

  @override
  String get puzzleThemePin => 'Կապ';

  @override
  String get puzzleThemePinDescription => 'Կապի օգտագործումով մարտավարություն, երբ խաղաքարը չի կարող քայլել, այլապես գրոհի տակ կհայտնվի նրա հետևում գտնվող ավելի արժեքավոր խաղաքարը։';

  @override
  String get puzzleThemePromotion => 'Վերածում';

  @override
  String get puzzleThemePromotePawnToQueenRookOrMinor => 'Promote one of your pawns to a queen, rook or minor piece.';

  @override
  String get puzzleThemeQueenEndgame => 'Թագուհու վերջնախաղ';

  @override
  String get puzzleThemeQueenEndgameDescription => 'Միայն թագուհիներով և զինվորներով վերջնախաղ։';

  @override
  String get puzzleThemeQueenRookEndgame => 'Թագուհով և նավակով վերջնախաղ';

  @override
  String get puzzleThemeQueenRookEndgameDescription => 'Միայն թագուհիներով, նավակներով և զինվորներով վերջնախաղ։';

  @override
  String get puzzleThemeQueensideAttack => 'Գրոհ թագուհու թևում';

  @override
  String get puzzleThemeQueensideAttackDescription => 'Գրոհ մրցակցի՝ երկար կողմում փոխատեղում կատարած արքայի վրա։';

  @override
  String get puzzleThemeQuietMove => 'Հանգիստ քայլ';

  @override
  String get puzzleThemeQuietMoveDescription => 'Քայլ առանց շախի կամ խաղաքար վերցնելու, որն այնուամենայնիվ նախապատրաստում է անխուսափելի սպառնալիք։';

  @override
  String get puzzleThemeRookEndgame => 'Նավակային վերջնախաղ';

  @override
  String get puzzleThemeRookEndgameDescription => 'Միայն նավակներով և զինվորներով վերջնախաղ։';

  @override
  String get puzzleThemeSacrifice => 'Զոհաբերություն';

  @override
  String get puzzleThemeSacrificeDescription => 'Մարտավարություն, որի ժամանակ տրվում է որևէ խաղաքար` առավելություն ստանալու, մատ հայտարարելու կամ պարտիան ոչ-ոքի ավարտելու նպատակով։';

  @override
  String get puzzleThemeShort => 'Երկքայլանի խնդիր';

  @override
  String get puzzleThemeShortDescription => 'Երկու քայլ մինչև հաղթանակ։';

  @override
  String get puzzleThemeSkewer => 'Գծային հարձակում';

  @override
  String get puzzleThemeSkewerDescription => 'Կապի տեսակ է, բայց այս դեպքում հակառակն է՝ ավելի թանկ խաղաքարը հայտնվում է պակաս արժեքավոր կամ համարժեք խաղաքարի գրոհի գծում։';

  @override
  String get puzzleThemeSmotheredMate => 'Խեղդուկ մատ';

  @override
  String get puzzleThemeSmotheredMateDescription => 'Մատ ձիով արքային, որը չի կարող փախչել, որովհետև շրջափակված է (խեղդված է) սեփական խաղաքարերով։';

  @override
  String get puzzleThemeSuperGM => 'Սուպերգրոսմայստերների պարտիաներ';

  @override
  String get puzzleThemeSuperGMDescription => 'Խնդիրներ աշխարհի լավագույն շախմատիստների պարտիաներից։';

  @override
  String get puzzleThemeTrappedPiece => 'Խաղաքարի որսում';

  @override
  String get puzzleThemeTrappedPieceDescription => 'Խաղաքարը չի կարող հեռանալ հարձակումից, քանի որ չունի նահանջի ազատ դաշտեր, կամ այդ դաշտերը ևս հարվածի տակ են։';

  @override
  String get puzzleThemeUnderPromotion => 'Թույլ վերածում';

  @override
  String get puzzleThemeUnderPromotionDescription => 'Զինվորի վերածում ոչ թե թագուհու, այլ ձիու, փղի կամ նավակի։';

  @override
  String get puzzleThemeVeryLong => 'Բազմաքայլ խնդիր';

  @override
  String get puzzleThemeVeryLongDescription => 'Չորս կամ ավելի քայլ հաղթելու համար։';

  @override
  String get puzzleThemeXRayAttack => 'Ռենտգեն';

  @override
  String get puzzleThemeXRayAttackDescription => 'Իրավիճակ, երբ հեռահար խաղաքարի հարձակման կամ պաշտպանության գծին կանգնած է մրցակցի խաղաքարը։';

  @override
  String get puzzleThemeZugzwang => 'Ցուգցվանգ';

  @override
  String get puzzleThemeZugzwangDescription => 'Մրցակիցը ստիպված է անել հնարավոր փոքրաթիվ քայլերից մեկը,  բայց քայլերից ցանկացածը տանում է դիրքի վատացման։';

  @override
  String get puzzleThemeMix => 'Խառը խնդիրներ';

  @override
  String get puzzleThemeMixDescription => 'Ամեն ինչից` քիչ-քիչ։ Դուք չգիտեք` ինչ է սպասվում, այնպես որ, պատրաստ եղեք ամեն ինչի։ Ինչպես իսկական պարտիայում։';

  @override
  String get puzzleThemePlayerGames => 'Խաղացողի պարտիաները';

  @override
  String get puzzleThemePlayerGamesDescription => 'Գտնել խնդիրներ, որոնք ստեղծվել են Ձեր պարտիաներից, կամ այլ խաղացողների պարտիաներից։';

  @override
  String puzzleThemePuzzleDownloadInformation(String param) {
    return 'Այս խնդիրները հանրության սեփականությունն են, և Դուք կարող եք ներբեռնել դրանք՝ $param։';
  }

  @override
  String get recapAwaitQuestion => 'What have you been up to this year?';

  @override
  String recapRecapReady(String param) {
    return 'Your $param recap is ready!';
  }

  @override
  String get searchSearch => 'Փնտրել';

  @override
  String get searchSortBy => 'Դասակարգել ըստ';

  @override
  String get settingsSettings => 'Կարգավորումներ';

  @override
  String get settingsCloseAccount => 'Փակել հաշիվը';

  @override
  String get settingsManagedAccountCannotBeClosed => 'Ձեր հաշիվը կառավարվում է և չի կարող փակվել։';

  @override
  String get settingsCantOpenSimilarAccount => 'Դուք չեք կարողանա ստեղծել նույն անունով մասնակցային հաշիվ, նույնիսկ եթե տառաշարերը (մեծատառ-փոքրատառ) տարբերվեն։';

  @override
  String get settingsCancelKeepAccount => 'Cancel and keep my account';

  @override
  String get settingsCloseAccountAreYouSure => 'Are you sure you want to close your account?';

  @override
  String get settingsThisAccountIsClosed => 'Այս հաշիվը փակված է:';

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
  String get challengeAFriend => 'Challenge a friend';

  @override
  String get playAgainstComputer => 'Play against computer';

  @override
  String get gameMode => 'Game mode';

  @override
  String get createLobbyGame => 'Create lobby game';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => 'Որևէ մեկին խաղի հրավիրելու համար ուղարկեք ստորև տրված հղումը';

  @override
  String get gameOver => 'Խաղն ավարտված է';

  @override
  String get waitingForOpponent => 'Սպասում եմ հակառակորդին';

  @override
  String get orLetYourOpponentScanQrCode => 'Կամ թույլ տվեք Ձեր մրցակցին սկանավորել այս QR-կոդը';

  @override
  String get reusableChallengeUrl => 'Reusable challenge URL';

  @override
  String get permanentLinkForAnyoneToChallengeYou => 'A permanent link for anyone to challenge you with these exact settings.';

  @override
  String get waiting => 'Սպասում եմ';

  @override
  String get yourTurn => 'Ձեր հերթն է';

  @override
  String aiNameLevelAiLevel(String param1, String param2) {
    return '$param1, մակարդակ՝ $param2';
  }

  @override
  String get level => 'Մակարդակ';

  @override
  String get strength => 'Ուժ';

  @override
  String get toggleTheChat => 'Թաքցնել/ցուցադրել զրուցարանը';

  @override
  String get chat => 'Զրուցարան';

  @override
  String get resign => 'Հանձնվել';

  @override
  String get checkmate => 'Շախ և մատ';

  @override
  String get stalemate => 'Պատ';

  @override
  String get white => 'Սպիտակներ';

  @override
  String get black => 'Սևեր';

  @override
  String get asWhite => 'սպիտակների կողմից';

  @override
  String get asBlack => 'սևերի կողմից';

  @override
  String get randomColor => 'Կամայական գույն';

  @override
  String get createAGame => 'Ստեղծել նոր խաղ';

  @override
  String get createTheGame => 'Create the game';

  @override
  String get whiteIsVictorious => 'Սպիտակները հաղթեցին';

  @override
  String get blackIsVictorious => 'Սևերը հաղթեցին';

  @override
  String get youPlayTheWhitePieces => 'Դուք խաղում եք սպիտակ խաղաքարերով։';

  @override
  String get youPlayTheBlackPieces => 'Դուք խաղում եք սև խաղաքարերով։';

  @override
  String get itsYourTurn => 'Ձեր Քայլն է!';

  @override
  String get cheatDetected => 'Հայտնաբերվել է խարդախություն';

  @override
  String get kingInTheCenter => 'Արքան կենտրոնում է';

  @override
  String get threeChecks => 'Երեք շախ';

  @override
  String get raceFinished => 'Մրցավազքը ավարտվեց';

  @override
  String get variantEnding => 'Տարբերակի ավարտ';

  @override
  String get newOpponent => 'Գտնել նոր հակառակորդ';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => 'Ձեր հակառակորդը ուզում է կրկին խաղալ Ձեզ հետ';

  @override
  String get joinTheGame => 'Միանալ խաղին';

  @override
  String get whitePlays => 'Խաղում են սպիտակները';

  @override
  String get blackPlays => 'Խաղում են սևերը';

  @override
  String get opponentLeftChoices => 'Հակառակորդը լքել է խաղը։ Դուք կարող եք պահանջել հաղթանակ, ոչ-ոքի կամ սպասել։';

  @override
  String get forceResignation => 'Պահանջել հաղթանակ';

  @override
  String get forceDraw => 'Պահանջել ոչ-ոքի';

  @override
  String get talkInChat => 'Խնդրում ենք զրուցարանում լինել բարեհամբույր:';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'Առաջինը, ով կայցելի այս հղումով, կխաղա Ձեզ հետ։';

  @override
  String get whiteResigned => 'Սպիտակները հանձնվեցին';

  @override
  String get blackResigned => 'Սևերը հանձնվեցին';

  @override
  String get whiteLeftTheGame => 'Սպիտակները լքեցին խաղը';

  @override
  String get blackLeftTheGame => 'Սևերը լքեցին խաղը';

  @override
  String get whiteDidntMove => 'Սպիտակները քայլ չեն կատարել';

  @override
  String get blackDidntMove => 'Սևերը քայլ չեն կատարել';

  @override
  String get whiteAborted => 'White aborted the game';

  @override
  String get blackAborted => 'Black aborted the game';

  @override
  String get requestAComputerAnalysis => 'Համակարգչային վերլուծություն պատվիրել';

  @override
  String get computerAnalysis => 'Համակարգչային վերլուծություն';

  @override
  String get computerAnalysisAvailable => 'Առկա է համակարգչի վերլուծություն';

  @override
  String get computerAnalysisDisabled => 'Համակարգչային վերլուծությունն անջատված է';

  @override
  String get analysis => 'Վերլուծության տախտակ';

  @override
  String depthX(String param) {
    return 'Խորություն $param';
  }

  @override
  String get usingServerAnalysis => 'Օգտագործել սերվերի վերլուծությունը';

  @override
  String get loadingEngine => 'Շարժիչի բեռնում...';

  @override
  String get calculatingMoves => 'Կատարվում է քայլերի հաշվարկ...';

  @override
  String get engineFailed => 'Ծրագիրը բեռնելու սխալ';

  @override
  String get cloudAnalysis => 'Ամպի վերլուծություն';

  @override
  String get goDeeper => 'Ավելի խորանալ';

  @override
  String get showThreat => 'Ցուցադրել սպառնալիքը';

  @override
  String get inLocalBrowser => 'Տեղական բրաուզերում';

  @override
  String get toggleLocalEvaluation => 'Միացնել լոկալ գնահատականը';

  @override
  String get promoteVariation => 'Փոխել տարբերակը';

  @override
  String get makeMainLine => 'Դարձնել հիմնական տարբերակ';

  @override
  String get deleteFromHere => 'Ջնջել այստեղից';

  @override
  String get collapseVariations => 'Թաքցնել տարբերակները';

  @override
  String get expandVariations => 'Ցուցադրել տարբերակները';

  @override
  String get forceVariation => 'Պարտադրել վարիացիան';

  @override
  String get copyVariationPgn => 'Տարբերակը պատճենել PGN ձևաչափով';

  @override
  String get copyMainLinePgn => 'Copy main line PGN';

  @override
  String get move => 'Քայլ';

  @override
  String get variantLoss => 'Տարբերակը պարտվում է';

  @override
  String get variantWin => 'Տարբերակը հաղթում է';

  @override
  String get insufficientMaterial => 'Առկա նյութը մատի համար բավարար չէ';

  @override
  String get pawnMove => 'Զինվորի քայլ';

  @override
  String get capture => 'Փոխանակում';

  @override
  String get close => 'Փակել';

  @override
  String get winning => 'Հաղթում է';

  @override
  String get losing => 'Պարտվում է';

  @override
  String get drawn => 'Ոչ-ոքիով';

  @override
  String get unknown => 'Անհայտ';

  @override
  String get database => 'Բազա';

  @override
  String get whiteDrawBlack => 'Սպիտակ / Ոչ-ոքի / Սև';

  @override
  String averageRatingX(String param) {
    return 'Միջին վարկանիշ $param';
  }

  @override
  String minRatingX(String param) {
    return 'Minimum rating of $param';
  }

  @override
  String maxRatingX(String param) {
    return 'Maximum rating of $param';
  }

  @override
  String get recentGames => 'Վերջին խաղեր';

  @override
  String get topGames => 'Լավագույն խաղեր';

  @override
  String masterDbExplanation(String param1, String param2, String param3) {
    return '2 միլիոն OTB պարտիաներ  $param1+ $param2-ից $param3 FIDE-ի վարկանիշով խաղացողների';
  }

  @override
  String get dtzWithRounding => 'DTZ50\'\' կլորացումով` կախված կիսաքայլերի քանակից մինչև հաջորդ վերցնելը կամ զինվորի քայլը';

  @override
  String get noGameFound => 'Ոչ մի խաղ չի գտնվել';

  @override
  String get maxDepthReached => 'Արձանագրված է առավելագույն խորություն։';

  @override
  String get maybeIncludeMoreGamesFromThePreferencesMenu => 'Փորձեք կարգավորումներում միացնել ավելի շատ խաղեր։';

  @override
  String get openings => 'Սկզբնախաղեր';

  @override
  String get openingExplorer => 'Սկզբնախաղերի դիտարկիչ';

  @override
  String get openingEndgameExplorer => 'Սկզբնախաղերի/վերջնախաղերի տեղեկատու';

  @override
  String xOpeningExplorer(String param) {
    return '$param սկզբնախաղերի դիտարկիչ';
  }

  @override
  String get playFirstOpeningEndgameExplorerMove => 'Խաղալ սկզբնախաղեր­/վերջնախաղեր սովորողի առաջին քայլը';

  @override
  String get winPreventedBy50MoveRule => 'Հաղթանակը կասեցված Է 50 քայլի օրենքի համաձայն';

  @override
  String get lossSavedBy50MoveRule => 'Պարտությունը կասեցված Է 50 քայլի օրենքի համաձայն';

  @override
  String get winOr50MovesByPriorMistake => 'Հաղթանակ կամ 50 քայլ վերջին սխալից հետո';

  @override
  String get lossOr50MovesByPriorMistake => 'Պարտություն կամ 50 քայլ վերջին սխալից հետո';

  @override
  String get unknownDueToRounding => 'Հաղթանակը երաշխավորված է միայն այն դեպքում, եթե առաջարկվող քայլերի հաջորդականությունը կատարվել է վերջին անգամ խաղաքարը վերցնելուց կամ զինվորական քայլից՝ Syzygy-ի բազաներում DTZ արժեքների հնարավոր կլորացման պատճառով:';

  @override
  String get allSet => 'Ամեն ինչ պատրաստ է։';

  @override
  String get importPgn => 'Ներմուծել PGN';

  @override
  String get delete => 'Ջնջել';

  @override
  String get deleteThisImportedGame => 'Ջնջե՞լ ներմուծված խաղը';

  @override
  String get replayMode => 'Դիտել կրկնապատկերը';

  @override
  String get realtimeReplay => 'Ինչպես պարտիայում';

  @override
  String get byCPL => 'Ըստ սխալների';

  @override
  String get enable => 'Միացնել';

  @override
  String get bestMoveArrow => 'Լավագույն քայլի սլաքը';

  @override
  String get showVariationArrows => 'Ցուցադրել տարբերակների սլաքները';

  @override
  String get visualMotifs => 'Visual motifs';

  @override
  String get undefendedPieces => 'Undefended pieces';

  @override
  String get pinnedPieces => 'Pinned pieces';

  @override
  String get checkableKing => 'Checkable king';

  @override
  String get multipleLines => 'Մի քանի շարունակություն';

  @override
  String get multipleLinesDescription => 'Set number of evaluation lines and move arrows on the board';

  @override
  String get searchTime => 'Search time';

  @override
  String get searchTimeDescription => 'Set time to evaluate fresh positions';

  @override
  String get threads => 'Threads';

  @override
  String get threadsDescription => 'Set this below your CPU\'s thread count, the ticks mark a good safe choice';

  @override
  String get threadsDescriptionMobile => 'More threads will use more battery for better analysis';

  @override
  String get cpus => 'Պրոցեսորներ';

  @override
  String get memory => 'Հիշողություն';

  @override
  String get memoryDescription => 'Higher values may improve performance';

  @override
  String get infiniteAnalysis => 'Անվերջ վերլուծություն';

  @override
  String get removesTheDepthLimit => 'Վերացնում է խորության սահմանափակումը և տաք պահում ձեր համակարգիչը';

  @override
  String get blunder => 'Վրիպում';

  @override
  String get mistake => 'Սխալ';

  @override
  String get inaccuracy => 'Անճշտություն';

  @override
  String get moveTimes => 'Քայլի տևողություն';

  @override
  String get flipBoard => 'Շրջել խաղատախտակը';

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
  String get threefoldRepetition => 'Եռակի կրկնություն';

  @override
  String get claimADraw => 'Պահանջել ոչ-ոքի';

  @override
  String get drawClaimed => 'Draw claimed';

  @override
  String get offerDraw => 'Առաջարկել ոչ-ոքի';

  @override
  String get draw => 'Ոչ-ոքի';

  @override
  String get drawByMutualAgreement => 'Ոչ-ոքի՝ փոխադարձ համաձայնությամբ';

  @override
  String get fiftyMovesWithoutProgress => '50 քայլ առանց առաջընթացի';

  @override
  String get currentGames => 'Այժմ օնլայն ընթացող խաղերը';

  @override
  String joinedX(String param) {
    return 'Joined $param';
  }

  @override
  String get viewInFullSize => 'Մեծացնել չափը';

  @override
  String get logOut => 'Ելք';

  @override
  String get signIn => 'Մուտք';

  @override
  String get rememberMe => 'Հիշել ինձ';

  @override
  String get youNeedAnAccountToDoThat => 'Դա անելու համար պետք է հաշիվ ունենալ';

  @override
  String get signUp => 'Գրանցվել';

  @override
  String get computersAreNotAllowedToPlay => 'Համակարգիչներն ու համակարգչից օգնություն վերցնող խաղացողներն իրավունք չունեն խաղալ։ Խնդրում ենք խաղալիս չօգտվել շախմատային ծրագրերից, տվյալների բազաներից և այլ մարդկանց օգնությունից:';

  @override
  String get games => 'Խաղեր';

  @override
  String get forum => 'Ֆորում';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 գրառել է $param2 ֆորումում';
  }

  @override
  String get latestForumPosts => 'Վերջին գրառումները ֆորումում';

  @override
  String get players => 'Խաղացողներ';

  @override
  String get friends => 'Ընկերներ';

  @override
  String get otherPlayers => 'այլ խաղացողներ';

  @override
  String get discussions => 'Հաղորդագրություններ';

  @override
  String get today => 'Այսօր';

  @override
  String get yesterday => 'Երեկ';

  @override
  String get minutesPerSide => 'Րոպեներ ամեն կողմի համար';

  @override
  String get variant => 'Տարբերակ';

  @override
  String get variants => 'Տարբերակներ';

  @override
  String get variantsDescription => 'More ways to play';

  @override
  String get timeControl => 'Ժամակարգ';

  @override
  String get realTime => 'Ժամանակով';

  @override
  String get correspondence => 'Նամակագրական';

  @override
  String get daysPerTurn => 'Օրեր քայլի համար';

  @override
  String get oneDay => 'Մեկ օր';

  @override
  String get time => 'Ժամանակ';

  @override
  String get rating => 'Վարկանիշ';

  @override
  String get ratingStats => 'Վարկանիշների բաշխում';

  @override
  String get username => 'Օգտատիրոջ անուն';

  @override
  String get usernameOrEmail => 'Օգտատիրոջ անուն կամ email';

  @override
  String get changeUsername => 'Փոխել օգտանունը';

  @override
  String get changeUsernameNotSame => 'Կարելի է փոխել միայն նշանների ստեղնաշարքը։ Օրինակ, «hayktadevosyan»-ը դարձնել «HaykTadevosyan»։';

  @override
  String get changeUsernameDescription => 'Փոխել օգտանունը։ Սա կարող է արվել ընդամենը մեկ անգամ, միայն թույլատրվում է օգտանվան փոքրատառերը դարձնել մեծատառ և հակառակը։';

  @override
  String get signupUsernameHint => 'Համոզվեք, որ ընտրել եք պարկեշտ մասնակցային անուն։ Հետագայում այն փոխել չեք կարողանա, ընդ որում, անպարկեշտ անուններով մասնակցային հաշիվները կփակվեն։';

  @override
  String get signupEmailPromise => 'We will only send you emails about your account and never share your email.';

  @override
  String get password => 'Գաղտնաբառ';

  @override
  String get showPassword => 'Show password';

  @override
  String get changePassword => 'Փոխել գաղտնաբառը';

  @override
  String get changeEmail => 'Փոխել էլ. փոստը';

  @override
  String get email => 'Էլ. փոստ';

  @override
  String get passwordReset => 'Վերականգնել գաղտնաբառը';

  @override
  String get forgotPassword => 'Մոռացել ե՞ք գաղտնաբառը';

  @override
  String get error_weakPassword => 'Այդ գաղտնաբառը շատ տարածված է, և այն չափազանց հեշտ է գուշակել։';

  @override
  String get error_namePassword => 'Խնդրում ենք՝ Ձեր մասնակցային անունը մի՛ օգտագործեք որպես գաղտնաբառ։';

  @override
  String get blankedPassword => 'Նույն գաղտնաբառը Դուք օգտագործել եք այլ կայքում, իսկ այդ կայքը վարկաբեկվել է։ Այժմ Lichess-ի Ձեր մասնակցային հաշվի անվտանգության համար անհրաժեշտ է սահմանել նոր գաղտնաբառ։ Շնորհակալություն ըմբռնումով մոտենալու համար։';

  @override
  String get youAreLeavingLichess => 'Դուք լքում եք Lichess-ը';

  @override
  String get neverTypeYourPassword => 'Երբեք մի՛ մուտքագրեք Lichess-ի գաղտնաբառը այլ կայքերում։';

  @override
  String proceedToX(String param) {
    return 'Անցնել $param';
  }

  @override
  String get passwordSuggestion => 'Մի՛ ընտրեք այլ անձանց առաջարկած գաղտնաբառը։ Նրանք դրա օգնությամբ կգողանան Ձեր մասնակցային հաշիվը։';

  @override
  String get emailSuggestion => 'Մի՛ ընտրեք այլ անձանց առաջարկած էլեկտրոնային փոստի հասցեն։ Նրանք դրա օգնությամբ կգողանան Ձեր մասնակցային հաշիվը։';

  @override
  String get emailConfirmHelp => 'Օգնություն էլեկտրոնային փոստի հաստատման հարցում';

  @override
  String get emailConfirmNotReceived => 'Գրանցվելուց հետո էլփոստին չե՞ք ստացել հաստատման նամակը:';

  @override
  String get whatSignupUsername => 'Ի՞նչ օգտանուն եք ընտրել գրանցվելու համար:';

  @override
  String usernameNotFound(String param) {
    return 'Մենք չկարողացանք գտնել որևէ օգտատիրոջ այս անունով՝ $param:';
  }

  @override
  String get usernameCanBeUsedForNewAccount => 'Նոր հաշիվ ստեղծելու համար Դուք կարող եք օգտագործել այս օգտանունը';

  @override
  String emailSent(String param) {
    return 'Մենք նամակ ենք ուղարկել $param հասցեին:';
  }

  @override
  String get emailCanTakeSomeTime => 'Հասնելու համար կարող է որոշ ժամանակ պահանջվել։';

  @override
  String get refreshInboxAfterFiveMinutes => 'Սպասեք 5 րոպե և թարմացրեք Ձեր էլփոստի մուտքային արկղը։';

  @override
  String get checkSpamOrJunkFolder => 'If you do not receive a confirmation email, check your Spam or Junk folder. Be sure to indicate messages from lichess.org as safe and \"not spam\", so you can stay informed of important communications.';

  @override
  String sendEmailForAccountVerification(String param) {
    return 'If you can\'t find your confirmation email, send an email to $param and we\'ll confirm your account for you.';
  }

  @override
  String accountConfirmed(String param) {
    return '$param օգտատերը հաջողությամբ հաստատվել է:';
  }

  @override
  String accountCanLogin(String param) {
    return 'Դուք կարող եք մուտք գործել հենց հիմա որպես $param:';
  }

  @override
  String get accountConfirmationEmailNotNeeded => 'Ձեզ անհրաժեշտ չէ հաստատման նամակ։';

  @override
  String accountClosed(String param) {
    return '$param հաշիվը փակված է:';
  }

  @override
  String accountRegisteredWithoutEmail(String param) {
    return '$param հաշիվը գրանցվել է առանց էլփոստի:';
  }

  @override
  String get rank => 'Դասակարգում';

  @override
  String rankX(String param) {
    return 'Դասակարգում՝ $param';
  }

  @override
  String get gamesPlayed => 'Խաղացած խաղեր';

  @override
  String get ok => 'Լավ';

  @override
  String get cancel => 'Հերքել';

  @override
  String get whiteRanOutOfTime => 'White ran out of time';

  @override
  String get blackRanOutOfTime => 'Black ran out of time';

  @override
  String get drawOfferSent => 'Ոչ-ոքի առաջարկը ուղարկված է';

  @override
  String get drawOfferAccepted => 'Ոչ-ոքի առաջարկը ընդունվել է';

  @override
  String get whiteOffersDraw => 'Սպիտակներն առաջարկում են ոչ-ոքի';

  @override
  String get blackOffersDraw => 'Սևերն առաջարկում են ոչ-ոքի';

  @override
  String get whiteDeclinesDraw => 'Սպիտակները մերժում են ոչ-ոքին';

  @override
  String get blackDeclinesDraw => 'Սևերը մերժում են ոչ-ոքին';

  @override
  String get yourOpponentOffersADraw => 'Ձեր հակառակորդը առաջարկում է ոչ-ոքի';

  @override
  String get accept => 'Համաձայնվել';

  @override
  String get decline => 'Մերժել';

  @override
  String get playingRightNow => 'Այս պահին խաղում են';

  @override
  String get eventInProgress => 'Խաղում են այս պահին';

  @override
  String get finished => 'Ավարտվել է';

  @override
  String get abortGame => 'Կասեցնել խաղը';

  @override
  String get gameAborted => 'Խաղը կասեցված է';

  @override
  String get standard => 'Ստանդարտ';

  @override
  String get customPosition => 'Կարգավորվող դիրք';

  @override
  String get unlimited => 'Անսահմանափակ';

  @override
  String get unlimitedDescription => 'Take all the time you need';

  @override
  String get mode => 'Տեսակը';

  @override
  String get casual => 'Առանց վարկանիշի';

  @override
  String get rated => 'Վարկանիշային';

  @override
  String get casualTournament => 'Առանց վարկանիշի';

  @override
  String get ratedTournament => 'Վարկանիշային';

  @override
  String get thisGameIsRated => 'Խաղը Վարկանիշային է';

  @override
  String get rematch => 'Կրկին խաղալ';

  @override
  String get rematchOfferSent => 'Ռևանշի առաջարկը ուղարկված է';

  @override
  String get rematchOfferAccepted => 'Ռևանշի առաջարկը ընդունված է';

  @override
  String get rematchOfferCanceled => 'Ռևանշի առաջարկը կասեցված է';

  @override
  String get rematchOfferDeclined => 'Ռևանշի առաջարկը մերժված է';

  @override
  String get cancelRematchOffer => 'Կասեցնել ռևանշի առաջարկը';

  @override
  String get viewRematch => 'Ցույց տալ ռեւանշը';

  @override
  String get confirmMove => 'Հաստատել քայլը';

  @override
  String get play => 'Խաղալ';

  @override
  String get inbox => 'Փոստարկղ';

  @override
  String get chatRoom => 'Զրուցարանի պատուհան';

  @override
  String get loginToChat => 'Մուտք գործել զրուցարան';

  @override
  String get youHaveBeenTimedOut => 'Զրուցարանը ժամանակավորապես անհասանելի Ձեզ համար։';

  @override
  String get spectatorRoom => 'Հանդիսատեսների սենյակ';

  @override
  String get composeMessage => 'Գրել հաղորդագրություն';

  @override
  String get subject => 'Թեմա';

  @override
  String get send => 'Ուղարկել';

  @override
  String get incrementInSeconds => 'Ավելացումը ըստ վայրկյանների';

  @override
  String get freeOnlineChess => 'Անվճար օնլայն շախմատ';

  @override
  String get exportGames => 'Էկսպորտ անել խաղերը';

  @override
  String get ratingFilter => 'Rating filter';

  @override
  String get thisAccountViolatedTos => 'Այս օգտատերը խախտել է Lichess-ի օգտագործման պայմանները';

  @override
  String get openingExplorerAndTablebase => 'Սկզբնախաղերի և վերջնախաղերի բազա՝ &';

  @override
  String get takeback => 'Քայլը հետ վերցնել';

  @override
  String get proposeATakeback => 'Քայլը հետ վերցնելու առաջարկ անել';

  @override
  String get whiteProposesTakeback => 'White proposes takeback';

  @override
  String get blackProposesTakeback => 'Black proposes takeback';

  @override
  String get takebackPropositionSent => 'Քայլը հետ վերցնելու առաջարկն ուղարկված է';

  @override
  String get whiteDeclinesTakeback => 'White declines takeback';

  @override
  String get blackDeclinesTakeback => 'Black declines takeback';

  @override
  String get whiteAcceptsTakeback => 'White accepts takeback';

  @override
  String get blackAcceptsTakeback => 'Black accepts takeback';

  @override
  String get whiteCancelsTakeback => 'White cancels takeback';

  @override
  String get blackCancelsTakeback => 'Black cancels takeback';

  @override
  String get yourOpponentProposesATakeback => 'Ձեր հակառակորդը առաջարկում է քայլը հետ վերցնել';

  @override
  String get bookmarkThisGame => 'Էջանշել այս խաղը';

  @override
  String get tournament => 'Մրցաշար';

  @override
  String get tournaments => 'Մրցաշարեր';

  @override
  String get tournamentPoints => 'Մրցաշարային  միավորներ';

  @override
  String get viewTournament => 'Դիտել մրցաշարը';

  @override
  String get backToTournament => 'Վերադարձ դեպի մրցաշարը';

  @override
  String get noDrawBeforeSwissLimit => 'Դուք չեք կարող ոչ-ոքի առաջարկել մինչև 30-րդ քայլը շվեյցարական համակարգով մրցաշարում։';

  @override
  String get thematic => 'Թեմատիկա';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'Ձեր վարկանիշը $param-ում դեռևս վավեր չէ';
  }

  @override
  String get cannotFilterByUnstableRating => 'It is not possible to filter by rating because your rating is not stable.\nPlaying rated games will increase stability.';

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return 'Ձեր վարկանիշը $param1ում ($param2) մասնակցելու համար չափազանց բարձր է';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return 'Ձեր ամենշաբաթյա վարկանիշը $param1ում ($param2) չափազանց բարձր է';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return 'Ձեր վարկանիշը $param1ին ($param2) մասնակցելու համար բավարար չէ';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return 'Վարկանիշը ≥ $param1 $param2-ում';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return 'Վարկանիշը ≤ $param1 $param2-ում';
  }

  @override
  String mustBeInTeam(String param) {
    return 'Դուք պետք է լինեք $param ակումբի անդամ';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'Դուք $param ակումբի անդամ չեք';
  }

  @override
  String get backToGame => 'Վերադառնալ պարտիային';

  @override
  String get siteDescription => 'Անվճար օնլայն շախմատ: Խաղացեք հաճելի ինտերֆեյսով, առանց գրանցման և գովազդի: Խաղացեք համակարգչի, ընկերների կամ անծանոթների հետ:';

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 միացած թիմեր $param2';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 ստեղծած թիմ $param2';
  }

  @override
  String get startedStreaming => 'սկսել է հեռարձակումը';

  @override
  String xStartedStreaming(String param) {
    return '$param-ն ուղիղ եթերում է';
  }

  @override
  String get averageElo => 'Միջին ELO';

  @override
  String get location => 'Տեղակայումը';

  @override
  String get filterGames => 'Զտել խաղերը';

  @override
  String get reset => 'Վերսկսել';

  @override
  String get apply => 'Կիրառել';

  @override
  String get save => 'Պահպանել';

  @override
  String get leaderboard => 'Առաջատարներ';

  @override
  String get positionAsImage => 'Position as image';

  @override
  String get gameAsGIF => 'Պարտիան GIF ձևաչափով';

  @override
  String get playerNames => 'Player names';

  @override
  String get moveAnnotations => 'Move annotations';

  @override
  String get pasteTheFenStringHere => 'տեղադրել FEN տեքստը այստեղ';

  @override
  String get pasteThePgnStringHere => 'տեղադրել PGN-տողը այստեղ';

  @override
  String get orUploadPgnFile => 'Կամ վերբեռնեք PGN ֆայլը';

  @override
  String get selectImage => 'Select image';

  @override
  String get continueFromHere => 'Շարունակել այստեղից';

  @override
  String get toStudy => 'Սովորել';

  @override
  String get importGame => 'Խաղ ներմուծել';

  @override
  String get importGameExplanation => 'Տեղադրեք պարտիայի գրառումը PGN ձևաչափով, և հնարավորություն կստանաք վերախաղարկելու պարտիան, կատարելու համակարգչային վերլուծություն, շփվելու զրուցարանում և կիսվելու այդ պարտիայի հղումով։';

  @override
  String get importGameDataPrivacyWarning => 'Այս PGN ֆայլը կարող է հասանելի լինել բոլորին։ Պարտիան անհատապես ներբեռնելու համար օգտագործեք ստուդիան։';

  @override
  String get thisIsAChessCaptcha => 'Սա շախմատային CAPTCHA է';

  @override
  String get clickOnTheBoardToMakeYourMove => 'Սեղմեք դաշտին, որ անեք ձեր քայլը և ապացուցեք, որ մարդ եք:';

  @override
  String get captcha_fail => 'Խնդրում ենք լուծել շախմատային CAPTCHA-ն։';

  @override
  String get notACheckmate => 'Մատ չէ';

  @override
  String get whiteCheckmatesInOneMove => 'Սպիտակները մատ են անում մեկ քայլից';

  @override
  String get blackCheckmatesInOneMove => 'Սևերը մատ են անում մեկ քայլից';

  @override
  String get retry => 'Կրկին փորձել';

  @override
  String get reconnecting => 'Կապի միացում';

  @override
  String get noNetwork => 'Օֆլայն';

  @override
  String friendsOnlineAndPlaying(String param1, String param2) {
    return 'Friends online: $param1\nFriends playing: $param2';
  }

  @override
  String get favoriteOpponents => 'Սիրելի հակառակորդներ';

  @override
  String get follow => 'Հետևել';

  @override
  String get following => 'Հետևում եք';

  @override
  String get unfollow => 'Չհետևել';

  @override
  String followX(String param) {
    return 'Հետևել $param-ին';
  }

  @override
  String unfollowX(String param) {
    return 'Չհետևել $param-ին';
  }

  @override
  String get block => 'Արգելափակել';

  @override
  String get blocked => 'Արգելափակված է';

  @override
  String get unblock => 'Հանել արգելափակումը';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1-ը այժմ հետևում է $param2-ին';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'Ավելին';

  @override
  String get memberSince => 'Անդամ է՝ սկսած';

  @override
  String lastSeenActive(String param) {
    return 'Վերջին մուտքը $param';
  }

  @override
  String get player => 'Խաղացող';

  @override
  String get list => 'ցուցակ';

  @override
  String get graph => 'Գրաֆիկ';

  @override
  String get required => 'Պարտադիր.';

  @override
  String get openTournaments => 'Բաց մրցաշարեր';

  @override
  String get duration => 'Տևողություն';

  @override
  String get winner => 'Հաղթող';

  @override
  String get standings => 'Standings';

  @override
  String get createANewTournament => 'Ստեղծել նոր մրցաշար';

  @override
  String get tournamentCalendar => 'Մրցաշարի օրացույց';

  @override
  String get conditionOfEntry => 'Մուտքի պահանջներ՝';

  @override
  String get advancedSettings => 'Ընդլայնված կարգավորումներ';

  @override
  String get safeTournamentName => 'Ընտրեք շատ ապահով անվանում մրցաշարի համար։';

  @override
  String get inappropriateNameWarning => 'Եթե անվանումը թվա նույնիսկ փոքր-ինչ անհարիր, Ձեզ կարող են արգելափակել։';

  @override
  String get emptyTournamentName => 'Թողեք դատարկ` մրցաշարը պատահական գրոսմայստերի պատվին կոչելու համար։';

  @override
  String get makePrivateTournament => 'Մրցաշարը դարձնել փակ և մուտքը սահմանափակել գաղտնաբառով';

  @override
  String get join => 'Միանալ';

  @override
  String get withdraw => 'Չեղարկել';

  @override
  String get points => 'Միավորներ';

  @override
  String get wins => 'Հաղթանակներ';

  @override
  String get losses => 'Պարտություններ';

  @override
  String get startingIn => 'Starting in';

  @override
  String standByX(String param) {
    return 'Խնդրում ենք սպասել $param, տեղի է ունենում վիճակահանություն։ Պատրա՛ստ եղեք։';
  }

  @override
  String get pause => 'Դադար';

  @override
  String get resume => 'Շարունակել';

  @override
  String get stop => 'Stop';

  @override
  String get youArePlaying => 'Դուք խաղում եք։';

  @override
  String get winRate => 'Հաղթանակի տոկոս';

  @override
  String get performance => 'Արտադրողականություն';

  @override
  String get tournamentComplete => 'Մրցաշարն ավարտված է';

  @override
  String get movesPlayed => 'Խաղացած քայլեր';

  @override
  String get whiteWins => 'Սպիտակները հաղթել են';

  @override
  String get blackWins => 'Սևերը հաղթել են';

  @override
  String get drawRate => 'Ոչ-ոքիների ցուցանիշ';

  @override
  String get draws => 'Ոչ-ոքիներ';

  @override
  String get averageOpponent => 'Մրցակիցների միջին վարկանիշը';

  @override
  String get boardEditor => 'Խաղատախտակի խմբագրիչ';

  @override
  String get setTheBoard => 'Տեղադրել դիրքը';

  @override
  String get popularOpenings => 'Հանրաճանաչ սկզբնախաղեր';

  @override
  String get endgamePositions => 'Վերջնախաղային դիրքեր';

  @override
  String chess960StartPosition(String param) {
    return 'Շախմատ 960-ի սկզբնական դիրք՝ $param';
  }

  @override
  String get randomChess960Position => 'Random Chess960 position';

  @override
  String get startPosition => 'Սկզբնական դիրք';

  @override
  String get clearBoard => 'Մաքրել տախտակը';

  @override
  String get loadPosition => 'Բեռնել դիրք';

  @override
  String get isPrivate => 'Անձնական';

  @override
  String reportXToModerators(String param) {
    return 'Տեղեկացնել $param մոդերատորներին';
  }

  @override
  String profileCompletion(String param) {
    return 'Մասնակցային էջը լրացված է $param-ով';
  }

  @override
  String xRating(String param) {
    return '$param վարկանիշ';
  }

  @override
  String get ifNoneLeaveEmpty => 'Կամ թողնել դատարկ';

  @override
  String get profile => 'Պրոֆիլ';

  @override
  String get editProfile => 'Խմբագրել անձնագիրը';

  @override
  String get realName => 'Իրական անուն';

  @override
  String get setFlair => 'Ընտրեք Ձեր էմոջին';

  @override
  String get flair => 'Էմոջի';

  @override
  String get youCanHideFlair => 'Այս կարգավորումը թաքցնում է օգտատերերի բոլոր էմոջիներն ամբողջ կայքում։';

  @override
  String get biography => 'Կենսագրություն';

  @override
  String get countryRegion => 'Երկիր կամ տարածաշրջան';

  @override
  String get thankYou => 'Շնորհակալությո՛ւն։';

  @override
  String get socialMediaLinks => 'Հղումներ սոցցանցերին';

  @override
  String get oneUrlPerLine => 'Տողում՝ մեկ URL։';

  @override
  String get inlineNotation => 'Տողային նոտագրություն';

  @override
  String get makeAStudy => 'Պահպանելու և կիսվելու համար դիտարկեք ստուդիա ստեղծելու հնարավորությունը։';

  @override
  String get clearLocalData => 'Clear local data';

  @override
  String get previouslyOnLichessTV => 'Նախորդները Lichess TV-ով';

  @override
  String get onlinePlayers => 'Առցանց խաղացողներ';

  @override
  String get activePlayers => 'Ակտիվ խաղացողներ';

  @override
  String get bewareTheGameIsRatedButHasNoClock => 'Զգուշացում. խաղը վարկանիշային է, սակայն առանց ժամանակի';

  @override
  String get success => 'Հաջողված է';

  @override
  String get automaticallyProceedToNextGameAfterMoving => 'Հակառակորդի քայլից հետո ավտոմատ կերպով անցնել հաջորդ քայլին';

  @override
  String get autoSwitch => 'միանգամից անցնել հաջորդ խաղին';

  @override
  String get puzzles => 'Խնդիրներ';

  @override
  String get onlineBots => 'Առցանց բոտեր';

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
  String get name => 'Անուն';

  @override
  String get description => 'Նկարագրություն';

  @override
  String get descPrivate => 'Մասնավոր նկարագրություն';

  @override
  String get descPrivateHelp => 'Նկարագրություն, որը կտեսնեն միայն ակումբի անդամները։ Եթե սահմանված է, ապա փոխարինում է ակումբի բոլոր անդամների հրապարակային նկարագրությունը։';

  @override
  String get no => 'Ոչ';

  @override
  String get yes => 'այո';

  @override
  String get website => 'Կայք';

  @override
  String get mobile => 'Բջջային';

  @override
  String get help => 'Օգնություն.';

  @override
  String get createANewTopic => 'Ստեղծել նոր թեմա';

  @override
  String get topics => 'Թեմաներ';

  @override
  String get posts => 'Հաղորդագրություններ';

  @override
  String get lastPost => 'Վերջին հաղորդագրությունը';

  @override
  String get views => 'Դիտումներ';

  @override
  String get replies => 'Պատասխաններ';

  @override
  String get replyToThisTopic => 'Պատասխանել այս թեմայում';

  @override
  String get reply => 'Պատասխանել';

  @override
  String get reopen => 'Reopen';

  @override
  String get quote => 'Quote';

  @override
  String get postEdited => 'edited';

  @override
  String get message => 'Հաղորդագրություն';

  @override
  String get createTheTopic => 'Ստեղծել թեմա';

  @override
  String get reportAUser => 'Հաղորդել օգտատիրոջ մասին';

  @override
  String get user => 'Օգտատեր';

  @override
  String get reason => 'Պատճառ';

  @override
  String get cheat => 'խաբեբա';

  @override
  String get troll => 'Թրոլինգ';

  @override
  String get other => 'այլ';

  @override
  String get reportCheatBoostHelp => 'Paste the link to the game(s) and explain what is wrong about this user\'s behaviour. Don\'t just say \"they cheat\", but tell us how you came to this conclusion.';

  @override
  String get reportUsernameHelp => 'Explain why this username is offensive. Don\'t just say \"it\'s offensive/inappropriate,\" but tell us how you came to this conclusion, especially if the offense is obscure, not in English, in slang, or a historical/cultural reference.';

  @override
  String get processReportFasterInEnglish => 'We can process your report faster if you write in English.';

  @override
  String by(String param) {
    return 'ըստ $param';
  }

  @override
  String importedByX(String param) {
    return 'Ներմուծվել է $param-ի կողմից';
  }

  @override
  String get thisTopicIsNowClosed => 'Այս թեման այժմ փակ է։';

  @override
  String get blog => 'Բլոգ';

  @override
  String get notes => 'Նշումներ';

  @override
  String get typePrivateNotesHere => 'Մասնավոր նշումները մուտքագրեք այստեղ';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Գրել գաղտնի նշում այդ օգտվողի մասին';

  @override
  String get noNoteYet => 'Դեռ մի նշում չկա';

  @override
  String get invalidUsernameOrPassword => 'Սխալ օգտանուն կամ գաղտնաբառ';

  @override
  String get incorrectPassword => 'Գաղտնաբառը սխալ է';

  @override
  String get invalidAuthenticationCode => 'Վավերացման սխալ կոդը';

  @override
  String get clearField => 'Clear field';

  @override
  String get orSeparator => 'Or';

  @override
  String get logInByEmail => 'Log in by email';

  @override
  String get emailLoginInstructions => 'We will send you an email containing a link to log you in.';

  @override
  String get emailMeALink => 'Էլեկտրոնային փոստով ուղարկել ինձ  հղումը';

  @override
  String get currentPassword => 'Ընթացիկ գաղտնաբառը';

  @override
  String get newPassword => 'նոր գաղտնաբառը';

  @override
  String get newPasswordAgain => 'նոր գաղտնաբառը  (նորից)';

  @override
  String get newPasswordsDontMatch => 'Նոր գաղտնաբառերը չեն համընկնում';

  @override
  String get newPasswordStrength => 'Գաղտնաբառի բարդություն';

  @override
  String get clockInitialTime => 'Նախնական ժամանակը ժամացույցի վրա';

  @override
  String get clockIncrement => 'Ժամանակի հավելում';

  @override
  String get privacy => 'Գաղտնիություն';

  @override
  String get privacyPolicy => 'Գաղտնիության քաղաքականություն';

  @override
  String get letOtherPlayersFollowYou => 'Թույլ տալ ուրիշ խաղացողներին ձեզ հետևել';

  @override
  String get letOtherPlayersChallengeYou => 'Թույլ տալ ուրիշ խաղացողներին ձեզ մարտահրավեր նետել';

  @override
  String get letOtherPlayersInviteYouToStudy => 'Թույլ տալ ուրիշ խաղացողներին ձեզ հրավիրել ստուդիա';

  @override
  String get sound => 'Ձայն';

  @override
  String get none => 'Ոչ մեկը';

  @override
  String get fast => 'Արագ';

  @override
  String get normal => 'Նորմալ';

  @override
  String get slow => 'Դանդաղ';

  @override
  String get insideTheBoard => 'Խաղատախտակի ներսում';

  @override
  String get outsideTheBoard => 'Խաղատախտակից դուրս';

  @override
  String get allSquaresOfTheBoard => 'Խաղատախտակի բոլոր դաշտերը';

  @override
  String get onSlowGames => 'Դանդաղ խաղերում';

  @override
  String get always => 'Միշտ';

  @override
  String get never => 'Երբեք';

  @override
  String get defeatOnly => 'Defeat only';

  @override
  String get drawAndDefeat => 'Draw and defeat';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 որոշել է մասնակցել $param2-ին';
  }

  @override
  String get victory => 'Հաղթանակ';

  @override
  String get defeat => 'Պարտություն';

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1-ն ընդդեմ $param2-ի $param3-ում';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1-ն ընդդեմ $param2-ի $param3-ում';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1-ն ընդդեմ $param2-ի $param3-ում';
  }

  @override
  String get timeline => 'Ժամանակացույց';

  @override
  String get starting => 'Սկիզբը՝';

  @override
  String get allInformationIsPublicAndOptional => 'Այստեղ նշվող բոլոր տեղեկությունները հասանելի են լինելու բոլորին, ավելացրեք դրանք սեփական ցանկությամբ։';

  @override
  String get biographyDescription => 'Պատմեք Ձեր մասին. ինչն եք սիրում շախմատում, որոնք են Ձեր սիրելի սկզբնախաղերը, պարտիաները, շախմատիստները…';

  @override
  String get listBlockedPlayers => 'Այն խաղացողների ցանկը, որոնց Դուք արգելափակել եք';

  @override
  String get human => 'Մարդ';

  @override
  String get computer => 'Համակարգիչ';

  @override
  String get side => 'Կողմ';

  @override
  String get clock => 'Ժամացույց';

  @override
  String get opponent => 'Մրցակից';

  @override
  String get learnMenu => 'Ուսուցում';

  @override
  String get studyMenu => 'Ստուդիա';

  @override
  String get practice => 'Փորձ';

  @override
  String get community => 'Համայնք';

  @override
  String get tools => 'Գործիքներ';

  @override
  String get increment => 'Ավելացում';

  @override
  String get error_unknown => 'Սխալ արժեք';

  @override
  String get error_required => 'Այս դաշտը պարտադիր է';

  @override
  String get error_email => 'Էլ. փոստի այս հասցեն սխալ է:';

  @override
  String get error_email_acceptable => 'Այս էլ. փոստի հասցեն վավեր չէ։ Ստուգեք այն և նորից փորձեք:';

  @override
  String get error_email_unique => 'Էլ. փոստի հասցեն անվավեր է կամ արդեն զբաղված է';

  @override
  String get error_email_different => 'Սա առանց այդ էլ Ձեր էլ. փոստի հասցեն է';

  @override
  String error_minLength(String param) {
    return 'Տեքստի նվազագույն երկարությունը — $param';
  }

  @override
  String error_maxLength(String param) {
    return 'Տեքստի առավելագույն երկարությունը — $param';
  }

  @override
  String error_min(String param) {
    return 'Արժեքը պետք է լինի մեծ կամ հավասար $param';
  }

  @override
  String error_max(String param) {
    return 'Արժեքը պետք է լինի փոքր կամ հավասար $param';
  }

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'Եթե գործակիցը ± $param';
  }

  @override
  String get ifRegistered => 'Եթե գրանցված է';

  @override
  String get onlyExistingConversations => 'Միայն գոյություն ունեցող քննարկումները';

  @override
  String get onlyFriends => 'Միայն ընկերները';

  @override
  String get menu => 'Մենյու';

  @override
  String get castling => 'Փոխատեղում';

  @override
  String get whiteCastlingKingside => 'Սպիտակները O-O';

  @override
  String get blackCastlingKingside => 'Սևերը O-O';

  @override
  String tpTimeSpentPlaying(String param) {
    return 'Ընդհանուր խաղաժամանակ` $param';
  }

  @override
  String get watchGames => 'Դիտել խաղեր';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'Ժամանակը TV-ում՝ $param';
  }

  @override
  String get watch => 'Դիտում';

  @override
  String get videoLibrary => 'Տեսադարան';

  @override
  String get streamersMenu => 'Հեռարձակողներ';

  @override
  String get mobileApp => 'Բջջային հավելված';

  @override
  String get webmasters => 'Վեբմաստեր';

  @override
  String get about => 'Մեր մասին';

  @override
  String aboutX(String param) {
    return '$param-ի մասին';
  }

  @override
  String xIsAFreeYLibreOpenSourceChessServer(String param1, String param2) {
    return '$param1-ը անվճար ($param2) շախմատային սերվեր է՝ բաց ընթացիկ կոդով, առանց գովազդի։';
  }

  @override
  String get really => 'հե՛նց այդպես';

  @override
  String get lichessUpdates => 'Lichess feed';

  @override
  String get contribute => 'Աջակցել զարգացմանը';

  @override
  String get changelog => 'Changelog';

  @override
  String get termsOfService => 'Ծառայությունների մատուցման պայմաններ';

  @override
  String get titleVerification => 'Title verification';

  @override
  String get sourceCode => 'Ընթացիկ կոդ';

  @override
  String get blockAds => 'Block ads';

  @override
  String get simultaneousExhibitions => 'Միաժամանակյա խաղաշար';

  @override
  String get host => 'Խաղաշարն անցկացնողը';

  @override
  String hostColorX(String param) {
    return 'Խաղաշար անցկացնողի գույնը` $param';
  }

  @override
  String get yourPendingSimuls => 'Ձեր առաջիկա խաղաշարերը';

  @override
  String get createdSimuls => 'Վերջերս ստեղծված խաղաշարեր';

  @override
  String get hostANewSimul => 'Ստեղծել նոր խաղաշար';

  @override
  String get signUpToHostOrJoinASimul => 'Գրանցվեք՝ խաղաշար կազմակերպելու կամ դրան միանալու համար';

  @override
  String get noSimulFound => 'Խաղաշարը չի գտնվել';

  @override
  String get noSimulExplanation => 'Այդ միաժամանակյա խաղաշարը գոյություն չունի։';

  @override
  String get returnToSimulHomepage => 'Վերադառնալ խաղաշարերի էջ';

  @override
  String get aboutSimul => 'Խաղաշարերը ենթադրում են մեկ խաղացողի մենամարտը միաժամանակ մի քանի խաղացողի հետ։';

  @override
  String get aboutSimulImage => 'Ընդհանուր 50 պարտիայից Ֆիշերը հաղթել է 47-ում, ոչ-ոքի արել 2-ում և պարտվել 1-ում։';

  @override
  String get aboutSimulRealLife => 'Գաղափարը կրկնում է կենդանի շախմատում ընդունված հայեցակարգը, երբ խաղաշար անցկացնողը տեղաշարժվում է սեղանից սեղան` մեկ քայլ կատարելու համար։';

  @override
  String get aboutSimulRules => 'Երբ սկսվում է միաժամանակյա խաղաշարը, յուրաքանչյուր խաղացող սկսում է պարտիան խաղաշարն անցկացնողի հետ, որը խաղում է սպիտակներով։ Խաղաշարն ավարտվում է, երբ խաղացվում են բոլոր պարտիաները։';

  @override
  String get aboutSimulSettings => 'Միաժամանակյա խաղաշարերը չեն ենթադրում վարկանիշային պարտիաներ։ Վերախաղարկումները, քայլերի չեղարկումները և ժամանակի հավելումները արգելված են։';

  @override
  String get create => 'Ստեղծել';

  @override
  String get creatingASimul => 'Creating a simul lets you play against multiple opponents at the same time.';

  @override
  String get simulVariantsHint => 'Եթե ընտրեք խաղի մի քանի տարբերակ, յուրաքանչյուր խաղացող կընտրի դրանցից այն մեկը, որը կցանկանա խաղալ ձեզ հետ։';

  @override
  String get simulClockHint => 'Ֆիշերի ժամացույցի կարգավորումներ։ Որքան շատ մրցակից ունենաք, այնքան շատ ժամանակ ձեզ պետք կգա։';

  @override
  String get simulAddExtraTime => 'Պարտիաներում մտորելու համար դուք կարող եք ստանալ լրացուցիչ ժամանակ։';

  @override
  String get extraClockTimeForHost => 'Extra clock time for the host:';

  @override
  String get simulAddExtraTimePerPlayer => 'Ձեր ժամացույցի վրա ավելացրեք մեկնարկային ժամանակը յուրաքանչյուր խաղացողի համար, ով մուտք է գործել Ձեր միաժամանակյա խաղի նստաշրջան:';

  @override
  String get simulHostExtraTimePerPlayer => 'Յուրաքանչյուր խաղացողի համար նստաշրջանի ժամանակի լրացում';

  @override
  String get lichessTournaments => 'Lichess մրցաշարեր';

  @override
  String get tournamentFAQ => 'Հարցեր «Արենա» մրցաշարերի վերաբերյալ';

  @override
  String get timeBeforeTournamentStarts => 'Ժամանակ մինչև մրցաշարի սկսվելը';

  @override
  String get averageCentipawnLoss => 'Միջինը հարյուրերորդական զինվորի կորուստ';

  @override
  String get accuracy => 'Ճշտություն';

  @override
  String get keyboardShortcuts => 'Ստեղնաշարի դյուրանցումներ';

  @override
  String get keyMoveBackwardOrForward => 'քայլ հետ/առաջ';

  @override
  String get keyGoToStartOrEnd => 'գնալ սկիզբ/վերջ';

  @override
  String get keyGoToPreviousOrNextLine => 'go to previous/next line';

  @override
  String get keyCycleSelectedVariation => 'Cycle selected variation';

  @override
  String get keyShowOrHideComments => 'ցույց տալ/թաքցնել մեկնաբանությունները';

  @override
  String get keyShowOrHideCurrentVariation => 'show/hide current variation';

  @override
  String get keyEnterOrExitVariation => 'բացել/փակել տարբերակը';

  @override
  String get keyPreviousBranch => 'Նախորդ ճյուղ';

  @override
  String get keyNextBranch => 'Հաջորդ ճյուղ';

  @override
  String get toggleVariationArrows => 'Toggle variation arrows';

  @override
  String get cyclePreviousOrNextVariation => 'Cycle previous/next variation';

  @override
  String get toggleGlyphAnnotations => 'Toggle move annotations';

  @override
  String get togglePositionAnnotations => 'Toggle position annotations';

  @override
  String get toggleObservationAnnotations => 'Toggle observation annotations';

  @override
  String get variationArrowsInfo => 'Variation arrows let you navigate without using the move list.';

  @override
  String get playSelectedMove => 'play selected move';

  @override
  String get newTournament => 'Նոր մրցաշար';

  @override
  String get tournamentHomeTitle => 'Շախմատի զանազան տարբերակներով և ժամակարգերով մրցաշարեր';

  @override
  String get tournamentHomeDescription => 'Մրցաշարում խաղացե՜ք արագ շախմատ։ Ընտրեք Lichess-ի պաշտոնական մրցաշարերից ցանկացածը կամ ստեղծեք ձերը։ Գնդակ (Bullet), կայծակնային (Blitz), դասական, շախմատ-960 (Ֆիշերի շախմատ, Chess960), արքան կենտրոնում (King of the Hill), երեք շախ (Threecheck) և խաղի այլ տարբերակներ. դրանք կապահովեն ձեր շախմատային հաճույքը։';

  @override
  String get tournamentNotFound => 'Մրցաշարը չի գտնվել';

  @override
  String get tournamentDoesNotExist => 'Այդպիսի մրցաշար գոյություն չունի։';

  @override
  String get tournamentMayHaveBeenCanceled => 'Կարող է չեղարկվել այն դեպքում, եթե բոլոր խաղացողները լքել են այն մինչև մեկնարկը։';

  @override
  String get returnToTournamentsHomepage => 'Մրցաշարերի գլխավոր էջ';

  @override
  String weeklyPerfTypeRatingDistribution(String param) {
    return 'Վարկանիշերի ամենշաբաթյա բաշխում $param-ում';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'Ձեր վարկանիշը $param1-ում՝ $param2։';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'Դուք ուժեղ եք $param1 խաղացողից $param2-ում։';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 ուժեղ է $param2 խաղացողից $param3-ում։';
  }

  @override
  String betterThanPercentPlayers(String param1, String param2) {
    return 'Better than $param1 of $param2 players';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'Ձեր վարկանիշը $param-ում դեռ որոշված չէ։';
  }

  @override
  String get yourRating => 'Ձեր վարկանիշը';

  @override
  String get cumulative => 'Ընդամենը';

  @override
  String get glicko2Rating => 'Glicko-2 վարկանիշ';

  @override
  String get checkYourEmail => 'Ստուգեք ձեր էլ. փոստը';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'Ձեզ նամակ ենք ուղարկել։ Մասնակցային հաշիվն ակտիվացնելու համար սեղմեք նամակում եղած հղումը։';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'Եթե նամակը չկա, ստուգեք սպամի և այլ պանակները, որտեղ այն կարող էր հասնել:';

  @override
  String get ifYouDoNotGetTheEmail => 'If you do not get the email within 5 minutes:';

  @override
  String get checkAllEmailFolders => 'Check all junk, spam, and other folders';

  @override
  String verifyYourAddress(String param) {
    return 'Verify that $param is your email address';
  }

  @override
  String weHaveSentYouAnEmailTo(String param) {
    return 'Մենք նամակ ենք ուղարկել $param։ Կտտացրեք դրա մեջ գտնվող հղմանը՝ ձեր գաղտնաբառը վերականգնելու համար։';
  }

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return 'Գրանցվելով՝ Դուք ստանձնում եք մեր $param հետևելու պարտականությունը:';
  }

  @override
  String readAboutOur(String param) {
    return 'Ծանոթացեք մեր $param։';
  }

  @override
  String get networkLagBetweenYouAndLichess => 'Ձեր և Lichess-ի սերվերների միջև տվյալների փոխանցման հետաձգում:';

  @override
  String get timeToProcessAMoveOnLichessServer => 'Քայլի մշակման ժամանակը Lichess-ի սերվերում';

  @override
  String get downloadAnnotated => 'Ներբեռնել անոտացիաներով';

  @override
  String get downloadRaw => 'Ներբեռնել նախնական տեսքով';

  @override
  String get downloadImported => 'Ներբեռնել ներմուծվածը';

  @override
  String get downloadMyGames => 'Download my games';

  @override
  String get downloadAllGames => 'Download all games';

  @override
  String get downloadResults => 'Download results';

  @override
  String get crosstable => 'Հաշիվ';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => 'Քայլերը թերթելու համար կարելի է մկնիկի անիվը պտտել տախտակի վրա։';

  @override
  String get scrollOverComputerVariationsToPreviewThem => 'Թերթեք տարբերակները դրանք դիտելու համար:';

  @override
  String get analysisShapesHowTo => 'Խաղատախտակի վրա շրջանակներ և սլաքներ պատկերելու համար օգտագործեք Shift+մկնիկի ձախ կոճակը կամ աջ կոճակը։';

  @override
  String get primaryColorArrowsHowTo => 'Ctrl or shift = red; command, alt, or meta = blue; a key from each = yellow.';

  @override
  String get letOtherPlayersMessageYou => 'Թույլ տալ այլ խաղացողներին Ձեզ հաղորդագրություններ ուղարկել';

  @override
  String get receiveForumNotifications => 'Ստանալ ծանուցումներ ֆորումում հիշատակվելու դեպքում';

  @override
  String get shareYourInsightsData => 'Ներկայացրեք Ձեր շախմատային պատկերացումների տվյալները';

  @override
  String get withNobody => 'Ոչ մեկի հետ';

  @override
  String get withFriends => 'Ընկերների հետ';

  @override
  String get withEverybody => 'Բոլորի հետ';

  @override
  String get kidMode => 'Մանկական ռեժիմ';

  @override
  String get kidModeIsEnabled => 'Kid mode is enabled.';

  @override
  String get kidModeExplanation => 'Սա անվտանգության համար է։ Մանկական ռեժիմում անջատված են կայքի հաղորդակցության բոլոր միջոցները։ Միացրեք այս ռեժիմը ձեր երեխաների և աշակերտների համար` նրանց այլ օգտատերերից պաշտպանելու համար։';

  @override
  String inKidModeTheLichessLogoGetsIconX(String param) {
    return 'Մանկական ռեժիմում Lichess-ի պատկերանշանին ավելանում է $param տեսքով նշան, որպեսզի Դուք իմանաք, որ Ձեր երեխաներն անվտանգության մեջ են։';
  }

  @override
  String get askYourChessTeacherAboutLiftingKidMode => 'Ձեր հաշիվը կառավարվում է: Հարցրեք ձեր շախմատի ուսուցիչին երեխաների ռեժիմը հեռացնելու մասին:';

  @override
  String get enableKidMode => 'Միացնել մանկական ռեժիմը';

  @override
  String get disableKidMode => 'Անջատել մանկական ռեժիմը';

  @override
  String get security => 'Անվտանգություն';

  @override
  String activeSessionsDescription(String param1, String param2) {
    return 'This is a list of devices and applications that are logged into your account. If you notice any suspicious activity, make sure to <a href=\'$param1\'>check your recovery email address</a> and <a href=\'$param2\'>change your password</a>.';
  }

  @override
  String get sessions => 'Սեսիաներ';

  @override
  String get revokeAllSessions => 'փակել բոլոր սեսիաները';

  @override
  String get playChessEverywhere => 'Խաղացեք շախմատ ամենուր';

  @override
  String get everybodyGetsAllFeaturesForFree => 'Բոլոր հնարավորությունները բոլորի համար անվճար են';

  @override
  String get viewTheSolution => 'Դիտել լուծումը';

  @override
  String get noChallenges => 'No challenges.';

  @override
  String get browserNotificationsDenied => 'Notification popups disabled by browser setting';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1-ը ստեղծել է $param2-ը';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1-ը միացել է $param2-ին';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1-ը հավանել է $param2-ին';
  }

  @override
  String get like => 'Like';

  @override
  String get liked => 'Liked';

  @override
  String get quickPairing => 'Արագ սկիզբ';

  @override
  String get lobby => 'Սպասասրահ';

  @override
  String get anonymous => 'Անանուն';

  @override
  String yourScore(String param) {
    return 'Ձեր հաշիվը՝ $param';
  }

  @override
  String get language => 'Լեզու';

  @override
  String get allLanguages => 'All languages';

  @override
  String get background => 'Ֆոն';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Բաց';

  @override
  String get dark => 'Մուգ';

  @override
  String get picture => 'Picture';

  @override
  String get deviceTheme => 'Սարքի թեման';

  @override
  String get roundness => 'Roundness';

  @override
  String get backgroundImage => 'Background image';

  @override
  String get backgroundImageUrl => 'Հետնաշերտի պատկերի հղում`';

  @override
  String get imageOpacity => 'Image opacity';

  @override
  String get board => 'Board';

  @override
  String get size => 'Size';

  @override
  String get opacity => 'Opacity';

  @override
  String get brightness => 'Brightness';

  @override
  String get contrast => 'Contrast';

  @override
  String get hue => 'Hue';

  @override
  String get boardReset => 'Reset colours to default';

  @override
  String get pieceSet => 'Խաղաքարերի ձևավորումը';

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get embedInYourWebsite => 'Ստանալ կոդ՝ կայքում տեղադրելու համար';

  @override
  String get usernameAlreadyUsed => 'Մասնակցային այս անունն արդեն զբաղված է։ Խնդրում ենք փորձել ուրիշը';

  @override
  String get usernamePrefixInvalid => 'Մասնակցային անունը պետք է սկսվի տառով';

  @override
  String get usernameSuffixInvalid => 'Մասնակցային անունը պետք է վերջանա տառով կամ թվով։';

  @override
  String get usernameCharsInvalid => 'Մասնակցային անունը պետք է բաղկացած լինի միայն տառերից, թվերից, ընդգծումներից և գծիկներից։';

  @override
  String get usernameUnacceptable => 'Մասնակցային այս անունն արդեն զբաղված է կամ անթույլատրելի է։.';

  @override
  String get playChessInStyle => 'Շախմատային ոճով';

  @override
  String get chessBasics => 'Շախմատի հիմունքներ';

  @override
  String get coaches => 'Մարզիչներ';

  @override
  String get invalidPgn => 'Ոչ կոռեկտ PGN';

  @override
  String get invalidFen => 'Ոչ կոռեկտ PGN';

  @override
  String get custom => 'Սեփական խաղ';

  @override
  String get notifications => 'Ծանուցումներ';

  @override
  String notificationsX(String param1) {
    return 'Ծանուցումներ: $param1';
  }

  @override
  String perfRatingLabel(String param) {
    return 'Rating: $param.';
  }

  @override
  String yourRatingIsX(String param) {
    return 'Your rating is $param';
  }

  @override
  String get practiceWithComputer => 'Մարզում համակարգչի հետ';

  @override
  String anotherWasX(String param) {
    return 'Կարելի էր $param';
  }

  @override
  String bestWasX(String param) {
    return 'Ավելի լավ էր $param';
  }

  @override
  String get youBrowsedAway => 'Դուք դուրս եկաք մարզման ռեժիմից';

  @override
  String get resumePractice => 'Վերսկսել մարզումը';

  @override
  String get drawByFiftyMoves => 'Խաղն ավարտվել է ոչ-ոքի հիսուն քայլի կանոնով։';

  @override
  String get theGameIsADraw => 'Խաղն ավարտվեց ոչ-ոքի։';

  @override
  String get computerThinking => 'Համակարգիչը մտածում է...';

  @override
  String get seeBestMove => 'Դիտել լավագույն քայլը';

  @override
  String get hideBestMove => 'Թաքցնել լավագույն քայլը';

  @override
  String get getAHint => 'Օգտվել հուշումից';

  @override
  String get evaluatingYourMove => 'Ձեր քայլի գնահատականը...';

  @override
  String get whiteWinsGame => 'Սպիտակները հաղթեցին';

  @override
  String get blackWinsGame => 'Սևերն հաղթեցին';

  @override
  String get learnFromYourMistakes => 'Սովորիր սխալներից';

  @override
  String get learnFromThisMistake => 'Սովորիր այս սխալից';

  @override
  String get skipThisMove => 'Բաց թողնել այս քայլը';

  @override
  String get next => 'Հաջորդ';

  @override
  String xWasPlayed(String param) {
    return 'Խաղացվել է $param';
  }

  @override
  String get findBetterMoveForWhite => 'Սպիտակների համար գտե՛ք ավելի ուժեղ քայլ';

  @override
  String get findBetterMoveForBlack => 'Սևերի համար գտե՛ք ավելի ուժեղ քայլ';

  @override
  String get resumeLearning => 'Շարունակել սովորել';

  @override
  String get youCanDoBetter => 'Կա ավելի ուժեղ քայլ';

  @override
  String get tryAnotherMoveForWhite => 'Սպիտակների համար փորձե՛ք այլ քայլ';

  @override
  String get tryAnotherMoveForBlack => 'Սևերի համար փորձե՛ք այլ քայլ';

  @override
  String get solution => 'Լուծում';

  @override
  String get waitingForAnalysis => 'Վերլուծության ստացման սպասում';

  @override
  String get noMistakesFoundForWhite => 'Սպիտակների սխալներ չեն գտնվել';

  @override
  String get noMistakesFoundForBlack => 'Սևերի սխալներ չեն գտնվել';

  @override
  String get doneReviewingWhiteMistakes => 'Սպիտակների սխալները վերլուծված են';

  @override
  String get doneReviewingBlackMistakes => 'Սևերի սխալները վերլուծված են';

  @override
  String get doItAgain => 'Կատարել ևս մեկ անգամ';

  @override
  String get reviewWhiteMistakes => 'Վերլուծել սպիտակների սխալները';

  @override
  String get reviewBlackMistakes => 'Վերլուծել սևերի սխալները';

  @override
  String get advantage => 'Առավելություն';

  @override
  String get opening => 'Սկզբնախաղ';

  @override
  String get middlegame => 'Միջնախաղ';

  @override
  String get endgame => 'Վերջնախաղ';

  @override
  String get conditionalPremoves => 'Պայմանական նախաքայլեր';

  @override
  String get addCurrentVariation => 'Ավելացնել ընթացիկ տարբերակը';

  @override
  String get playVariationToCreateConditionalPremoves => 'Պայմանական նախաքայլերն առաջադրելու համար խաղատախտակի վրա կատարեք քայլեր';

  @override
  String get noConditionalPremoves => 'Անպայմանական նախաքայլեր';

  @override
  String playX(String param) {
    return 'Խաղացեք $param';
  }

  @override
  String challengeX(String param) {
    return 'Challenge $param';
  }

  @override
  String get showUnreadLichessMessage => 'You have received a private message from Lichess.';

  @override
  String get readTheMessage => 'Read the message';

  @override
  String get sorry => 'Ներողություն :(';

  @override
  String get weHadToTimeYouOutForAWhile => 'Մենք ստիպված ենք անջատել Ձեզ որոշ ժամանակով։';

  @override
  String get why => 'Ինչու՞';

  @override
  String get pleasantChessExperience => 'Մեր նպատակը շախմատը բոլորի համար հետաքրքիր դարձնելն է։';

  @override
  String get goodPractice => 'Դրան հասնելու համար մենք պետք է այնպես անենք, որ բոլոր խաղացողները հետևեն բարեկրթության կանոններին։';

  @override
  String get potentialProblem => 'Երբ հայտնաբերում ենք հավանական խնդիր, մենք ցուցադրում ենք այս հաղորդագրությունը։';

  @override
  String get howToAvoidThis => 'Ինչպե՞ս խուսափել սրանից';

  @override
  String get playEveryGame => 'Հասցրե՛ք ավարտին սկսված բոլոր խաղերը։';

  @override
  String get tryToWin => 'Փորձեք հաղթել (կամ գոնե ոչ-ոքի խաղալ) յուրաքանչյուր խաղ։';

  @override
  String get resignLostGames => 'Հանձնվե՛ք պարտված խաղերում (մի\' թողեք ժամանակը սպառվի)։';

  @override
  String get temporaryInconvenience => 'Մենք հայցում ենք Ձեր ներողամտությունը անհարմարության համար,';

  @override
  String get wishYouGreatGames => 'և մաղթում հաճելի հաղեր lichess.org-ում։';

  @override
  String get thankYouForReading => 'Շնորհակալություն կարդալու համար:';

  @override
  String get lifetimeScore => 'Հաշիվը ողջ ընթացքում';

  @override
  String get currentMatchScore => 'Հաշիվն ընթացիկ խաղում';

  @override
  String get agreementAssistance => 'Հաստատում եմ, որ իմ խաղերում երբեք չեմ օգտվի կողմնակի օգնությունից (շախմատային ծրագրերից, գրքերից, տվյալների բազաներից և այլ խաղացողներից)։';

  @override
  String get agreementNice => 'Հաստատում եմ, որ հարգանքով եմ վերաբերվելու այլ խաղացողներին։';

  @override
  String agreementMultipleAccounts(String param) {
    return 'Համաձայն եմ, որ չպետք է ստեղծեմ բազմաթիվ մասնակցային հաշիվներ (բացառությամբ $paramում նշված պատճառների)։';
  }

  @override
  String get searchOrStartNewDiscussion => 'Գտնել քննարկումը կամ ստեղծել նորը';

  @override
  String get edit => 'Խմբագրել';

  @override
  String get ultraBullet => 'UltraBullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Բլից';

  @override
  String get rapid => 'Արագ';

  @override
  String get classical => 'Դասական';

  @override
  String get ultraBulletDesc => 'Խելահեղորեն արագ պարտիաներ` 30 վայրկյանից պակաս';

  @override
  String get bulletDesc => 'Շատ արագ պարտիաներ` 3 րոպեից պակաս';

  @override
  String get blitzDesc => 'Արագ պարտիաներ` 3-ից 8 րոպե';

  @override
  String get rapidDesc => 'Արագ պարտիաներ` 8-ից 25 րոպե';

  @override
  String get classicalDesc => 'Դասական պարտիաներ` 25 րոպե և ավելի';

  @override
  String get correspondenceDesc => 'Նամակագրական պարտիաներ` մեկ կամ մի քանի օր քայլի համար';

  @override
  String get puzzleDesc => 'Շախմատային տակտիկայի մարզիչ';

  @override
  String get important => 'Կարևոր';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'Ձեր հարցին հնարավոր է տրվել է $param1 պատասխանը';
  }

  @override
  String get inTheFAQ => 'ՀՏՀ-ում';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return 'Օգտատիրոջ խարդախ կամ անպարկեշտ պահվածքը ծանուցելու համար $param1';
  }

  @override
  String get useTheReportForm => 'օգտագործեք հաղորդման ձևը';

  @override
  String toRequestSupport(String param1) {
    return 'Աջակցություն ստանալու համար $param1';
  }

  @override
  String get tryTheContactPage => 'դիտեք կոնտակտային տվյալները';

  @override
  String makeSureToRead(String param1) {
    return 'Մի մոռացեք կարդալ $param1';
  }

  @override
  String get theForumEtiquette => 'ֆորումի վարվելակարգը';

  @override
  String get pleaseBeNiceInTheForum => 'Please be nice in the forum.';

  @override
  String get thisTopicIsArchived => 'Այս թեման տեղափոխվել է արխիվ, և այն այլևս հնարավոր չէ մեկնաբանել։';

  @override
  String joinTheTeamXToPost(String param1) {
    return 'Մուտք գործեք $param1, այս ֆորումում գրելու համար';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 թիմ';
  }

  @override
  String get youCannotPostYetPlaySomeGames => 'Դուք առայժմ չեք կարող գրել այս ֆորումում։ Խաղացե՛ք մի քանի պարտիա։';

  @override
  String get subscribe => 'Բաժանորդագրվել';

  @override
  String get unsubscribe => 'Ապաբաժանորդագրվել';

  @override
  String mentionedYouInX(String param1) {
    return 'հիշատակել է Ձեզ «$param1»-ում։';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1-ը հիշատակել է Ձեզ  «$param2»-ում։';
  }

  @override
  String invitedYouToX(String param1) {
    return 'Հրավիրել է Ձեզ «$param1»։';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1-ը հրավիրել է Ձեզ  «$param2»։';
  }

  @override
  String get youAreNowPartOfTeam => 'Այժմ Դուք ակումբի անդամ եք։';

  @override
  String youHaveJoinedTeamX(String param1) {
    return 'Դուք ընդգրկվել եք «$param1»-ում։';
  }

  @override
  String get congratsYouWon => 'Շնորհավորո՜ւմ ենք, Դուք հաղթեցիք։';

  @override
  String gameVsX(String param1) {
    return 'Խաղ ընդդեմ $param1-ի';
  }

  @override
  String resVsX(String param1, String param2) {
    return '$param1-ն ընդդեմ $param2-ի';
  }

  @override
  String get lostAgainstTOSViolator => 'Դուք պարտվել եք նրան, ով խախտել է Lichess-ի օգտվողի համաձայնագիրը';

  @override
  String refundXpointsTimeControlY(String param1, String param2) {
    return 'Վերադարձ. $param1 $param2 վարկանիշային միավոր';
  }

  @override
  String get timeAlmostUp => 'Ժամանակը գրեթե սպառվել է';

  @override
  String get clickToRevealEmailAddress => '[Սեղմեք՝ էլեկտրոնային փոստի հասցեն բացելու համար]';

  @override
  String get download => 'Ներբեռնել';

  @override
  String get coachManager => 'Մարզիչների համար';

  @override
  String get streamerManager => 'Սթրիմերների համար';

  @override
  String get cancelTournament => 'Չեղարկել մրցաշարը';

  @override
  String get tournDescription => 'Մրցաշարի նկարագրությունը';

  @override
  String get tournDescriptionHelp => 'Անկանու՞մ եք ինչ-որ բան ասել օգտվողներին: Փորձեք լինել հակիրճ. Markdown ձևաչափով հղումները [name](https://url) մատչելի են: ';

  @override
  String get ratedFormHelp => 'Խաղերն ընթանում են վարկանիշի հաշվարկով և ազդում են խաղացողների վարկանիշի վրա';

  @override
  String get onlyMembersOfTeam => 'Միայն ակումբի անդամների համար';

  @override
  String get noRestriction => 'Առանց սահմանափակումների';

  @override
  String get minimumRatedGames => 'Նվազագույն վարկանիշային խաղեր';

  @override
  String get minimumAccountAge => 'Minimum account age';

  @override
  String get titledPlayersBypassRestriction => 'Titled players bypass this restriction.';

  @override
  String get minimumRating => 'Նվազագույն վարկանիշ';

  @override
  String get maximumWeeklyRating => 'Առավելագույն ամենշաբաթյա վարկանիշ';

  @override
  String positionInputHelp(String param) {
    return 'Տեղադրեք FEN-ի ճիշտ տողը, որպեսզի յուրաքանչյուր խաղ սկսվի տվյալ դիրքից:\nՍա աշխատում է միայն ստանդարտ խաղերի համար, բայց ոչ տարբերակների հետ:\nԴուք կարող եք օգտագործել $param՝ FEN դիրքը ստեղծելու համար, այնուհետև տեղադրեք այն այստեղ:\nԴաշտը թողեք դատարկ, որպեսզի խաղերը սկսվեն սովորական մեկնարկային դիրքից:';
  }

  @override
  String get cancelSimul => 'Չեղարկել խաղաշարը';

  @override
  String get simulHostcolor => 'Խաղաշար անցկացնողի գույնը յուրաքանչյուր պարտիայում';

  @override
  String get estimatedStart => 'Խաղաշարը սկսելու նախատեսվող ժամը';

  @override
  String simulFeatured(String param) {
    return 'Ցույց տալ $param-ում';
  }

  @override
  String simulFeaturedHelp(String param) {
    return 'Ցուցադրել խաղաշարը $param-ում։ Անջատեք մասնավոր խաղաշարերի համար։';
  }

  @override
  String get simulDescription => 'Խաղաշարի նկարագրությունը';

  @override
  String get simulDescriptionHelp => 'Ցանկանո՞ւմ եք որևէ բան պատմել մասնակիցներին։';

  @override
  String youCanFormatTextUsing(String param) {
    return 'You can format text using $param.';
  }

  @override
  String get embedsAvailable => 'Ներդնելու համար տեղադրեք պարտիայի կամ ստուդիայի URL-հասցեն։';

  @override
  String get inYourLocalTimezone => 'Ձեր ժամագոտում';

  @override
  String get tournChat => 'Մրցաշարի զրուցարան';

  @override
  String get noChat => 'Առանց զրուցարանի';

  @override
  String get onlyTeamLeaders => 'Միայն թիմի կազմակերպիչները';

  @override
  String get onlyTeamMembers => 'Միայն թիմի անդամները';

  @override
  String get moveListNavigation => 'Move list navigation';

  @override
  String get mouseTricks => 'Շարժումներ մկնիկով';

  @override
  String get toggleLocalAnalysis => 'Միացնել համակարգչային վերլուծությունը';

  @override
  String get toggleAllAnalysis => 'Փոխել համակարգչային վերլուծության բոլոր եղանակները';

  @override
  String get playComputerMove => 'Անել լավագույն համակարգչային քայլը';

  @override
  String get analysisOptions => 'Վերլուծության պարամետրերը';

  @override
  String get focusChat => 'Տեղափոխվել զրուցարանի պատուհան';

  @override
  String get showHelpDialog => 'Ցույց տալ օգնությունը';

  @override
  String get reopenYourAccount => 'Վերաբացեք Ձեր մասնակցային հաշիվը';

  @override
  String get reopenYourAccountDescription => 'If you closed your account, but have since changed your mind, you get a chance of getting your account back.';

  @override
  String get emailAssociatedToaccount => 'Այս մասնակցային հաշվին կցված էլ. փոստի հասցեն։';

  @override
  String get sentEmailWithLink => 'Ձեզ ուղարկել ենք հղումով նամակ։';

  @override
  String get tournamentEntryCode => 'Մրցաշարին մասնակցելու կոդ';

  @override
  String get hangOn => 'Սպասե՛ք';

  @override
  String gameInProgress(String param) {
    return 'Դուք խաղի մեջ եք $param-ի հետ։';
  }

  @override
  String get abortTheGame => 'Ընդհատել խաղը';

  @override
  String get resignTheGame => 'Հանձնվել';

  @override
  String get youCantStartNewGame => 'You can\'t start a new game while it\'s your turn.';

  @override
  String get since => 'Սկսած';

  @override
  String get until => 'Մինչև';

  @override
  String get lichessDbExplanation => 'Lichess-ի բոլոր խաղացողների վարկանիշային խաղեր';

  @override
  String get switchSides => 'Փոխել կողմը';

  @override
  String get closingAccountWithdrawAppeal => 'Ձեր մասնակցային հաշվի փակումը կչեղարկի Ձեր դիմումը';

  @override
  String get ourEventTips => 'Մեր խորհուրդները միջոցառումներ կազմակերպելու հարցում';

  @override
  String get instructions => 'Instructions';

  @override
  String get showMeEverything => 'Show me everything';

  @override
  String get lichessPatronInfo => 'Lichess is a charity and entirely free/libre open source software. We depend on user donations to support our operating costs, development, and content. Without our generous community, we would not be able to keep the site running. Thank you for joining us!';

  @override
  String get nothingToSeeHere => 'Nothing to see here at the moment.';

  @override
  String get stats => 'Stats';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get enableBlindMode => 'Enable blind mode';

  @override
  String get disableBlindMode => 'Disable blind mode';

  @override
  String get copyToClipboard => 'Copy to clipboard';

  @override
  String get online => 'online';

  @override
  String get offline => 'offline';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String searchInX(String param) {
    return 'Search in \"$param\"';
  }

  @override
  String thereAreNoResultsForX(String param) {
    return 'No results for \"$param\"';
  }

  @override
  String get tags => 'Tags';

  @override
  String get enPassant => 'En passant rights';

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
      other: 'Հակառակորդը լքել է խաղը։ Դուք կարող եք պահանջել հաղթանակ $count վարկյանից։',
      one: 'Հակառակորդը լքել է խաղը։ Դուք կարող եք պահանջել հաղթանակ $count վարկյանից։',
    );
    return '$_temp0';
  }

  @override
  String mateInXHalfMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Մատ $count հատ կիսաքայլից',
      one: 'Մատ $count հատ կիսաքայլից',
    );
    return '$_temp0';
  }

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Վրիպում',
      one: '$count Վրիպում',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Սխալ',
      one: '$count Սխալ',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Անճշտություն',
      one: '$count Անճշտություն',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Միացած խաղացողների թիվը՝ $count',
      one: 'Միացած խաղացողների թիվը՝ $count',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Տեսնել բոլոր $count խաղերը',
      one: 'Տեսնել բոլոր $count խաղերը',
    );
    return '$_temp0';
  }

  @override
  String ratingXOverYGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count վարկանիշ $param2 պարտիայի համար',
      one: '$count վարկանիշ $param2 պարտիայի համար',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Էջանիշեր',
      one: '$count Էջանիշեր',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count օր',
      one: '$count օր',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ժամ',
      one: '$count ժամ',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count րոպե',
      one: '$count րոպե',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Վարկանիշը թարմացվում է ամեն $count րոպե',
      one: 'Վարկանիշը թարմացվում է ամեն րոպե',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count խնդիրներ',
      one: '$count խնդիր',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Խաղեր՝ ձեր հետ',
      one: '$count Խաղեր՝ ձեր հետ',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count վարկանիշային',
      one: '$count վարկանիշային',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count հաղթանակ',
      one: '$count հաղթանակ',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count պարտություն',
      one: '$count պարտություն',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ոչ-ոքի',
      one: '$count ոչ-ոքի',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count խաղացվում են',
      one: '$count խաղացվում Է',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Տալ $count վայրկան',
      one: 'Տալ $count վայրկան',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count մրցաշարային միավոր',
      one: '$count մրցաշարային միավոր',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ուսուցում',
      one: '$count ստուդիա',
    );
    return '$_temp0';
  }

  @override
  String nbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count խաղաշար',
      one: '$count խաղաշար',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Վարկանիշային խաղերը՝ ≥ $count',
      one: 'Վարկանիշային խաղերը՝ ≥ $count',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Վարկանիշային խաղ $param2-ում ≥ $count',
      one: 'Վարկանիշային խաղ $param2-ում ≥ $count',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Դուք պետք է խաղաք ևս $count վարկանիշային խաղ $param2-ում',
      one: 'Դուք պետք է խաղաք ևս $count վարկանիշային խաղ $param2-ում',
    );
    return '$_temp0';
  }

  @override
  String needNbMoreGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Դուք պետք է խաղաք ևս $count վարկանիշային խաղ',
      one: 'Դուք պետք է խաղաք ևս $count վարկանիշային խաղ',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ներմուծված խաղեր',
      one: '$count ներմուծված խաղեր',
    );
    return '$_temp0';
  }

  @override
  String nbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ընկեր առցանց է',
      one: '$count ընկեր առցանց է',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count հետևողներ',
      one: '$count հետևողներ',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count հետևում են',
      one: '$count հետևում են',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ընթանում է $count խաղ',
      one: 'Ընթանում է $count խաղ',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Առավելագույնը՝ $count նշան։',
      one: 'Առավելագույնը՝ $count նշան։',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count արգելափակում',
      one: '$count արգելափակում',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count հաղորդագրություն ֆորումում',
      one: '$count հաղորդագրություն ֆորումում',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisWeek(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count խաղացողները $param2-ում այս շաբաթ։',
      one: '$count խաղացողը $param2-ում այս շաբաթ։',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Հասանելի՜ է $count լեզուներով',
      one: 'Հասանելի՜ է $count լեզվով',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count վայրկյան առաջին քայլի համար',
      one: '$count վայրկյան առաջին քայլի համար',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count վարկյաններ',
      one: '$count վայրկյան',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'և հիշել $count հաջորդականությունները',
      one: 'և հիշել $count հաջորդականությունը',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => 'Սկսելու համար քայլ կատարեք';

  @override
  String get stormYouPlayTheWhitePiecesInAllPuzzles => 'Դուք խաղում եք սպիտակ խաղաքարերով բոլոր խնդիրներում';

  @override
  String get stormYouPlayTheBlackPiecesInAllPuzzles => 'Դուք խաղում եք սև խաղաքարերով բոլոր խնդիրներում';

  @override
  String get stormPuzzlesSolved => 'խնդիրներ լուծվել են';

  @override
  String get stormNewDailyHighscore => 'Օրվա նո՛ր ռեկորդ';

  @override
  String get stormNewWeeklyHighscore => 'Շաբաթվա նոր ռեկորդ';

  @override
  String get stormNewMonthlyHighscore => 'Ամսվա նոր ռեկորդ';

  @override
  String get stormNewAllTimeHighscore => 'Բոլոր ժամանակների նոր ռեկորդ';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return 'Նախորդ ռեկորդը եղել է $param';
  }

  @override
  String get stormPlayAgain => 'Խաղալ նորից';

  @override
  String stormHighscoreX(String param) {
    return 'Ռեկորդ՝ $param';
  }

  @override
  String get stormScore => 'Արդյունք';

  @override
  String get stormMoves => 'Քայլ';

  @override
  String get stormAccuracy => 'Ճշգրտություն';

  @override
  String get stormCombo => 'Քոմբո';

  @override
  String get stormTime => 'Ժամանակ';

  @override
  String get stormTimePerMove => 'Ժամանակ քայլին';

  @override
  String get stormHighestSolved => 'Շատ բարդ խնդիր';

  @override
  String get stormPuzzlesPlayed => 'Խաղացված խնդիրներ';

  @override
  String get stormNewRun => 'Նոր փորձ («Բացատ» ստեղն)';

  @override
  String get stormEndRun => 'Ավարտել փորձը («Մուտք» ստեղն)';

  @override
  String get stormHighscores => 'Ռեկորդներ';

  @override
  String get stormViewBestRuns => 'Դիտել լավագույն փորձերը';

  @override
  String get stormBestRunOfDay => 'Օրվա լավագույն փորձը';

  @override
  String get stormRuns => 'Շարքեր';

  @override
  String get stormGetReady => 'Պատրաստվե՜ք';

  @override
  String get stormWaitingForMorePlayers => 'Սպասում ենք այլ խաղացողների...';

  @override
  String get stormRaceComplete => 'Մրցավազքն ավարտված է';

  @override
  String get stormSpectating => 'Դիտում';

  @override
  String get stormJoinTheRace => 'Միանալ մրցավազքին';

  @override
  String get stormStartTheRace => 'Սկսել մրցավազքը';

  @override
  String stormYourRankX(String param) {
    return 'Ձեր տեղը՝ $param';
  }

  @override
  String get stormWaitForRematch => 'Սպասում ենք ռևանշի';

  @override
  String get stormNextRace => 'Հաջորդ մրցավազքը';

  @override
  String get stormJoinRematch => 'Միանալ ռևանշին';

  @override
  String get stormWaitingToStart => 'Սպասում ենք մեկնարկին';

  @override
  String get stormCreateNewGame => 'Ստեղծել նոր խաղ';

  @override
  String get stormJoinPublicRace => 'Մասնակցել ընդհանուր մրցավազքին';

  @override
  String get stormRaceYourFriends => 'Մրցել ընկերների հետ';

  @override
  String get stormSkip => 'բաց թողնել';

  @override
  String get stormSkipHelp => 'Մրցավազքի ընթացքում Դուք կարող եք բաց թողնել մեկ քայլ.';

  @override
  String get stormSkipExplanation => 'Բաց թողնել այս քայլը՝ շարքը պահպանելու համար։ Մրցավազքի ընթացքում կարելի է օգտագործել միայն մեկ անգամ։';

  @override
  String get stormFailedPuzzles => 'Չլուծված խնդիրներ';

  @override
  String get stormSlowPuzzles => 'Երկար լուծելի խնդիրներ';

  @override
  String get stormSkippedPuzzle => 'Բաց թողնված խնդիր';

  @override
  String get stormThisWeek => 'Այս շաբաթ';

  @override
  String get stormThisMonth => 'Այս ամիս';

  @override
  String get stormAllTime => 'Ամբողջ ընթացքում';

  @override
  String get stormClickToReload => 'Հպեք՝ վերագործարկելու համար';

  @override
  String get stormThisRunHasExpired => 'Այս շարքի ժամանակը սպառվե՛լ է:';

  @override
  String get stormThisRunWasOpenedInAnotherTab => 'Այս շարքը բացվել է մեկ ա՛յլ ներդիրում:';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count փորձ',
      one: '1 փորձ',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Խաղացվել է $count շարք $param2-ում',
      one: 'Խաղացվել է մեկ շարք $param2-ում',
    );
    return '$_temp0';
  }

  @override
  String get streamerLichessStreamers => 'Lichess-ի հեռարձակողներ';

  @override
  String get studyPrivate => 'Անձնական';

  @override
  String get studyMyStudies => 'Իմ ստուդիաները';

  @override
  String get studyStudiesIContributeTo => 'Իմ մասնակցությամբ ստուդիաները';

  @override
  String get studyMyPublicStudies => 'Իմ հանրային ստուդիաները';

  @override
  String get studyMyPrivateStudies => 'Իմ անձնական ստուդիաները';

  @override
  String get studyMyFavoriteStudies => 'Իմ սիրելի ստուդիաները';

  @override
  String get studyWhatAreStudies => 'Ի՞նչ են «ստուդիաները»';

  @override
  String get studyAllStudies => 'Բոլոր ստուդիաները';

  @override
  String studyStudiesCreatedByX(String param) {
    return '$param-ի ստեղծած ստուդիաները';
  }

  @override
  String get studyNoneYet => 'Առայժմ ոչինչ։';

  @override
  String get studyHot => 'Ամենաակտիվները';

  @override
  String get studyDateAddedNewest => 'Վերջերս ավելացվածները';

  @override
  String get studyDateAddedOldest => 'Վաղուց ավելացվածները';

  @override
  String get studyRecentlyUpdated => 'Վերջերս թարմացվածները';

  @override
  String get studyMostPopular => 'Ամենահայտնիները';

  @override
  String get studyAlphabetical => 'Այբբենական կարգով';

  @override
  String get studyRelevant => 'Relevant';

  @override
  String get studyAddNewChapter => 'Ավելացնել նոր գլուխ';

  @override
  String get studyAddMembers => 'Ավելացնել մասնակիցների';

  @override
  String get studyInviteToTheStudy => 'Հրավիրել ստուդիա';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'Հրավիրեք միայն այն մասնակիցներին, որոնց ճանաչում եք, և որոնք ակտիվորեն ցանկանում են միանալ այս ստուդիային։';

  @override
  String get studySearchByUsername => 'Որոնում ըստ մասնակցային անվան';

  @override
  String get studySpectator => 'Հանդիսատես';

  @override
  String get studyContributor => 'Խմբագիր';

  @override
  String get studyRemove => 'Remove';

  @override
  String get studyLeaveTheStudy => 'Լքել ստուդիան';

  @override
  String get studyYouAreNowAContributor => 'Այժմ Դուք խմբագիր եք';

  @override
  String get studyYouAreNowASpectator => 'Այժմ Դուք հանդիսական եք';

  @override
  String get studyPgnTags => 'PGN-ի թեգերը';

  @override
  String get studyLike => 'Հավանել';

  @override
  String get studyNewTag => 'Նոր թեգ';

  @override
  String get studyCommentThisPosition => 'Մեկնաբանել այս դիրքը';

  @override
  String get studyCommentThisMove => 'Մեկնաբանել այս քայլը';

  @override
  String get studyAnnotateWithGlyphs => 'Ավելացնել սիմվոլներով անոտացիա';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => 'Վերլուծության համար գլուխը չափազանց կարճ է։';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'Միայն ստուդիայի խմբագիրները կարող են խնդրել համակարգչային վերլուծություն։';

  @override
  String get studyMakeSureTheChapterIsComplete => 'Համոզվեք, որ գլուխն ավարտված է։ Համակարգչային վերլուծություն կարող եք խնդրել միայն մեկ անգամ։';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'Բոլոր սինքրոնիզացված մասնակիցները մնում են նույն դիրքում';

  @override
  String get studyShareChanges => 'Փոփոխությունները տարածել հանդիսականների շրջանում և դրանք պահպանել սերվերում';

  @override
  String get studyPlaying => 'Ակտիվ';

  @override
  String get studyShowResults => 'Results';

  @override
  String get studyShowEvalBar => 'Evaluation bars';

  @override
  String get studyNext => 'Հաջորդը';

  @override
  String get studyShareAndExport => 'Տարածել & և արտահանել';

  @override
  String get studyCloneStudy => 'Կլոնավորել';

  @override
  String get studyStudyPgn => 'Ստուդիայի PGN-ն';

  @override
  String get studyChapterPgn => 'Գլխի PGN-ը';

  @override
  String get studyCopyChapterPgn => 'Պատճենել PGN-ը';

  @override
  String get studyCopyRawChapterPgn => 'Copy Raw PGN';

  @override
  String get studyDownloadGame => 'Ներբեռնել պարտիան';

  @override
  String get studyStudyUrl => 'Ստուդիայի հղումը';

  @override
  String get studyCurrentChapterUrl => 'Այս գլխի հղումը';

  @override
  String get studyPasteToEmbedChapterInForumOrBlog => 'You can paste this in the forum or your Lichess blog to embed the chapter.';

  @override
  String get studyStartAtInitialPosition => 'Բացել սկզբնական դիրքում';

  @override
  String studyStartAtX(String param) {
    return 'Սկսել $param-ից';
  }

  @override
  String get studyEmbedInYourWebsite => 'Ներդնել սեփական կայքում կամ բլոգում';

  @override
  String get studyReadMoreAboutEmbedding => 'Մանրամասն կայքում ներդնելու մասին';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'Կայքում կարելի է ներդնել միայն հրապարակային ստուդիաները։';

  @override
  String get studyOpen => 'Բացել';

  @override
  String studyXBroughtToYouByY(String param1, String param2) {
    return '$param1-ը $param2-ից';
  }

  @override
  String get studyStudyNotFound => 'Ստուդիան չի գտնվել';

  @override
  String get studyEditChapter => 'Խմբագրել գլուխը';

  @override
  String get studyNewChapter => 'Նոր գլուխ';

  @override
  String studyImportFromChapterX(String param) {
    return 'Ներդնել $param-ից';
  }

  @override
  String get studyOrientation => 'Կողմնորոշում';

  @override
  String get studyAnalysisMode => 'Վերլուծության ռեժիմ';

  @override
  String get studyPinnedChapterComment => 'Գլխի ամրակցված մեկնաբանություն';

  @override
  String get studySaveChapter => 'Պահպանել գլուխը';

  @override
  String get studyClearAnnotations => 'Հեռացնել անոտացիան';

  @override
  String get studyClearVariations => 'Հեռացնել տարբերակները';

  @override
  String get studyDeleteChapter => 'Հեռացնել գլուխը';

  @override
  String get studyDeleteThisChapter => 'Հեռացնե՞լ գլուխը։ Վերականգնել հնարավոր չի լինի։';

  @override
  String get studyClearAllCommentsInThisChapter => 'Մաքրե՞լ այս գլխի բոլոր մեկնաբանություններն ու նշումները';

  @override
  String get studyRightUnderTheBoard => 'Անմիջապես տախտակի տակ';

  @override
  String get studyNoPinnedComment => 'Ոչ';

  @override
  String get studyNormalAnalysis => 'Սովորական վերլուծություն';

  @override
  String get studyHideNextMoves => 'Թաքցնել հետագա քայլերը';

  @override
  String get studyInteractiveLesson => 'Ինտերակտիվ դասընթաց';

  @override
  String studyChapterX(String param) {
    return 'Գլուխ $param';
  }

  @override
  String get studyEmpty => 'Դատարկ է';

  @override
  String get studyStartFromInitialPosition => 'Սկսել նախնական դիրքից';

  @override
  String get studyEditor => 'Խմբագիր';

  @override
  String get studyStartFromCustomPosition => 'Սկսել սեփական դիրքից';

  @override
  String get studyLoadAGameByUrl => 'Բեռնել պարտիան ըստ URL-ի';

  @override
  String get studyLoadAPositionFromFen => 'Բեռնել դիրքը FEN-ով';

  @override
  String get studyLoadAGameFromPgn => 'Բեռնել դիրքն ըստ PGN-ի';

  @override
  String get studyAutomatic => 'Ինքնաբերաբար';

  @override
  String get studyUrlOfTheGame => 'Պարտիայի URL-ը, մեկ տողով';

  @override
  String get studyCreateChapter => 'Ստեղծել գլուխը';

  @override
  String get studyCreateStudy => 'Ստեղծել ստուդիա';

  @override
  String get studyEditStudy => 'Խմբագրել ստուդիան';

  @override
  String get studyVisibility => 'Հասանելի է դիտման համար';

  @override
  String get studyPublic => 'Հրապարակային';

  @override
  String get studyUnlisted => 'Հղումով';

  @override
  String get studyInviteOnly => 'Միայն հրավերով';

  @override
  String get studyAllowCloning => 'Թույլատրել պատճենումը';

  @override
  String get studyNobody => 'Ոչ ոք';

  @override
  String get studyOnlyMe => 'Միայն ես';

  @override
  String get studyContributors => 'Համահեղինակներ';

  @override
  String get studyMembers => 'Անդամները';

  @override
  String get studyEveryone => 'Բոլորը';

  @override
  String get studyEnableSync => 'Միացնել սինքրոնացումը';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'Այո. բոլորի համար դնել միևնույն դիրքը';

  @override
  String get studyNoLetPeopleBrowseFreely => 'Ոչ. թույլատրել մասնակիցներին ազատ ուսումնասիրել բոլոր դիրքերը';

  @override
  String get studyPinnedStudyComment => 'Ստուդիայի ամրակցված մեկնաբանություն';

  @override
  String get studyStart => 'Սկսել';

  @override
  String get studyClearChat => 'Մաքրել զրուցարանը';

  @override
  String get studyDeleteTheStudyChatHistory => 'Հեռացնե՞լ ստուդիայի զրուցարանը։ Վերականգնել հնարավոր չի լինի։';

  @override
  String get studyDeleteStudy => 'Հեռացնել ստուդիան';

  @override
  String studyConfirmDeleteStudy(String param) {
    return 'Հեռացնե՞լ ամբողջ ստուդիան։ Հեռացումն անդառնալի կլինի։ Հաստատելու համար մուտքագրեք ստուդիայի անվանումը՝ $param';
  }

  @override
  String get studyWhereDoYouWantToStudyThat => 'Որտե՞ղ եք ցանկանում ստեղծել ստուդիան։';

  @override
  String get studyGoodMove => 'Լավ քայլ է';

  @override
  String get studyBrilliantMove => 'Գերազանց քայլ է';

  @override
  String get studyInterestingMove => 'Հետաքրքիր քայլ է';

  @override
  String get studyDubiousMove => 'Կասկածելի քայլ';

  @override
  String get studyOnlyMove => 'Միակ քայլ';

  @override
  String get studyZugzwang => 'Ցուգցվանգ';

  @override
  String get studyEqualPosition => 'Հավասար դիրք';

  @override
  String get studyUnclearPosition => 'Անորոշ դիրք';

  @override
  String get studyWhiteIsSlightlyBetter => 'Սպիտակները մի քիչ լավ են';

  @override
  String get studyBlackIsSlightlyBetter => 'Սևերը մի քիչ լավ են';

  @override
  String get studyWhiteIsBetter => 'Սպիտակները լավ են';

  @override
  String get studyBlackIsBetter => 'Սևերը լավ են';

  @override
  String get studyWhiteIsWinning => 'Սպիտակները հաղթում են';

  @override
  String get studyBlackIsWinning => 'Սևերը հաղթում են';

  @override
  String get studyNovelty => 'Նորույթ';

  @override
  String get studyDevelopment => 'Զարգացում';

  @override
  String get studyInitiative => 'Նախաձեռնություն';

  @override
  String get studyAttack => 'Գրոհ';

  @override
  String get studyCounterplay => 'Հակախաղ';

  @override
  String get studyTimeTrouble => 'Ցայտնոտ';

  @override
  String get studyWithCompensation => 'Փոխհատուցմամբ';

  @override
  String get studyWithTheIdea => 'Մտահղացմամբ';

  @override
  String get studyNextChapter => 'Հաջորդ գլուխը';

  @override
  String get studyPrevChapter => 'Նախորդ գլուխը';

  @override
  String get studyStudyActions => 'Գործողությունները ստուդիայում';

  @override
  String get studyTopics => 'Թեմաներ';

  @override
  String get studyMyTopics => 'Իմ թեմաները';

  @override
  String get studyPopularTopics => 'Շատ դիտվող թեմաներ';

  @override
  String get studyManageTopics => 'Թեմաների կառավարում';

  @override
  String get studyBack => 'Հետ';

  @override
  String get studyPlayAgain => 'Կրկին խաղալ';

  @override
  String get studyWhatWouldYouPlay => 'Ինչպե՞ս կխաղայիք այս դիրքում';

  @override
  String get studyYouCompletedThisLesson => 'Շնորհավորո՜ւմ ենք։ Դուք ավարեցիք այս դասը։';

  @override
  String studyPerPage(String param) {
    return '$param per page';
  }

  @override
  String get studyGetTheTour => 'Need help? Get the tour!';

  @override
  String get studyWelcomeToLichessStudyTitle => 'Welcome to Lichess Study!';

  @override
  String get studyWelcomeToLichessStudyText => 'This is a shared analysis board.<br><br>Use it to analyse and annotate games,<br>to discuss positions with friends,<br>and of course for chess lessons!<br><br>It\'s a powerful tool. Let\'s take some time to see how it works.';

  @override
  String get studySharedAndSaveTitle => 'Shared and saved';

  @override
  String get studySharedAndSavedText => 'Other members can see your moves in real time!<br>Plus, everything is saved forever.';

  @override
  String get studyStudyMembersTitle => 'Study members';

  @override
  String studyStudyMembersText(String param1, String param2) {
    return '$param1 Spectators can view the study and talk in the chat.<br><br>$param2 Contributors can make moves and update the study.';
  }

  @override
  String studyAddMembersText(String param) {
    return 'Select $param.<br>Then decide who will be allowed to contribute.';
  }

  @override
  String get studyStudyChaptersTitle => 'Study chapters';

  @override
  String get studyStudyChaptersText => 'A study can contain several chapters.<br>Each chapter has a distinct initial position and move tree.';

  @override
  String get studyCommentPositionTitle => 'Comment on a position';

  @override
  String studyCommentPositionText(String param) {
    return 'Click the $param button, or right-click on the move list.<br>Comments are shared and saved.';
  }

  @override
  String get studyAnnotatePositionTitle => 'Annotate a position';

  @override
  String get studyAnnotatePositionText => 'Click the !? button, or right-click on the move list.<br>Annotation glyphs are shared and saved.';

  @override
  String get studyConclusionTitle => 'Thanks for your time';

  @override
  String get studyConclusionText => 'You can find your <a href=\'/study/mine/hot\'>previous studies</a> on your profile page.<br>There is also a <a href=\'//lichess.org/blog/V0KrLSkAAMo3hsi4/study-chess-the-lichess-way\'>blog post about studies</a>.<br>Power users might want to press \"?\" to see keyboard shortcuts.<br>Have fun!';

  @override
  String get studyCreateChapterTitle => 'Let\'s create a study chapter';

  @override
  String get studyCreateChapterText => 'A study can have several chapters.<br>Each chapter has a distinct move tree <br>and can be created in various ways.';

  @override
  String get studyFromInitialPositionTitle => 'From initial position';

  @override
  String get studyFromInitialPositionText => 'A board set up for a new game.<br>Useful for exploring openings.';

  @override
  String get studyCustomPositionTitle => 'Custom position';

  @override
  String get studyCustomPositionText => 'Set up the board your way.<br>Suited to explore endgames.';

  @override
  String get studyLoadGameFromTheWebTitle => 'Load a game from the web';

  @override
  String get studyLoadGameFromTheWebText => 'Paste a game URL<br>(like lichess.org/game/7fHIU0XI)<br>to load game moves in the chapter.';

  @override
  String get studyFromFenStringTitle => 'From a FEN string';

  @override
  String get studyFromFenStringText => 'Paste a position in FEN format<br><i>4k3/4rb2/8/7p/8/5Q2/1PP5/1K6 w</i><br>to start the chapter from a position.';

  @override
  String get studyFromPgnGameTitle => 'From a PGN game';

  @override
  String get studyFromPgnGameText => 'Paste a game in PGN format<br>to load moves, comments and variations in the chapter.';

  @override
  String get studyVariantsAreSupportedTitle => 'Studies support variants';

  @override
  String get studyVariantsAreSupportedText => 'Yes, you can study crazyhouse<br>and all lichess variants!';

  @override
  String get studyChapterConclusionText => 'Chapters are saved forever.<br>Have fun organizing your chess content!';

  @override
  String get studyDoubleDefeat => 'Double defeat';

  @override
  String get studyBlackDefeatWhiteCanNotWin => 'Black defeat, but White can\'t win';

  @override
  String get studyWhiteDefeatBlackCanNotWin => 'White defeat, but Black can\'t win';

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
      other: '$count գլուխ',
      one: '$count գլուխ',
    );
    return '$_temp0';
  }

  @override
  String studyNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count պարտիա',
      one: '$count պարտիա',
    );
    return '$_temp0';
  }

  @override
  String studyNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count մասնակից',
      one: '$count մասնակից',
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
  String get teamTeam => 'Թիմ';

  @override
  String get teamTeamUpdates => 'Team updates';

  @override
  String get teamIncorrectEntryCode => 'Մուտքի սխալ կոդ։';

  @override
  String teamBattleOfNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count թիմով մրցաշար',
      one: '$count թիմով մրցաշար',
    );
    return '$_temp0';
  }

  @override
  String teamNbLeadersPerTeam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leaders per team',
      one: 'One leader per team',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'Երկգործոն նույնականացում';

  @override
  String get tfaAuthenticationCode => 'Նույնականացման կոդ';

  @override
  String get tfaOpenTwoFactorApp => 'Open the two-factor authentication app on your device to view your authentication code and verify your identity.';

  @override
  String get timeagoJustNow => 'հենց հիմա';

  @override
  String get timeagoRightNow => 'հենց հիմա';

  @override
  String get timeagoCompleted => 'ավարտված';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count վայրկյաններ հետո',
      one: '$count վայրկյան հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count րոպեներ հետո',
      one: '$count րոպե հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ժամ հետո',
      one: '$count ժամ հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count օր հետո',
      one: '$count օր հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count շաբաթ հետո',
      one: '$count շաբաթ հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ամիս հետո',
      one: '$count ամիս հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count տարի հետո',
      one: '$count տարի հետո',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count րոպե առաջ',
      one: '$count րոպե առաջ',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ժամ առաջ',
      one: '$count ժամ առաջ',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count օր առաջ',
      one: '$count օր առաջ',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count շաբաթ առաջ',
      one: '$count շաբաթ առաջ',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ամիս առաջ',
      one: '$count ամիս առաջ',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count տարի առաջ',
      one: '$count տարի առաջ',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes remaining',
      one: '$count minute remaining',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours remaining',
      one: '$count hour remaining',
    );
    return '$_temp0';
  }

  @override
  String get ublogCommunity => 'Community';

  @override
  String ublogXBlog(String param) {
    return '$param-ի բլոգ';
  }

  @override
  String get ublogLatestBlogPosts => 'Թարմ Բլոգի գրառումներ';

  @override
  String get variantStandard => 'Standard';

  @override
  String get variantStandardTitle => 'Standard rules of chess (FIDE)';

  @override
  String get variantChess960 => 'Chess960';

  @override
  String get variantChess960Title => 'The starting position of the home rank pieces is randomised.';

  @override
  String get variantKingOfTheHill => 'King of the Hill';

  @override
  String get variantKingOfTheHillTitle => 'Bring your King to the centre to win the game.';

  @override
  String get variantThreeCheck => 'Three-Check';

  @override
  String get variantThreeCheckTitle => 'Check your opponent 3 times to win the game.';

  @override
  String get variantAntichess => 'Antichess';

  @override
  String get variantAntichessTitle => 'Lose all your pieces (or get stalemated) to win the game.';

  @override
  String get variantAtomic => 'Atomic';

  @override
  String get variantAtomicTitle => 'Nuke your opponent\'s king to win.';

  @override
  String get variantHorde => 'Horde';

  @override
  String get variantHordeTitle => 'One side has a large number of pawns, the other has a normal army.';

  @override
  String get variantRacingKings => 'Racing Kings';

  @override
  String get variantRacingKingsTitle => 'Get your king to the other side of the board to win.';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => 'Captured pieces can be dropped back on the board instead of moving a piece.';

  @override
  String get variantFromPosition => 'From Position';

  @override
  String get variantFromPositionTitle => 'Standard chess from a custom position';
}
