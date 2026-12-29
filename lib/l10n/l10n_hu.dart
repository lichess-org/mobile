// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get mobileAcceptDraw => 'Accept draw?';

  @override
  String get mobileAccount => 'Account';

  @override
  String get mobileAccountPreferences => 'Fiókbeállítások';

  @override
  String get mobileAccountPreferencesHelp => 'Ezek a beállítások a Lichess-profilodhoz tartoznak, és minden eszközön érvényesek.';

  @override
  String get mobileAddToStudy => 'Add to study';

  @override
  String get mobileAllGames => 'Összes játszma';

  @override
  String get mobileAllowTakebacksAndHints => 'Allow takebacks and hints';

  @override
  String get mobileAppLogs => 'App logs';

  @override
  String get mobileAmoledBlack => 'Amoled black';

  @override
  String get mobileAreYouSure => 'Biztos vagy benne?';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Are you sure you want to download the NNUE file ($param)?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Board position in landscape mode';

  @override
  String get mobileBoardSettings => 'Sakktábla-beállítások';

  @override
  String get mobileBronsteinDelay => 'Bronstein delay';

  @override
  String get mobileCancelTakebackOffer => 'Visszalépés kérésének visszavonása';

  @override
  String get mobileChallengeCreated => 'Kihívás elkészítve: Értesítünk amint elindul a játék.\nA kihívás a kezdőlapon található.';

  @override
  String get mobileChallengeFromPosition => 'Challenge from position';

  @override
  String get mobileChapterName => 'Chapter Name';

  @override
  String get mobileChessEngine => 'Chess engine';

  @override
  String get mobileChooseCustomBackground => 'Choose a custom background';

  @override
  String get mobileClearButton => 'Törlés';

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
  String get mobileCorrespondenceClearSavedMove => 'Mentett lépés törlése';

  @override
  String get mobileCustomizeButton => 'Testreszabás';

  @override
  String get mobileCustomizeHomeTip => 'Tipp: Hozzáadhatsz más widgetet is a főképernyőhöz, vagy eltávolíthatod azokat amikre nincs szükséged!';

  @override
  String get mobileCustomizeHomeTipDismiss => 'Bezárás';

  @override
  String get mobileDeleteAllLogsConfirmation => 'Do you want to delete all logs?';

  @override
  String get mobileDangerZone => 'Danger zone';

  @override
  String get mobileDeleteYourAccount => 'Delete your account';

  @override
  String get mobileDisplayModeCompact => 'Kompakt';

  @override
  String get mobileDisplayModeDetailed => 'Részletes';

  @override
  String get mobileDoYouAcceptChallenge => 'Do you accept the challenge?';

  @override
  String get mobileDownloadMyGames => 'Download my games';

  @override
  String get mobileFeedbackButton => 'Visszajelzés';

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
    return 'Szép napot, $param';
  }

  @override
  String get mobileGoodDayWithoutName => 'Szép napot';

  @override
  String mobileGoodEvening(String param) {
    return 'Szép estét, $param';
  }

  @override
  String get mobileGoodEveningWithoutName => 'Szép estét';

  @override
  String get mobileGoodMoveButThereIsBetter => 'Good move, but there\'s better';

  @override
  String get mobileHello => 'Hello';

  @override
  String get mobileHomeTab => 'Kezdőlap';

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
  String get mobileMustBeLoggedIn => 'Az oldal megtekintéséhez be kell jelentkezned.';

  @override
  String get mobileNbOfflinePuzzles => 'Offline puzzles';

  @override
  String get mobileNewGame => 'Új játék';

  @override
  String get mobileNextMistake => 'Next mistake';

  @override
  String get mobileNoSearchResults => 'Nincs találat.';

  @override
  String get mobileNotFollowingAnyUser => 'Jelenleg nem követsz senkit.';

  @override
  String get mobileOkButton => 'OKÉ';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'A megnyitás böngésző nem elérhető offline módban.';

  @override
  String get mobileOrImportPgnFile => 'Vagy PGN fájl importálása';

  @override
  String get mobileOverTheBoard => 'Asztali játék';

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
    return 'Játékosok \"$param\"felhasználónévvel';
  }

  @override
  String get mobilePositionLeft => 'Bal';

  @override
  String get mobilePositionRight => 'Jobb';

  @override
  String get mobilePracticeMode => 'Practice mode';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Fogott figura nagyítása';

  @override
  String get mobilePreviousPage => 'Előző';

  @override
  String get mobilePuzzleHistoryDescription => 'Review your past puzzle attempts.';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'Befejezed ezt a menetet?';

  @override
  String get mobilePuzzleStormFilterNothingToShow => 'Nincs megjeleníthető elem, változtasd meg a szűrőket!';

  @override
  String get mobilePuzzleStormNothingToShow => 'Nincs mit mutatni. Játssz \"Puzzle Storm\"-ot!';

  @override
  String get mobilePuzzleStormSubtitle => 'Oldd meg a lehető legtöbb feladványt 3 perc alatt!';

  @override
  String get mobilePuzzleThemesSubtitle => 'Oldj feladványokat kedvenc megnyitásaidból, vagy válassz egy témát!';

  @override
  String get mobilePuzzlesTab => 'Feladvány';

  @override
  String get mobileRateThisApp => 'Rate this app';

  @override
  String get mobileRecentSearches => 'Keresési előzmények';

  @override
  String get mobileRemoveBookmark => 'Könyvjelző eltávolítása';

  @override
  String get mobileSelectAStudy => 'Select a study';

  @override
  String get mobileSendMeACode => 'Send me a code';

  @override
  String get mobileServerAnalysis => 'Szerver elemzés';

  @override
  String get mobileSettingsClockPosition => 'Óra helye';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Téma előbeállítások';

  @override
  String get mobileSettingsDraggedPieceTarget => 'Fogott figura célmezőjének kijelölése';

  @override
  String get mobileSettingsDraggedTargetCircle => 'Kör';

  @override
  String get mobileSettingsDraggedTargetSquare => 'Négyzet';

  @override
  String get mobileSettingsDrawnShapeColor => 'Drawn shape color';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'This color is used for shapes drawn by hand using two fingers.';

  @override
  String get mobileSettingsHomeWidgets => 'Kezdőlap widget-ek';

  @override
  String get mobileSettingsImmersiveMode => 'Teljes képernyős mód';

  @override
  String get mobileSettingsImmersiveModeSubtitle => 'Teljes képernyő. Akkor használd, ha zavar a rendszer navigációja a képernyő szélén! A játszma- és a feladványképernyőn működik!';

  @override
  String get mobileSettingsMaterialDifferenceCapturedPieces => 'Leütött figurák';

  @override
  String get mobileSettingsPickAnImage => 'Válassz egy képet!';

  @override
  String get mobileSettingsPickAnImageBlur => 'Kép homályosítása';

  @override
  String get mobileSettingsPickAnImageHelp => 'A felhasználói háttér csak sötét módban használható. Sötétebb árnyalatú kép használata ajánlott.';

  @override
  String get mobileSettingsPickAnImageHideBoard => 'Sakktábla elrejtése';

  @override
  String get mobileSettingsPickAnImageShowBoard => 'Sakktábla megjelenítése';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Húzd oldalra több háttér megjelenítéséhez';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Koppintás vagy húzás';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Koppintás két mezőre';

  @override
  String get mobileSettingsPreferencesSaved => 'Your preferences have been saved in your Lichess account. They will be synchronized across all your devices.';

  @override
  String get mobileSettingsShapeDrawing => 'Alakzatok rajzolása';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Alakzatok rajzolása két ujjal: egyik ujjadat tartsd egy üres mezőn, a másikkal érintéssel kört, húzással nyilat rajzolhatsz a sakktáblára.';

  @override
  String get mobileSettingsShowBorder => 'Sakktábla keret megjelenítése';

  @override
  String get mobileSettingsTouchFeedback => 'Rezgés érintésre';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Az eszköz rezgést ad figurák mozgatásakor és ütésekor.';

  @override
  String get mobileShare => 'Share';

  @override
  String get mobileShareChallengeUrl => 'Share challenge URL';

  @override
  String get mobileShareGamePGN => 'PGN megosztása';

  @override
  String get mobileShareGameURL => 'Játszma URL megosztása';

  @override
  String get mobileShareLocalAnalysisPgn => 'Share local analysis PGN';

  @override
  String get mobileSharePositionAsFEN => 'Állás megosztása FEN-ként';

  @override
  String get mobileSharePuzzle => 'Feladvány megosztása';

  @override
  String get mobileShowComments => 'Megjegyzések megjelenítése';

  @override
  String get mobileShowEngineLines => 'Show engine lines';

  @override
  String get mobileShowEvaluationGauge => 'Show evaluation gauge';

  @override
  String get mobileShowResult => 'Eredmény mutatása';

  @override
  String get mobileSignInWithBrowser => 'Sign in with the browser';

  @override
  String get mobileSignInWithEmail => 'Sign in with an email';

  @override
  String get mobileSimpleDelay => 'Simple delay';

  @override
  String get mobileSmallBoard => 'Small board';

  @override
  String get mobileSomethingWentWrong => 'Hiba történt.';

  @override
  String get mobileSortFriends => 'Sort friends';

  @override
  String get mobileStopShowingThreat => 'Ne mutasd a fenyegetéseket';

  @override
  String get mobileSystemColors => 'Rendszerszínek';

  @override
  String get mobileTablebaseOffline => 'Tablebase is not available offline.';

  @override
  String get mobileTheme => 'Megjelenés';

  @override
  String get mobileToBeAnnounced => 'To be announced';

  @override
  String get mobileTooManyLoginAttempts => 'Too many attempts. Please try again later.';

  @override
  String get mobileTournamentCompleted => 'Befejezve';

  @override
  String get mobileTournamentJumpToMyPage => 'Ugrás az oldalamra';

  @override
  String mobileUnsupportedVariant(String param) {
    return 'A $param variáns nem támogatott ebben a verzióban.';
  }

  @override
  String get mobileUseSymmetricPieces => 'Use symmetric pieces';

  @override
  String get mobileViewGame => 'Játék megtekintése';

  @override
  String get mobileViewLicenses => 'View licences';

  @override
  String get mobileWaitingForOpponentToJoin => 'Várakozás az ellenfél csatlakozására...';

  @override
  String get mobileWatchTab => 'Néznivaló';

  @override
  String get mobileWeWillEmailYouCode => 'We will email you a code to sign in with.';

  @override
  String get mobileYouCannotChallengeYourself => 'You cannot challenge yourself';

  @override
  String get activityActivity => 'Aktivitás';

  @override
  String get activityHostedALiveStream => 'Élőben közvetített';

  @override
  String activityRankedInSwissTournament(String param1, String param2) {
    return 'Helyezés: $param1 / $param2';
  }

  @override
  String get activitySignedUp => 'Regisztrált a lichess.org-ra';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A lichess.org támogatója $count hónapja $param2-ként',
      one: 'A lichess.org támogatója $count hónapja $param2-ként',
    );
    return '$_temp0';
  }

  @override
  String activityPracticedNbPositions(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 állást gyakorolt',
      one: '$count $param2 állást gyakorolt',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Befejezett $count taktikai feladványt',
      one: 'Megoldott $count taktikai feladványt',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 partit játszott',
      one: '$count $param2 partit játszott',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count üzenetet írt a $param2 témába',
      one: '$count üzenetet írt a $param2 témába',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lépést tett',
      one: '$count lépést tett',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levelező játszmában',
      one: '$count levelező játszmában',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Befejezett $count levelező sakkjátszmát',
      one: 'Befejezett $count levelező sakkjátszmát',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbVariantGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Befejezett $count $param2 levelezési játszmák',
      one: 'Befejezett $count $param2 levelezési játszma',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count játékost kezdett követni',
      one: '$count játékost kezdett követni',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count új követőt szerzett',
      one: '$count új követőt szerzett',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count szimultán bemutatót rendezett',
      one: '$count szimultán bemutatót rendezett',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count szimultán bemutatón vett részt',
      one: '$count szimultán bemutatón vett részt',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count új tanulmány',
      one: '$count új tanulmányt készített',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aréna versenyen vett részt',
      one: '$count aréna versenyen vett részt',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param2, String param3, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param4 #$count. helyezés (felső $param2%) $param3 játszmából',
      one: '$param4 #$count. helyezés (felső $param2%) $param3 játszmából',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbSwissTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count svájci rendszerű versenyen vett részt',
      one: '$count svájci rendszerű versenyen vett részt',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count csapathoz csatlakozott',
      one: '$count csapathoz csatlakozott',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Aréna';

  @override
  String get arenaArenaTournaments => 'Aréna versenyek';

  @override
  String get arenaIsItRated => 'Rangsorolt?';

  @override
  String get arenaWillBeNotified => 'Értesítünk amikor a verseny elkezdődik, ezért várakozás alatt nyugodtan játszhatsz másik fülön.';

  @override
  String get arenaIsRated => 'Ez egy rangsorolt verseny, ami befolyásolja a pontszámodat.';

  @override
  String get arenaIsNotRated => 'Ez egy *nem* rangsorolt verseny, *nem* befolyásolja a pontszámodat.';

  @override
  String get arenaSomeRated => 'Egyes versenyek rangsoroltak, és befolyásolják az értékszámodat.';

  @override
  String get arenaHowAreScoresCalculated => 'Hogyan történik a pontszámítás?';

  @override
  String get arenaHowAreScoresCalculatedAnswer => 'Egy győzelem alapból 2 pont, egy döntetlen 1 pont, a vereség pedig nem ér pontot.\nHa egymás után két játszmát nyersz, beindul a pontduplázási sorozatod, amit egy láng ikon jelez.\nA sorozat akkor ér véget, ha egy partit nem nyersz meg.\nVagyis egy győzelem 4 pontot, egy döntetlen 2 pontot, és a vereség továbbra is nulla pontot ér.\n\nPéldául két győzelem után egy döntetlen, az összesen 6 pont: 2 + 2 + (2 x 1)';

  @override
  String get arenaBerserk => 'Aréna Berserk';

  @override
  String get arenaBerserkAnswer => 'Amikor valaki rákattint a Berserk gombra a játszma kezdetekor, elveszti gondolkodási ideje felét, de győzelem esetén egy extra pontot kap.\n\nNövekményes gondolkodási időknél a növekmény is eltűnik (az 1+2 kivétel, amiből 1+0 lesz).\n\nNem lehet Berserk-elni, amikor nulla a kezdő idő (0+1, 0+2).\n\nBerserk-nél az extra pont csak legalább 7 lépés megtétele után jár.';

  @override
  String get arenaHowIsTheWinnerDecided => 'Ki nyeri a versenyt?';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'Az lesz a győztes, akinek a verseny előre meghirdetett lezárásakor a legtöbb pontja van (lehet több győztes is).';

  @override
  String get arenaHowArePlayersPaired => 'How are players paired?';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'A verseny kezdetekor a játékosokat a pontszámuk alapján párosítjuk.\nAmint befejeztél egy játszmát, és visszatértél a lobbiba: azt az ellenfelet kapod, aki a legközelebb áll a pontszámodhoz. Így a lehető legkevesebbet kell várakoznod, de előfordulhat, hogy nem fogsz mindenkivel játszani.\nJátssz gyorsan, térj vissza a lobbiba további játszmákért, hogy több pontot nyerhess.';

  @override
  String get arenaHowDoesItEnd => 'Mikor ér véget?';

  @override
  String get arenaHowDoesItEndAnswer => 'A versenynek van egy visszaszámláló órája. Amikor eléri a nullát, a rangsorolás megáll, és győztest hirdetünk. A folyamatban levő játszmákat be kell fejezni, de azok már nem számítanak bele a versenybe.';

  @override
  String get arenaOtherRules => 'Egyéb fontos szabályok';

  @override
  String get arenaThereIsACountdown => 'Az első lépést bizonyos időn belül meg kell tenned. Ha ez idő alatt nem lépsz, a játszmát automatikusan az ellenfeled nyeri.';

  @override
  String get arenaThisIsPrivate => 'Ez egy privát verseny';

  @override
  String arenaShareUrl(String param) {
    return 'Ezt az URL-t oszd meg azokkal, akiket meg akarsz hívni: $param';
  }

  @override
  String arenaDrawStreakStandard(String param) {
    return 'Döntetlen sorozat: Ha egy játékos egymás után több döntetlent játszik, csak az elsőért jár pont, illetve amelyben legalább $param lépés volt. Ezt a sorozatot csak nyeréssel lehet megszakítani, vereséggel vagy döntetlennel nem.';
  }

  @override
  String get arenaDrawStreakVariants => 'A pontot érő döntetlen játszmák minimum lépésszáma variánsonként változhat. A táblázatban láthatóak a határértékek.';

  @override
  String get arenaVariant => 'Variáns';

  @override
  String get arenaMinimumGameLength => 'Minimális lépésszám';

  @override
  String get arenaHistory => 'Aréna napló';

  @override
  String get arenaNewTeamBattle => 'Új csapatverseny';

  @override
  String get arenaStartDate => 'Start date';

  @override
  String get arenaEntryConditions => 'Entry conditions';

  @override
  String get arenaCustomStartDate => 'Kezdés időpontja';

  @override
  String get arenaCustomStartDateHelp => 'Saját időzóna szerint. Ez felülírja a \"Hátralévő idő a verseny kezdetéig\" beállítást';

  @override
  String get arenaAllowBerserk => 'Berserk engedélyezése';

  @override
  String get arenaAllowBerserkHelp => 'A játékosok felezhetik játékidejüket, hogy szerezhessenek egy extra versenypontot';

  @override
  String get arenaAllowChatHelp => 'Chatszoba engedélyezése a játékosoknak';

  @override
  String get arenaArenaStreaks => 'Aréna sorozatok';

  @override
  String get arenaArenaStreaksHelp => 'A második nyert játszmát követően minden nyert játszma 4 pontot ér 2 helyett.';

  @override
  String get arenaNoBerserkAllowed => 'Berserk nem engedélyezett';

  @override
  String get arenaNoArenaStreaks => 'Nincsenek aréna sorozatok';

  @override
  String get arenaAveragePerformance => 'Átlagos teljesítmény';

  @override
  String get arenaAverageScore => 'Átlagos pontszám';

  @override
  String get arenaMyTournaments => 'Versenyeim';

  @override
  String get arenaEditTournament => 'Verseny megtervezése';

  @override
  String get arenaEditTeamBattle => 'Csapatverseny módosítása';

  @override
  String get arenaDefenderLabel => 'Defender:';

  @override
  String get arenaPickYourTeam => 'Válaszd ki a csapatodat';

  @override
  String get arenaWhichTeamWillYouRepresentInThisBattle => 'Melyik csapatot fogod képviselni ebben a versenyben?';

  @override
  String get arenaYouMustJoinOneOfTheseTeamsToParticipate => 'A részvételhez csatlakoznod kell az egyik csapathoz!';

  @override
  String get arenaCreated => 'Létrehozva';

  @override
  String get arenaRecentlyPlayed => 'Nemrég játszott';

  @override
  String get arenaBestResults => 'Legjobb eredmények';

  @override
  String get arenaTournamentStats => 'Verseny statisztikák';

  @override
  String get arenaRankAverageHelp => 'Your rank average represents your typical finishing position, relative to the total number of players in each tournament.\nThis is a measure of your tournament placement, not your general rating.\n\nFor example, a rank average of 3% means you typically finish in the top 3% (such as 30th place out of 1,000 players).';

  @override
  String get arenaMedians => 'medián';

  @override
  String arenaAllAveragesAreX(String param) {
    return 'Összes átlag az oldalon $param.';
  }

  @override
  String get arenaTotal => 'Összesen';

  @override
  String get arenaPointsAvg => 'Pontok átlaga';

  @override
  String get arenaPointsSum => 'Összes pont';

  @override
  String get arenaRankAvg => 'Átlag helyezés';

  @override
  String get arenaTournamentWinners => 'Verseny győztesei';

  @override
  String get arenaTournamentShields => 'Verseny pajzsok';

  @override
  String get arenaOnlyTitled => 'Csak címmel rendelkező játékosok';

  @override
  String get arenaOnlyTitledHelp => 'A részvétel feltétele a hivatalos cím megléte';

  @override
  String get arenaTournamentPairingsAreNowClosed => 'A verseny párosításai lezárultak.';

  @override
  String get arenaBerserkRate => 'Berserk arány';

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
      other: 'Döntetlen esetén ha kevesebb a lépés mint $count, egyik játékos sem kap pontot.',
      one: 'Döntetlen esetén ha kevesebb a lépés, mint $count, egyik játékos sem kap pontot.',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mind a $count csapat megtekintése',
      one: 'Csapat megtekintése',
    );
    return '$_temp0';
  }

  @override
  String get broadcastBroadcasts => 'Versenyközvetítések';

  @override
  String get broadcastMyBroadcasts => 'Közvetítéseim';

  @override
  String get broadcastLiveBroadcasts => 'Élő közvetítések versenyekről';

  @override
  String get broadcastBroadcastCalendar => 'Közvetítés naptár';

  @override
  String get broadcastNewBroadcast => 'Új élő versenyközvetítés';

  @override
  String get broadcastSubscribedBroadcasts => 'Feliratkozások közvetítésekre';

  @override
  String get broadcastAboutBroadcasts => 'A közvetítésekről';

  @override
  String get broadcastHowToUseLichessBroadcasts => 'A Lichess-közvetítések használata.';

  @override
  String get broadcastTheNewRoundHelp => 'Új forduló: ugyanazok lesznek a tagok és a közreműködők.';

  @override
  String get broadcastAddRound => 'Forduló hozzáadása';

  @override
  String get broadcastOngoing => 'Folyamatban';

  @override
  String get broadcastUpcoming => 'Közelgő';

  @override
  String get broadcastRoundName => 'Forduló neve';

  @override
  String get broadcastTournamentName => 'Verseny neve';

  @override
  String get broadcastTournamentDescription => 'Esemény rövid leírása';

  @override
  String get broadcastFullDescription => 'Esemény teljes leírása';

  @override
  String broadcastFullDescriptionHelp(String param1, String param2) {
    return 'Opcionális a közvetítés még bővebb leírása. $param1 használható. A hossz nem lehet több, mint $param2 karakter.';
  }

  @override
  String get broadcastSourceSingleUrl => 'PGN forrás URL';

  @override
  String get broadcastSourceUrlHelp => 'URL, amit a Lichess időnként PGN frissítésekért ellenőriz. Ennek nyilvános internetcímnek kell lennie.';

  @override
  String get broadcastSourceGameIds => 'Maximum 64 Lichess játszma ID, szóközzel elválasztva.';

  @override
  String broadcastStartDateTimeZone(String param) {
    return 'Kezdés helyi idő szerint: $param';
  }

  @override
  String get broadcastStartDateHelp => 'Opcionális, ha tudod, mikor kezdődik az esemény';

  @override
  String get broadcastCurrentGameUrl => 'Jelenlegi játszma URL';

  @override
  String get broadcastDownloadAllRounds => 'Összes játszma letöltése';

  @override
  String get broadcastShareThisBroadcastByUrl => 'Share this broadcast by URL';

  @override
  String get broadcastDownloadPgn => 'Download PGN';

  @override
  String get broadcastResetRound => 'A forduló újrakezdése';

  @override
  String get broadcastDeleteRound => 'A forduló törlése';

  @override
  String get broadcastPermanentlyDeleteRound => 'Permanently delete this round and all its games?';

  @override
  String get broadcastDeleteAllGamesOfThisRound => 'Minden játék törlése ebben a fordulóban. A forrásnak aktívnak kell lennie, hogy újra létre lehessen hozni őket.';

  @override
  String get broadcastEditRoundStudy => 'Forduló tanulmányának szerkesztése';

  @override
  String get broadcastDeleteTournament => 'Verseny törlése';

  @override
  String get broadcastPermanentlyDeleteTournament => 'Permanently delete this tournament, including all rounds and games?';

  @override
  String get broadcastShowScores => 'Mutasd a játékosok pontszámait a játszmaeredmények alapján';

  @override
  String get broadcastReplacePlayerTags => 'Opcionális: játékosnevek, értékszámok és titulusok változtatása';

  @override
  String get broadcastFideFederations => 'FIDE szövetségek';

  @override
  String get broadcastTop10Rating => 'Top 10 értékszám';

  @override
  String get broadcastFidePlayers => 'FIDE játékosok';

  @override
  String get broadcastFidePlayerNotFound => 'Nem találtunk ilyen FIDE-játékost';

  @override
  String get broadcastFideProfile => 'FIDE-profil';

  @override
  String get broadcastFederation => 'Ország';

  @override
  String get broadcastAge => 'Életkor';

  @override
  String get broadcastUnrated => 'Nem értékelt';

  @override
  String get broadcastRecentTournaments => 'Legutóbbi versenyek';

  @override
  String get broadcastOpenLichess => 'Nyisd meg a Lichess-ben';

  @override
  String get broadcastTeams => 'Csapatok';

  @override
  String get broadcastBoards => 'Táblák';

  @override
  String get broadcastOverview => 'Áttekintés';

  @override
  String get broadcastSubscribeTitle => 'Iratkozz fel, hogy értesítést kapj minden forduló kezdetekor! Fiókod beállításaiban be- és kikapcsolhatod a csengő- és push-értesítéseket a közvetítésekhez.';

  @override
  String get broadcastUploadImage => 'Verseny képének feltöltése';

  @override
  String get broadcastNoBoardsYet => 'Még nincsenek táblák. A játszmák feltöltése után jelennek csak meg.';

  @override
  String get broadcastNoPlayersYet => 'No players yet. They will appear once games are uploaded.';

  @override
  String broadcastBoardsCanBeLoaded(String param) {
    return 'A táblákat feltöltheted forrásmegjelöléssel vagy a(z) $param segítségével';
  }

  @override
  String broadcastStartsAfter(String param) {
    return 'Kezdődik: $param';
  }

  @override
  String get broadcastStartVerySoon => 'Az élő közvetítés hamarosan kezdődik.';

  @override
  String get broadcastNotYetStarted => 'Az élő közvetítés még nem kezdődött el.';

  @override
  String get broadcastOfficialWebsite => 'Hivatalos weboldal';

  @override
  String get broadcastOfficialStandings => 'Hivatalos állás';

  @override
  String get broadcastRegulations => 'Regulations';

  @override
  String broadcastIframeHelp(String param) {
    return 'Több választási lehetőség itt: $param';
  }

  @override
  String get broadcastWebmastersPage => 'webmester oldal';

  @override
  String get broadcastEmbedThisBroadcast => 'Ágyazd be az élő közvetítést a weboldaladra';

  @override
  String get broadcastRatingDiff => 'Értékszám eltérés';

  @override
  String get broadcastGamesThisTournament => 'E verseny játszmái';

  @override
  String get broadcastScore => 'Pontszám';

  @override
  String get broadcastStandingsDisclaimer => 'Az állások a közvetített játékok alapján kerülnek számításra, így azok eltérhetnek a hivatalos eredményektől.';

  @override
  String get broadcastAllTeams => 'Összes csapat';

  @override
  String get broadcastTournamentFormat => 'Versenytípus';

  @override
  String get broadcastTournamentLocation => 'Verseny helye';

  @override
  String get broadcastTopPlayers => 'Top játékosok';

  @override
  String get broadcastTimezone => 'Időzóna';

  @override
  String get broadcastFideRatingCategory => 'FIDE értékszám kategória';

  @override
  String get broadcastOptionalDetails => 'Nem kötelező adatok';

  @override
  String get broadcastPastBroadcasts => 'Korábbi közvetítések';

  @override
  String get broadcastAllBroadcastsByMonth => 'Minden közvetítés megtekintése havi bontásban';

  @override
  String get broadcastBackToLiveMove => 'Vissza az aktuális lépéshez';

  @override
  String get broadcastSinceHideResults => 'Mivel elrejtetted az eredményeket, minden előnézeti tábla üres, hogy ne legyenek idő előtt nyilvánossá téve.';

  @override
  String get broadcastLiveboard => 'Élő tábla';

  @override
  String get broadcastCommunityBroadcast => 'Közösségi közvetítés';

  @override
  String broadcastCreatedAndManagedBy(String param) {
    return 'Létrehozta és felügyeli: $param.';
  }

  @override
  String get broadcastMatchPoints => 'Mérkőzés pontok';

  @override
  String get broadcastGamePoints => 'Játék pontok';

  @override
  String get broadcastMatches => 'Mérkőzések';

  @override
  String get broadcastMatchHistory => 'Mérkőzés előzmények';

  @override
  String get broadcastTeamResults => 'Csapat eredmények';

  @override
  String broadcastTermsAutomaticallyTranslated(String param) {
    return 'A következő kifejezés(ek) automatikusan fordításra kerülnek: $param.';
  }

  @override
  String broadcastRoundX(String param) {
    return '$param. forduló';
  }

  @override
  String get broadcastDefaultRoundNameHelp => 'Ha az alapértelmezett név megtartásra kerül, akkor automatikusan fordításra kerül minden más nyelvre.';

  @override
  String get broadcastOpenTournament => 'Nyílt';

  @override
  String get broadcastWomenTournament => 'Nők';

  @override
  String get broadcastMenTournament => 'Férfiak';

  @override
  String get broadcastGirlsTournament => 'Lányok';

  @override
  String get broadcastBoysTournament => 'Fiúk';

  @override
  String broadcastOpenUnderXAgeTournament(String param) {
    return 'Nyílt U$param';
  }

  @override
  String broadcastGirlsUnderXAgeTournament(String param) {
    return 'Lány U$param';
  }

  @override
  String broadcastBoysUnderXAgeTournament(String param) {
    return 'Fiú U$param';
  }

  @override
  String get broadcastQuarterfinals => 'Negyeddöntő';

  @override
  String get broadcastSemifinals => 'Elődöntő';

  @override
  String get broadcastFinals => 'Döntő';

  @override
  String get broadcastTiebreaks => 'Rövidítés';

  @override
  String broadcastGameX(String param) {
    return 'Játszma $param';
  }

  @override
  String get broadcastKnockouts => 'Kiütések';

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
      other: '$count közvetítés',
      one: '$count versenyközvetítés',
    );
    return '$_temp0';
  }

  @override
  String broadcastNbViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count néző',
      one: '$count néző',
    );
    return '$_temp0';
  }

  @override
  String challengeChallengesX(String param1) {
    return 'Kihívások: $param1';
  }

  @override
  String get challengeChallengeToPlay => 'Kihívás játszmára';

  @override
  String get challengeChallengeDeclined => 'A kihívást visszautasították.';

  @override
  String get challengeChallengeAccepted => 'Kihívás elfogadva!';

  @override
  String get challengeChallengeCanceled => 'Kihívás visszavonva.';

  @override
  String get challengeRegisterToSendChallenges => 'A kihíváshoz regisztráció szükséges.';

  @override
  String challengeYouCannotChallengeX(String param) {
    return '$param nem kihívható.';
  }

  @override
  String challengeXDoesNotAcceptChallenges(String param) {
    return '$param nem fogad kihívásokat.';
  }

  @override
  String challengeYourXRatingIsTooFarFromY(String param1, String param2) {
    return 'Túl nagy az eltérés $param2 és a te $param1 pontszámod között.';
  }

  @override
  String challengeCannotChallengeDueToProvisionalXRating(String param) {
    return 'Nem hívható ki az ideiglenes $param értékszám miatt.';
  }

  @override
  String challengeXOnlyAcceptsChallengesFromFriends(String param) {
    return '$param csak barátoktól fogad kihívást.';
  }

  @override
  String get challengeDeclineGeneric => 'Jelenleg nem fogadok kihívásokat.';

  @override
  String get challengeDeclineLater => 'Számomra ez nem a legmegfelelőbb időpont, talán majd máskor.';

  @override
  String get challengeDeclineTooFast => 'Ez az időkorlát nekem túl gyors, kérlek küldj egy új kihívást lassabb játszmára.';

  @override
  String get challengeDeclineTooSlow => 'Ez az időkorlát nekem túl lassú, kérlek küldj egy új kihívást gyorsabb játszmára.';

  @override
  String get challengeDeclineTimeControl => 'Nem fogadok el kihívásokat ezzel az időkorláttal.';

  @override
  String get challengeDeclineRated => 'Kérlek, értékszámszerző játszmára küldj kihívást.';

  @override
  String get challengeDeclineCasual => 'Kérlek, barátságos játszmára küldj kihívást.';

  @override
  String get challengeDeclineStandard => 'Jelenleg nem fogadok kihívásokat variáns játszmákra.';

  @override
  String get challengeDeclineVariant => 'Most nincs kedvem ezt a variánst játszani.';

  @override
  String get challengeDeclineNoBot => 'Nem fogadok el kihívást botoktól.';

  @override
  String get challengeDeclineOnlyBot => 'Csak botoktól fogadok el kihívást.';

  @override
  String get challengeInviteLichessUser => 'Vagy hívj meg egy Lichess -felhasználót:';

  @override
  String get coachLichessCoaches => 'Lichess edzők';

  @override
  String get coachLocation => 'Hely';

  @override
  String get coachLanguages => 'Nyelvek';

  @override
  String get coachRating => 'Értékszám';

  @override
  String get coachHourlyRate => 'Óradíj';

  @override
  String get coachAvailability => 'Rendelkezésre állás';

  @override
  String get coachAccepting => 'Fogad tanulókat';

  @override
  String get coachNotAccepting => 'Jelenleg nem fogad tanulókat';

  @override
  String get coachSendPM => 'Privát üzenet küldése';

  @override
  String get coachAboutMe => 'Rólam';

  @override
  String get coachPlayingExperience => 'Játéktapasztalat';

  @override
  String get coachTeachingExperience => 'Oktatói tapasztalat';

  @override
  String get coachOtherExperiences => 'Egyéb tapasztalat';

  @override
  String get coachBestSkills => 'Legjobb képességek';

  @override
  String get coachTeachingMethod => 'Oktatói módszertan';

  @override
  String get coachPublicStudies => 'Nyilvános tanulmányok';

  @override
  String get coachYoutubeVideos => 'YouTube videók';

  @override
  String get coachAllCountries => 'Az összes ország';

  @override
  String get coachLastLogin => 'Utolsó bejelentkezés';

  @override
  String get coachLichessRating => 'Lichess értékszám';

  @override
  String get contactContact => 'Kapcsolat';

  @override
  String get contactContactLichess => 'Lépj kapcsolatba velünk';

  @override
  String get coordinatesCoordinates => 'Koordináták';

  @override
  String get coordinatesCoordinateTraining => 'Koordináta gyakorló';

  @override
  String coordinatesAverageScoreAsWhiteX(String param) {
    return 'Átlagos pontszám világosként: $param';
  }

  @override
  String coordinatesAverageScoreAsBlackX(String param) {
    return 'Átlagos pontszám sötétként: $param';
  }

  @override
  String get coordinatesKnowingTheChessBoard => 'A sakktábla koordinátáinak ismerete nagyon fontos sakk készség:';

  @override
  String get coordinatesMostChessCourses => 'A sakk tanfolyamok és feladványok többnyire az algebrai jelölési rendszert alkalmazzák.';

  @override
  String get coordinatesTalkToYourChessFriends => 'Könnyebbé teszi a sakk társalgást a barátokkal, ha mindketten beszélik a \"sakk nyelvét\".';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => 'A játszmák hatékonyabban elemezhetőek, ha nem kell keresgetni a mezőket.';

  @override
  String get coordinatesACoordinateAppears => 'Kattints arra a mezőre, amelynek a koordinátáját látod.';

  @override
  String get coordinatesASquareIsHighlightedExplanation => 'Egy mező ki lesz jelölve a táblán és neked kell beírni a koordinátáit (pl. \"e4\").';

  @override
  String get coordinatesYouHaveThirtySeconds => '30 másodperced van helyesen megnevezni annyi mezőt amennyit csak tudsz!';

  @override
  String get coordinatesGoAsLongAsYouWant => 'Folytasd csak amíg szeretnéd, nincs időkorlát!';

  @override
  String get coordinatesShowCoordinates => 'Koordináták megjelenítése';

  @override
  String get coordinatesShowCoordsOnAllSquares => 'Koordináták minden mezőn';

  @override
  String get coordinatesShowPieces => 'Figurák megjelenítése';

  @override
  String get coordinatesStartTraining => 'Gyakorlás kezdése';

  @override
  String get coordinatesFindSquare => 'Találd meg a mezőt';

  @override
  String get coordinatesNameSquare => 'Nevezd meg a mezőt';

  @override
  String get coordinatesPracticeOnlySomeFilesAndRanks => 'Gyakorolj csak pár oszloppal & sorral';

  @override
  String get coordinatesEnterTheCoordinate => 'Enter the coordinate';

  @override
  String coordinatesPressEnterToStart(String param) {
    return 'Press $param to start';
  }

  @override
  String get learnLearnChess => 'Tanulj sakkozni';

  @override
  String get learnByPlaying => 'játszva!';

  @override
  String learnProgressX(String param) {
    return 'Haladás: $param';
  }

  @override
  String get learnResetMyProgress => 'Haladásom nullázása';

  @override
  String get learnYouWillLoseAllYourProgress => 'Az összes eddigi haladásod el fog veszni!';

  @override
  String get learnPlay => 'játssz!';

  @override
  String get learnChessPieces => 'Sakkfigurák';

  @override
  String get learnTheRook => 'A bástya';

  @override
  String get learnItMovesInStraightLines => 'Egyenes vonalban mozog';

  @override
  String get learnRookIntro => 'A bástya erős figura. Felkészültél az irányítására?';

  @override
  String get learnRookGoal => 'Kattints a bástyára\nés mozgasd a csillagokhoz!';

  @override
  String get learnGrabAllTheStars => 'Szedd fel az összes csillagot!';

  @override
  String get learnTheFewerMoves => 'Minél kevesebbszer lépsz,\nannál több pontot kapsz!';

  @override
  String get learnUseTwoRooks => 'Két bástyával\ngyorsabban végzel!';

  @override
  String get learnRookComplete => 'Gratulálunk! Sikeresen elsajátítottad a bástya mozgását.';

  @override
  String get learnTheBishop => 'A futó';

  @override
  String get learnItMovesDiagonally => 'Átlósan mozog';

  @override
  String get learnBishopIntro => 'Most pedig megtanuljuk hogyan kell lépni a futóval!';

  @override
  String get learnYouNeedBothBishops => 'Az egyik futó világos mezőkön halad,\na másik futó pedig sötét mezőkön.\nMindkettőre szükséged van!';

  @override
  String get learnBishopComplete => 'Gratulálunk! Most már tudod irányítani a futót.';

  @override
  String get learnTheQueen => 'A vezér';

  @override
  String get learnQueenCombinesRookAndBishop => 'Vezér = bástya + futó';

  @override
  String get learnQueenIntro => 'Színre lép a legerősebb sakkfigura. Őméltósága a vezér!';

  @override
  String get learnQueenComplete => 'Gratulálunk! Kiismerted a vezér rejtelmeit.';

  @override
  String get learnTheKing => 'A király';

  @override
  String get learnTheMostImportantPiece => 'A legfontosabb figura';

  @override
  String get learnKingIntro => 'Te vagy a király. Ha elesel a csatában, elveszted a játszmát.';

  @override
  String get learnTheKingIsSlow => 'A király lassú.';

  @override
  String get learnLastOne => 'Az utolsó!';

  @override
  String get learnKingComplete => 'Most már parancsolhatsz a parancsnoknak!';

  @override
  String get learnTheKnight => 'A huszár';

  @override
  String get learnItMovesInAnLShape => 'L alakban mozog';

  @override
  String get learnKnightIntro => 'Itt egy feladat számodra. A huszár trükkös figura.';

  @override
  String get learnKnightsHaveAFancyWay => 'A huszárok különös módon\nugrálnak a táblán!';

  @override
  String get learnKnightsCanJumpOverObstacles => 'A huszárok átugorhatják az akadályokat!\nMenekülj és szerezd meg a csillagokat!';

  @override
  String get learnKnightComplete => 'Gratulálunk! Most már a huszár mozgásának mestere vagy.';

  @override
  String get learnThePawn => 'A gyalog';

  @override
  String get learnItMovesForwardOnly => 'Csak előre tud lépni';

  @override
  String get learnPawnIntro => 'A gyalogok gyengék, de nagy lehetőséget rejtenek.';

  @override
  String get learnPawnsMoveOneSquareOnly => 'A gyalogok csak egy mezőt léphetnek.\nViszont amikor elérik a tábla túlsó felét, erősebb figurává változnak!';

  @override
  String get learnMostOfTheTimePromotingToAQueenIsBest => 'Többnyire a királynővé változtatás a legjobb.\nDe néha egy huszár is jól jöhet!';

  @override
  String get learnPawnsMoveForward => 'A gyalogok előre lépnek,\nde átlósan ütnek!';

  @override
  String get learnCaptureThenPromote => 'Üsd le az ellenfelet, aztán változtasd át a gyalogodat!';

  @override
  String get learnUseAllThePawns => 'Használd az összes gyalogot!\nNem kell átváltoztatni őket.';

  @override
  String get learnAPawnOnTheSecondRank => 'A második sorban levő gyalogok kettőt is léphetnek!';

  @override
  String get learnGrabAllTheStarsNoNeedToPromote => 'Szedd fel az összes csillagot!\nNem kell átváltoztatni.';

  @override
  String get learnPawnComplete => 'Gratulálunk! Kiismerted a gyalogok rejtelmeit.';

  @override
  String get learnPawnPromotion => 'Gyalog átváltozás';

  @override
  String get learnYourPawnReachedTheEndOfTheBoard => 'A gyalogod elérte a tábla szélét!';

  @override
  String get learnItNowPromotesToAStrongerPiece => 'És most átváltozik egy erősebb figurává.';

  @override
  String get learnSelectThePieceYouWant => 'Válaszd ki a kívánt figurát!';

  @override
  String get learnFundamentals => 'Alapok';

  @override
  String get learnCapture => 'Ütés';

  @override
  String get learnTakeTheEnemyPieces => 'Üsd le az ellenfél figuráit';

  @override
  String get learnCaptureIntro => 'Keresd meg az ellenfél védtelen figuráit és üsd le őket!';

  @override
  String get learnTakeTheBlackPieces => 'Üsd le sötét figuráit!';

  @override
  String get learnTakeTheBlackPiecesAndDontLoseYours => 'Üsd le a sötét figurákat!\nA sajátodat ne veszítsd el.';

  @override
  String get learnCaptureComplete => 'Gratulálunk! Most már tudsz harcolni a sakkfigurákkal!';

  @override
  String get learnProtection => 'Védelem';

  @override
  String get learnKeepYourPiecesSafe => 'Védd meg a figuráidat';

  @override
  String get learnProtectionIntro => 'Keresd meg a megtámadott figuráidat és védd meg őket!';

  @override
  String get learnProtectionComplete => 'Gratulálunk! Ha nem veszíted el a bábudat, az olyan, mintha megnyerted volna!';

  @override
  String get learnEscape => 'Megtámadtak!\nMenekülj a fenyegetéstől!';

  @override
  String get learnNoEscape => 'Bár nem tudsz elmenekülni,\nde meg tudod védeni!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'Ne engedd kiütni\na védtelen figuráidat!';

  @override
  String get learnCombat => 'Harc';

  @override
  String get learnCaptureAndDefendPieces => 'Figurák kiütése és védelme';

  @override
  String get learnCombatIntro => 'Egy jó harcos támadni és védekezni is tud!';

  @override
  String get learnCombatComplete => 'Gratulálunk! Most már tudsz harcolni a sakkfigurákkal!';

  @override
  String get learnCheckInOne => 'Sakk egy lépésben';

  @override
  String get learnAttackTheOpponentsKing => 'Támadd meg az ellenfél királyát';

  @override
  String get learnCheckInOneIntro => 'Úgy adhatsz sakkot, hogy megtámadod az ellenfél királyát. Kötelező kivédenie!';

  @override
  String get learnCheckInOneGoal => 'Támadd meg az ellenfél királyát egy lépésben!';

  @override
  String get learnCheckInOneComplete => 'Gratulálunk! Sakkban tartottad az ellenfeled, kénytelen volt védeni a királyát!';

  @override
  String get learnOutOfCheck => 'Sakk elhárítása';

  @override
  String get learnDefendYourKing => 'Védd a királyod';

  @override
  String get learnOutOfCheckIntro => 'Sakkban vagy! El kell lépned vagy ki kell védened a támadást.';

  @override
  String get learnEscapeWithTheKing => 'Menekülj a királlyal!';

  @override
  String get learnTheKingCannotEscapeButBlock => 'A királyod nem tud ellépni,\nde kivédheted a támadást!';

  @override
  String get learnYouCanGetOutOfCheckByTaking => 'Hárítsd el a sakkot\naz ellenfél figurájának leütésével.';

  @override
  String get learnThisKnightIsCheckingThroughYourDefenses => 'A huszár a védelmeden\nkeresztül is sakkot ad!';

  @override
  String get learnEscapeOrBlock => 'Lépj el a királlyal\nvagy védd ki a támadást!';

  @override
  String get learnOutOfCheckComplete => 'Gratulálunk! A királyt ugyan nem lehet leütni, de ügyelj, hogy mindig el tudd hárítani a sakkot!';

  @override
  String get learnMateInOne => 'Egylépéses matt';

  @override
  String get learnDefeatTheOpponentsKing => 'Győzd le az ellenfél királyát';

  @override
  String get learnMateInOneIntro => 'Győzöl, ha az ellenfeled nem tudja elhárítani a sakkot.';

  @override
  String get learnAttackYourOpponentsKing => 'Támadd meg az ellenfeled királyát úgy,\nhogy ne tudja kivédeni!';

  @override
  String get learnMateInOneComplete => 'Gratulálunk! Most már tudsz játszmát nyerni!';

  @override
  String get learnIntermediate => 'Középfok';

  @override
  String get learnBoardSetup => 'A tábla felállítása';

  @override
  String get learnHowTheGameStarts => 'Hogyan kezdődik a játék';

  @override
  String get learnBoardSetupIntro => 'A két hadsereg harcra készen néz szembe egymással.';

  @override
  String get learnThisIsTheInitialPosition => 'Minden sakkjátszma\nebből az állásból indul!\nLépj akármit a folytatáshoz.';

  @override
  String get learnFirstPlaceTheRooks => 'Először a bástyákat helyezd el!\nA sarokban van a helyük.';

  @override
  String get learnThenPlaceTheKnights => 'Ezután a huszárokat tedd a helyükre!\nA bástyák mellett állnak.';

  @override
  String get learnPlaceTheBishops => 'Majd a futókat!\nŐk a huszárok mellett állnak.';

  @override
  String get learnPlaceTheQueen => 'Helyezd a vezért arra a mezőre, amilyen színű.';

  @override
  String get learnPlaceTheKing => 'Helyezd el a királyt!\nA vezér mellett áll.';

  @override
  String get learnPawnsFormTheFrontLine => 'A gyalogok alkotják a frontvonalat.\nA folytatáshoz lépj bármit.';

  @override
  String get learnBoardSetupComplete => 'Gratulálunk! Most már tudod hogyan kell fölállítani a sakktáblát.';

  @override
  String get learnCastling => 'Sáncolás';

  @override
  String get learnEnPassant => 'En passant';

  @override
  String get learnTheSpecialKingMove => 'A király különleges lépése';

  @override
  String get learnCastlingIntro => 'Helyezd a királyod biztonságba, és mozgósítsd a bástyádat!';

  @override
  String get learnCastleKingSide => 'Lépj a királyoddal két mezőt\na királyszárnyi sáncoláshoz!';

  @override
  String get learnCastleQueenSide => 'Lépj a királyoddal két mezőt\na vezérszárnyi sáncoláshoz!';

  @override
  String get learnTheKnightIsInTheWay => 'A huszár útban van!\nLépj el vele, majd sáncolj a királyszárnyra.';

  @override
  String get learnCastleKingSideMovePiecesFirst => 'Sáncolj a királyszárnyra!\nElőbb el kell lépned a figuráiddal.';

  @override
  String get learnCastleQueenSideMovePiecesFirst => 'Sáncolj a vezérszárnyra!\nElőbb el kell lépned a figuráiddal.';

  @override
  String get learnYouCannotCastleIfMoved => 'Nem sáncolhatsz,\nha akár a király,\nakár a bástya lépett már.';

  @override
  String get learnYouCannotCastleIfAttacked => 'Nem sáncolhatsz,\nha a királyt útközben támadják.\nBlokkold a sakkot, és azután sáncolj!';

  @override
  String get learnFindAWayToCastleKingSide => 'Találd meg a módját,\nhogy királyszárnyra sáncolj!';

  @override
  String get learnFindAWayToCastleQueenSide => 'Találd meg a módját,\nhogy vezérszárnyra sáncolj!';

  @override
  String get learnCastlingComplete => 'Gratulálunk! Szinte minden partiban érdemes sáncolnod.';

  @override
  String get learnTheSpecialPawnMove => 'A gyalog különleges lépése';

  @override
  String get learnEnPassantIntro => 'Amikor az ellenfél gyalogja két mezőt lép, leütheted úgy, mintha csak egyet lépett volna.';

  @override
  String get learnBlackJustMovedThePawnByTwoSquares => 'Sötét most lépett\nkét mezőt a gyaloggal!\nÜsd le en passant.';

  @override
  String get learnEnPassantOnlyWorksImmediately => 'En passant ütés csak közvetlenül\naz ellenfél gyalog lépése\nután lehetséges.';

  @override
  String get learnEnPassantOnlyWorksOnFifthRank => 'En passant csak akkor lehetséges\namikor a gyalogod az 5. sorban van.';

  @override
  String get learnTakeAllThePawnsEnPassant => 'Üsd le az összes gyalogot en passant!';

  @override
  String get learnEnPassantComplete => 'Gratulálunk! Mos már tudsz en passant ütni.';

  @override
  String get learnStalemate => 'Patt';

  @override
  String get learnTheGameIsADraw => 'A döntetlen játszma';

  @override
  String get learnStalemateIntro => 'Patt az, amikor a játékos nincs sakkban és nincs szabályos lépése sem. A játszma döntetlen: senki sem győzött, senki sem vesztett.';

  @override
  String get learnStalemateGoal => 'Pattadás sötétnek:\n- Sötét nem tud lépni\n- Nincs sakkban sem.';

  @override
  String get learnStalemateComplete => 'Gratulálunk! Jobb pattot kapni, mint mattot!';

  @override
  String get learnAdvanced => 'Haladó';

  @override
  String get learnPieceValue => 'Bábuk értéke';

  @override
  String get learnEvaluatePieceStrength => 'Mérlegeld a figurák erősségét';

  @override
  String get learnPieceValueIntro => 'A mozgékonyabb figuráknak nagyobb az értéke!\nVezér = 9\nBástya = 5\nFutó = 3\nHuszár = 3\nGyalog = 1\nA király a legértékesebb! Ha elesik, elveszett a játszma.';

  @override
  String get learnQueenOverBishop => 'Üsd ki a legértékesebb figurát!\nVezér > Futó';

  @override
  String get learnPieceValueExchange => 'Üsd le a legértékesebb figurát!\n Ne cserélj\n értékesebb figurát kevésbé értékesre.';

  @override
  String get learnPieceValueLegal => 'Üsd le a\nlegértékesebb figurát!\nFigyelj, hogy szabályosan lépj!';

  @override
  String get learnTakeThePieceWithTheHighestValue => 'Üsd ki a legértékesebb figurát!';

  @override
  String get learnPieceValueComplete => 'Gratulálunk! Most már ismered a figurák anyagi értékét!\nVezér = 9\nBástya = 5\nFutó = 3\nHuszár = 3\nGyalog = 1';

  @override
  String get learnCheckInTwo => 'Sakk két lépésben';

  @override
  String get learnTwoMovesToGiveCheck => 'Adj sakkot két lépésből';

  @override
  String get learnCheckInTwoIntro => 'Találd meg azt a kombinációt, ami két lépésben sakkot ad az ellenfél királyának!';

  @override
  String get learnCheckInTwoGoal => 'Támadd meg az ellenfél királyát\nkét lépésben!';

  @override
  String get learnCheckInTwoComplete => 'Gratulálunk! Sakkban tartottad az ellenfeled, kénytelen volt védeni a királyát!';

  @override
  String get learnWhatNext => 'Mi következik?';

  @override
  String get learnYouKnowHowToPlayChess => 'Gratulálunk, már tudod hogyan sakkoz! Szeretnél erősebben játszani?';

  @override
  String get learnRegister => 'Regisztráció';

  @override
  String get learnGetAFreeLichessAccount => 'Szerezz ingyenes Lichess fiókot';

  @override
  String get learnPractice => 'Gyakorolj';

  @override
  String get learnLearnCommonChessPositions => 'Ismerd meg a gyakori sakkállásokat';

  @override
  String get learnPuzzles => 'Feladványok';

  @override
  String get learnExerciseYourTacticalSkills => 'Fejleszd a taktikai készséged';

  @override
  String get learnVideos => 'Videók';

  @override
  String get learnWatchInstructiveChessVideos => 'Nézz tanulságos sakk videókat';

  @override
  String get learnPlayPeople => 'Játssz emberekkel';

  @override
  String get learnOpponentsFromAroundTheWorld => 'Ellenfelek a világ minden tájáról';

  @override
  String get learnPlayMachine => 'Játssz a géppel';

  @override
  String get learnTestYourSkillsWithTheComputer => 'Tedd próbára magad a számítógéppel';

  @override
  String get learnLetsGo => 'Rajta!';

  @override
  String learnStageX(String param) {
    return '$param. szint';
  }

  @override
  String get learnAwesome => 'Klassz!';

  @override
  String get learnExcellent => 'Kiváló!';

  @override
  String get learnGreatJob => 'Szép munka!';

  @override
  String get learnPerfect => 'Tökéletes!';

  @override
  String get learnOutstanding => 'Kiváló!';

  @override
  String get learnWayToGo => 'Ez a beszéd!';

  @override
  String get learnYesYesYes => 'Igen, igen, igen!';

  @override
  String get learnYoureGoodAtThis => 'Megy ez neked!';

  @override
  String get learnNailedIt => 'Megcsináltad.';

  @override
  String get learnRightOn => 'Csont nélkül!';

  @override
  String learnStageXComplete(String param) {
    return '$param. szint teljesítve';
  }

  @override
  String get learnNext => 'Következő';

  @override
  String learnNextX(String param) {
    return 'Következő: $param';
  }

  @override
  String get learnBackToMenu => 'Vissza a menübe';

  @override
  String get learnPuzzleFailed => 'A megoldás sikertelen!';

  @override
  String get learnRetry => 'Újra';

  @override
  String get patronDonate => 'Támogatás';

  @override
  String get patronLichessPatron => 'Lichess Patron';

  @override
  String get patronBecomePatron => 'Támogasd a Lichesst';

  @override
  String perfStatPerfStats(String param) {
    return '$param statisztika';
  }

  @override
  String get perfStatViewTheGames => 'Mutasd a játszmákat';

  @override
  String get perfStatProvisional => 'becsült';

  @override
  String get perfStatNotEnoughRatedGames => 'Nincs elegendő értékelt játszmád megbízható értékszám meghatározásához.';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'Az utolsó $param játszma szerinti alakulás:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'Pontszám eltérés: $param.';
  }

  @override
  String perfStatRatingDeviationTooltip(String param1, String param2, String param3) {
    return 'Az alacsonyabb érték azt jelenti, hogy a minősítés stabilabb. $param1 feletti pontszám ideiglenesnek tekintendő. A ranglistán való szerepléshez ennek az értéknek $param2 (szokásos sakk) vagy $param3 (sakk változatok) alatt kell lennie.';
  }

  @override
  String get perfStatTotalGames => 'Összes játszma';

  @override
  String get perfStatRatedGames => 'Rangsorolt játszma';

  @override
  String get perfStatTournamentGames => 'Verseny játszma';

  @override
  String get perfStatBerserkedGames => 'Berserk játszma';

  @override
  String get perfStatTimeSpentPlaying => 'Játékkal töltött idő';

  @override
  String get perfStatAverageOpponent => 'Ellenfelek átlaga';

  @override
  String get perfStatVictories => 'Győzelmek';

  @override
  String get perfStatDefeats => 'Vereségek';

  @override
  String get perfStatDisconnections => 'Szétkapcsolások';

  @override
  String get perfStatNotEnoughGames => 'Nincs elegendő játszma';

  @override
  String perfStatHighestRating(String param) {
    return 'Legmagasabb pontszám: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'Legalacsonyabb pontszám: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '$param1-tól $param2-ig';
  }

  @override
  String get perfStatWinningStreak => 'Győztes sorozat';

  @override
  String get perfStatLosingStreak => 'Vesztes sorozat';

  @override
  String perfStatLongestStreak(String param) {
    return 'Leghosszabb sorozat: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'Jelenlegi sorozat: $param';
  }

  @override
  String get perfStatBestRated => 'Legjobb győzelmek';

  @override
  String get perfStatGamesInARow => 'Egymás után játszott partik';

  @override
  String get perfStatLessThanOneHour => 'Kevesebb, mint egy óra játszmák között';

  @override
  String get perfStatMaxTimePlaying => 'Legtöbb játékkal töltött idő';

  @override
  String get perfStatNow => 'most';

  @override
  String get practiceMakesPerfect => 'makes your chess perfect';

  @override
  String get practiceSignUpToSaveYourProgress => 'Sign up to save your progress';

  @override
  String get practiceSecHeadCheckmates => 'Mattok';

  @override
  String get practiceSecHeadFundamentalTactics => 'Fundamental tactics';

  @override
  String get practiceSecHeadAdvancedTactics => 'Advanced tactics';

  @override
  String get practiceSecHeadPawnEndgames => 'Gyalogvégjátékok';

  @override
  String get practiceSecHeadRookEndgames => 'Bástyavégjátékok';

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
  String get practiceStNamThePin => 'A kötés';

  @override
  String get practiceStNamTheSkewer => 'A nyárs';

  @override
  String get practiceStNamTheFork => 'A villa';

  @override
  String get practiceStNamDiscoveredAttacks => 'Felfedett támadás';

  @override
  String get practiceStNamDoubleCheck => 'Kettős sakk';

  @override
  String get practiceStNamOverloadedPieces => 'Overloaded Pieces';

  @override
  String get practiceStNamZwischenzug => 'Zwischenzug';

  @override
  String get practiceStNamXRay => 'X-Ray';

  @override
  String get practiceStNamZugzwang => 'Lépéskényszer';

  @override
  String get practiceStNamInterference => 'Interference';

  @override
  String get practiceStNamGreekGift => 'Görögajándék';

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
  String get practiceStNamKeySquares => 'Kulcsmezők';

  @override
  String get practiceStNamOpposition => 'Oppozíció';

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
  String get preferencesPreferences => 'Testreszabás';

  @override
  String get preferencesDisplay => 'Megjelenés';

  @override
  String get preferencesPrivacy => 'Adatvédelem';

  @override
  String get preferencesNotifications => 'Értesítések';

  @override
  String get preferencesPieceAnimation => 'Bábuk animációja';

  @override
  String get preferencesMaterialDifference => 'Bábuk közötti különbség';

  @override
  String get preferencesBoardHighlights => 'Kiemelés a táblán (utolsó lépés és sakk)';

  @override
  String get preferencesPieceDestinations => 'A figurák érkezési mezői (érvényes lépések és előre bevitt lépések)';

  @override
  String get preferencesBoardCoordinates => 'Tábla koordináták (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => 'Lépéslista játék közben';

  @override
  String get preferencesPgnPieceNotation => 'Lépés jelölése';

  @override
  String get preferencesChessPieceSymbol => 'Sakkbábu ikonja';

  @override
  String get preferencesPgnLetter => 'Betű (K, Q, R, B, N)';

  @override
  String get preferencesZenMode => 'Zen mód';

  @override
  String get preferencesShowPlayerRatings => 'Játékosok értékszámának megjelenítése';

  @override
  String get preferencesShowFlairs => 'Játékosjelvények';

  @override
  String get preferencesExplainShowPlayerRatings => 'Ez a beállítás elrejti az összes értékszámot a Lichess-ről, hogy könnyebb legyen a játékra koncentrálni. A játszmák ettől még lehetnek értékeltek, ez csak a megjelenítésre vonatkozik.';

  @override
  String get preferencesDisplayBoardResizeHandle => 'Átméretező sarok mutatása';

  @override
  String get preferencesOnlyOnInitialPosition => 'Csak kezdőállásnál';

  @override
  String get preferencesInGameOnly => 'Csak játék közben';

  @override
  String get preferencesExceptInGame => 'Kivéve játék közben';

  @override
  String get preferencesChessClock => 'Sakkóra';

  @override
  String get preferencesTenthsOfSeconds => 'Tizedmásodpercek';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => 'Amikor a hátralévő idő < 10 másodperc';

  @override
  String get preferencesHorizontalGreenProgressBars => 'Vízszintes zöld folyamatjelző';

  @override
  String get preferencesSoundWhenTimeGetsCritical => 'Figyelmeztető hang, ha nagyon kevés idő maradt';

  @override
  String get preferencesGiveMoreTime => 'Több idő adása';

  @override
  String get preferencesGameBehavior => 'Játék működése';

  @override
  String get preferencesHowDoYouMovePieces => 'Hogyan mozgatod a figurákat?';

  @override
  String get preferencesClickTwoSquares => 'Kattintással';

  @override
  String get preferencesDragPiece => 'Egérhúzással';

  @override
  String get preferencesBothClicksAndDrag => 'Mindkettő';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'Előre megadott lépések (amíg az ellenfél van soron)';

  @override
  String get preferencesTakebacksWithOpponentApproval => 'Visszalépés (az ellenfél beleegyezésével)';

  @override
  String get preferencesInCasualGamesOnly => 'Csak rangsorolás nélküli játékok esetén';

  @override
  String get preferencesPromoteToQueenAutomatically => 'Gyalog automatikus előléptetése vezérré';

  @override
  String get preferencesExplainPromoteToQueenAutomatically => 'Hold the ctrl key while promoting to temporarily disable auto-promotion';

  @override
  String get preferencesWhenPremoving => 'Előre meghatározott lépés esetén';

  @override
  String get preferencesClaimDrawOnThreefoldRepetitionAutomatically => 'Háromszori ismétlés esetén automatikus döntetlenigénylés';

  @override
  String get preferencesWhenTimeRemainingLessThanThirtySeconds => 'Ha a hátralévő idő < 30 másodperc';

  @override
  String get preferencesMoveConfirmation => 'Lépés jóváhagyatása';

  @override
  String get preferencesExplainCanThenBeTemporarilyDisabled => 'Játék közben a tábla melletti menüvel kikapcsolható';

  @override
  String get preferencesInCorrespondenceGames => 'Levelező játszmák';

  @override
  String get preferencesCorrespondenceAndUnlimited => 'Levelező és korlátlan';

  @override
  String get preferencesConfirmResignationAndDrawOffers => 'Feladás és döntetlen kérelem megerősítése';

  @override
  String get preferencesCastleByMovingTheKingTwoSquaresOrOntoTheRook => 'Sáncolás módja';

  @override
  String get preferencesCastleByMovingTwoSquares => 'Király mozog két mezőt';

  @override
  String get preferencesCastleByMovingOntoTheRook => 'Király mozog a bástyára';

  @override
  String get preferencesInputMovesWithTheKeyboard => 'Lépések bevitele billentyűzettel';

  @override
  String get preferencesInputMovesWithVoice => 'Lépés szóbeli utasítással';

  @override
  String get preferencesSnapArrowsToValidMoves => 'Nyilak illesztése a szabályos lépésekhez';

  @override
  String get preferencesSayGgWpAfterLosingOrDrawing => '\"Good game, well played\" üzenet küldése döntetlen vagy vereség esetén';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => 'Beállítások elmentve.';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => 'Lépések visszajátszása görgetéssel';

  @override
  String get preferencesCorrespondenceEmailNotification => 'Napi email a folyamatban lévő levelezős játszmákról';

  @override
  String get preferencesNotifyStreamStart => 'Egy streamer műsort ad';

  @override
  String get preferencesNotifyDirectMessage => 'New direct message';

  @override
  String get preferencesNotifyForumMentions => 'Forum mentions';

  @override
  String get preferencesNotifyStudyInvites => 'Study invites';

  @override
  String get preferencesNotifyGameEvent => 'Levelező mérkőzés';

  @override
  String get preferencesNotifyChallenge => 'Kihívás';

  @override
  String get preferencesNotifyTournamentStartReminders => 'Tournaments start reminders';

  @override
  String get preferencesNotifyBroadcasts => 'Közvetítések';

  @override
  String get preferencesNotifyTimeAlarm => 'Hamarosan lejár az idő levelezős játszmában';

  @override
  String get preferencesNotifyBell => 'Hangjelzés a Lichessen belül';

  @override
  String get preferencesNotifyPush => 'Értesítés mobileszközön, amikor nem vagy fenn Lichessen';

  @override
  String get preferencesNotifyWeb => 'Böngésző';

  @override
  String get preferencesNotifyDevice => 'Eszköz';

  @override
  String get preferencesBellNotificationSound => 'Hangjelzés';

  @override
  String get preferencesBlindfold => 'Vakjátszma mód';

  @override
  String get preferencesShowClockOnTheLeft => 'Mobil eszközökön a bal oldalon jelenjen meg';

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
  String get preferencesBoardSettings => 'Tábla';

  @override
  String get preferencesAnalysisSettings => 'Elemzés beállításai';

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
  String get puzzlePuzzles => 'Feladványok';

  @override
  String get puzzlePuzzleThemes => 'Feladvány témák';

  @override
  String get puzzleRecommended => 'Ajánlott';

  @override
  String get puzzlePhases => 'Szakaszok';

  @override
  String get puzzleMotifs => 'Motívumok';

  @override
  String get puzzleAdvanced => 'Haladó';

  @override
  String get puzzleLengths => 'Hossz';

  @override
  String get puzzleMates => 'Mattok';

  @override
  String get puzzleMateThemes => 'Típusmattok';

  @override
  String get puzzleGoals => 'Célok';

  @override
  String get puzzleOrigin => 'Forrás';

  @override
  String get puzzleSpecialMoves => 'Különleges lépések';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'Tetszett ez a feladvány?';

  @override
  String get puzzleUpVote => 'Tetszett';

  @override
  String get puzzleDownVote => 'Nem tetszett';

  @override
  String get puzzleYourPuzzleRatingWillNotChange => 'A feladvány értékszámod nem fog változni. Ne feledd, a feladványoknak nincs tétje. Az értékszámod segítségével választjuk ki a jelenlegi szintedhez illő feladványokat.';

  @override
  String get puzzleFindTheBestMoveForWhite => 'Találd meg világos legjobb lépését.';

  @override
  String get puzzleFindTheBestMoveForBlack => 'Találd meg sötét legjobb lépését.';

  @override
  String get puzzleToGetPersonalizedPuzzles => 'Személyre szóló feladványok:';

  @override
  String puzzlePuzzleId(String param) {
    return '$param. feladvány';
  }

  @override
  String get puzzlePuzzleOfTheDay => 'Napi feladvány';

  @override
  String get puzzleDailyPuzzle => 'Napi feladvány';

  @override
  String get puzzleClickToSolve => 'Kattints a megoldáshoz';

  @override
  String get puzzleGoodMove => 'Jó lépés';

  @override
  String get puzzleBestMove => 'A legjobb lépés!';

  @override
  String get puzzleKeepGoing => 'Folytasd…';

  @override
  String get puzzlePuzzleSuccess => 'Siker!';

  @override
  String get puzzlePuzzleComplete => 'Kész a feladvány!';

  @override
  String get puzzleByOpenings => 'Megnyitások szerint';

  @override
  String get puzzlePuzzlesByOpenings => 'Feladványok megnyitások szerint';

  @override
  String get puzzleOpeningsYouPlayedTheMost => 'A leggyakoribb megnyitások az értékelt játszmáidból';

  @override
  String get puzzleUseFindInPage => 'Használd a böngésző \"Keresés az oldalon\" funkcióját, hogy megtaláld a kedvenc megnyitásod!';

  @override
  String get puzzleUseCtrlF => 'Ctrl+f a kedvenc megnyitásod megtalálásához!';

  @override
  String get puzzleNotTheMove => 'Nem a legjobb lépés!';

  @override
  String get puzzleTrySomethingElse => 'Próbálkozz mással.';

  @override
  String puzzleRatingX(String param) {
    return 'Értékszám: $param';
  }

  @override
  String get puzzleHidden => 'rejtett';

  @override
  String puzzleFromGameLink(String param) {
    return '$param játszmából';
  }

  @override
  String get puzzleContinueTraining => 'Gyakorlás folytatása';

  @override
  String get puzzleDifficultyLevel => 'Nehézségi szint';

  @override
  String get puzzleNormal => 'Közepes';

  @override
  String get puzzleEasier => 'Könnyű';

  @override
  String get puzzleEasiest => 'Nagyon könnyű';

  @override
  String get puzzleHarder => 'Nehéz';

  @override
  String get puzzleHardest => 'Nagyon nehéz';

  @override
  String get puzzleExample => 'Példa';

  @override
  String get puzzleAddAnotherTheme => 'Másik téma hozzáadása';

  @override
  String get puzzleNextPuzzle => 'Következő feladvány';

  @override
  String get puzzleJumpToNextPuzzleImmediately => 'Rögtön a következő feladányhoz ugrás';

  @override
  String get puzzlePuzzleDashboard => 'Feladvány áttekintő';

  @override
  String get puzzleImprovementAreas => 'Fejleszthető témák';

  @override
  String get puzzleStrengths => 'Erősségek';

  @override
  String get puzzleHistory => 'Korábbi feladványok';

  @override
  String get puzzleSolved => 'megoldva';

  @override
  String get puzzleFailed => 'sikertelen';

  @override
  String get puzzleStreakDescription => 'Oldj meg egyre nehezedő feladványokat nyerő széria építéséhez. Nincs időkorlát, szánd rá az időt. Egyetlen hibás lépés és a játéknak vége. Viszont mindig egyet átugorhatsz.';

  @override
  String puzzleYourStreakX(String param) {
    return 'Nyerő szériád: $param';
  }

  @override
  String get puzzleStreakSkipExplanation => 'Ugord át ezt a lépést a szériád megőrzéséhez! Egy menetben csak egyszer működik.';

  @override
  String get puzzleContinueTheStreak => 'Széria folytatása';

  @override
  String get puzzleNewStreak => 'Új széria';

  @override
  String get puzzleFromMyGames => 'Saját játszmáimból';

  @override
  String get puzzleLookupOfPlayer => 'Feladványok keresése más játszmáiból';

  @override
  String get puzzleSearchPuzzles => 'Feladványok keresése';

  @override
  String get puzzleFromMyGamesNone => 'Nincsenek feladványaid az adatbázisban, de ez semmi rosszat nem jelent.\nJátssz rapid vagy klasszikus partikat, így nagyobb eséllyel szerepelhetnek a te játszmáid feladványai is!';

  @override
  String get puzzlePuzzleDashboardDescription => 'Gyakorolj, elemezz, fejlődj';

  @override
  String puzzlePercentSolved(String param) {
    return '$param sikeres';
  }

  @override
  String get puzzleNoPuzzlesToShow => 'Oldj meg néhány feladványt a statisztika megjelenítéséhez!';

  @override
  String get puzzleImprovementAreasDescription => 'Gyakorolj ezekben a témákban, hogy erősítsd a tudásod!';

  @override
  String get puzzleStrengthDescription => 'Ezekben a témákban teljesítesz a legjobban';

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alkalommal játszva',
      one: '$count alkalommal játszva',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsBelowYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ponttal a feladvány értékszámod alatt',
      one: 'Egy ponttal a feladvány értékszámod alatt',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsAboveYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ponttal a feladvány értékszámod felett',
      one: 'Egy ponttal az értékszámod felett',
    );
    return '$_temp0';
  }

  @override
  String puzzlePuzzlesFoundInUserGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count feladvány $param2 játszmáiból',
      one: 'Feladvány $param2 játszmáiból',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count játszott',
      one: '$count játszott',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count újra',
      one: '$count újra',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvancedPawn => 'Előretört gyalog';

  @override
  String get puzzleThemeAdvancedPawnDescription => 'Egy gyalogod betört az ellenfél állásába, talán átváltozással fenyegetve.';

  @override
  String get puzzleThemeAdvantage => 'Előny';

  @override
  String get puzzleThemeAdvantageDescription => 'Ragadd meg a lehetőséget a döntő előny megszerzéséhez. (200cp ≤ eval ≤ 600cp)';

  @override
  String get puzzleThemeAnastasiaMate => 'Anasztázia-matt';

  @override
  String get puzzleThemeAnastasiaMateDescription => 'Egy huszár és egy bástya vagy a vezér közösen csapdába ejtik az ellenfél királyát a tábla széle és egy figurája között.';

  @override
  String get puzzleThemeArabianMate => 'Arab matt';

  @override
  String get puzzleThemeArabianMateDescription => 'Egy huszár és egy bástya közösen sarokba szorítják az ellenfél királyát.';

  @override
  String get puzzleThemeAttackingF2F7 => 'Az f2 vagy f7 támadása';

  @override
  String get puzzleThemeAttackingF2F7Description => 'Az f2 vagy f7 gyalog ellen irányuló támadás, mint például a \"sültmáj\" megnyitás.';

  @override
  String get puzzleThemeAttraction => 'Ráterelés';

  @override
  String get puzzleThemeAttractionDescription => 'Csere vagy áldozat ami elmozdítja az ellenfél figuráját egy olyan mezőre ahol újabb taktika alkalmazható.';

  @override
  String get puzzleThemeBackRankMate => 'Alapsori matt';

  @override
  String get puzzleThemeBackRankMateDescription => 'Adj mattot az alapsoron ragadt királynak, mikor a saját figurái ejtik csapdába.';

  @override
  String get puzzleThemeBalestraMate => 'Balestra-matt';

  @override
  String get puzzleThemeBalestraMateDescription => 'Egy futó sakk-mattot add, miközben a vezér blokkolja a maradék menekülésre alkalmas mezőket';

  @override
  String get puzzleThemeBlindSwineMate => 'Vakmalac-matt';

  @override
  String get puzzleThemeBlindSwineMateDescription => 'Két bástya összefog mattot adni a királynak egy 2 x 2 mezős területen.';

  @override
  String get puzzleThemeBishopEndgame => 'Futóvégjáték';

  @override
  String get puzzleThemeBishopEndgameDescription => 'Végjáték csak futókkal és gyalogokkal.';

  @override
  String get puzzleThemeBodenMate => 'Boden mattja';

  @override
  String get puzzleThemeBodenMateDescription => 'Két támadó futó az átlókat keresztezve adnak mattot a saját figurái által akadályozott királynak.';

  @override
  String get puzzleThemeCastling => 'Sáncolás';

  @override
  String get puzzleThemeCastlingDescription => 'Helyezd a királyt biztonságba és mozgósítsd a bástyát.';

  @override
  String get puzzleThemeCapturingDefender => 'A védő leütése';

  @override
  String get puzzleThemeCapturingDefenderDescription => 'Egy másik védelméhez elengedhetetlen figura leütése, így a védtelen figura a következő lépésben szabadon levehető.';

  @override
  String get puzzleThemeCollinearMove => 'Collinear move';

  @override
  String get puzzleThemeCollinearMoveDescription => 'Two opposing pieces face each other, and one slides along the line of attack without capturing the enemy piece.';

  @override
  String get puzzleThemeCornerMate => 'Corner mate';

  @override
  String get puzzleThemeCornerMateKnightDeliversDescription => 'Confine the king to the corner using a rook or queen, and use a knight to deliver the checkmate.';

  @override
  String get puzzleThemeCrushing => 'Megsemmisítés';

  @override
  String get puzzleThemeCrushingDescription => 'Az ellenfél sakkvakságának kihasználása elsöprő előnnyé fordítható. (> 600cp)';

  @override
  String get puzzleThemeDiscoveredCheck => 'Felfedett sakk';

  @override
  String get puzzleThemeDiscoveredCheckDescription => 'Move a piece to reveal a check from a hidden attacking piece, which often leads to a decisive advantage.';

  @override
  String get puzzleThemeDoubleBishopMate => 'Futópár matt';

  @override
  String get puzzleThemeDoubleBishopMateDescription => 'A két futó szomszédos átlókon ad mattot a saját figurája által akadályozott királynak.';

  @override
  String get puzzleThemeDovetailMate => 'Fecskefark matt';

  @override
  String get puzzleThemeDovetailMateDescription => 'A vezér mattot ad a szomszédos mezőn álló királynak, aminek mindkét menekülési útját saját figurái foglalják el.';

  @override
  String get puzzleThemeEquality => 'Egyenlőség';

  @override
  String get puzzleThemeEqualityDescription => 'Visszatérés egy vesztő állásból, és döntetlen vagy kiegyensúlyozott állás bebiztosítása (eval ≤ 200cp)';

  @override
  String get puzzleThemeKingsideAttack => 'Királyszárnyi támadás';

  @override
  String get puzzleThemeKingsideAttackDescription => 'Királyszárnyra sáncolt király ellen indított támadás.';

  @override
  String get puzzleThemeClearance => 'Felszabadítás';

  @override
  String get puzzleThemeClearanceDescription => 'Egy lépés, általában tempóval, amely felszabadít egy mezőt, vonalat vagy átlót egy taktika kedvéért.';

  @override
  String get puzzleThemeDefensiveMove => 'Védekező lépés';

  @override
  String get puzzleThemeDefensiveMoveDescription => 'Olyan precíz lépés vagy lépéssorozat amivel elkerülhető az anyagveszteség vagy más hátrányos helyzet.';

  @override
  String get puzzleThemeDeflection => 'Elterelés';

  @override
  String get puzzleThemeDeflectionDescription => 'Egy lépés amivel az ellenfél figurája kimozdítható aktuális feladatából, például egy kulcsmező felügyelete.';

  @override
  String get puzzleThemeDiscoveredAttack => 'Felfedett támadás';

  @override
  String get puzzleThemeDiscoveredAttackDescription => 'Egy figura mozgatása, ami előzőleg egy másik figura tűzvonalában állt, például huszár elléptetése a bástya útjából.';

  @override
  String get puzzleThemeDoubleCheck => 'Kettős sakk';

  @override
  String get puzzleThemeDoubleCheckDescription => 'Két figurával történő egyidejű sakkadás amikor felfedés után az elmozdított és a korábban akadályozott figura is támadja az ellenfél királyát.';

  @override
  String get puzzleThemeEndgame => 'Végjáték';

  @override
  String get puzzleThemeEndgameDescription => 'Taktikák a játszma utolsó fázisában.';

  @override
  String get puzzleThemeEnPassant => 'En passant';

  @override
  String get puzzleThemeEnPassantAdjacentCaptureDescription => 'A tactic involving the en passant rule, where a pawn can capture an opposing pawn that has just moved next to it with its initial two-square move.';

  @override
  String get puzzleThemeEpauletteMate => 'Epaulette mate';

  @override
  String get puzzleThemeEpauletteMateDescription => 'Two adjacent escape squares for a checked king are occupied by other pieces.';

  @override
  String get puzzleThemeExposedKing => 'Kiszolgáltatott király';

  @override
  String get puzzleThemeExposedKingDescription => 'Olyan taktika, ami kihasználja a király körüli kevés védőt, gyakran matthoz vezet.';

  @override
  String get puzzleThemeFork => 'Villa';

  @override
  String get puzzleThemeForkOpposingPiecesDescription => 'A move where a piece attacks two or more opposing pieces simultaneously.';

  @override
  String get puzzleThemeHangingPiece => 'Lógó figura';

  @override
  String get puzzleThemeHangingPieceDescription => 'Azok a taktikák amik védtelen vagy elégtelenül bevédett, ezért szabadon levehető figurákon alapulnak.';

  @override
  String get puzzleThemeHookMate => 'Horog matt';

  @override
  String get puzzleThemeHookMateOpposingPawnDescription => 'Checkmate using a rook, knight, and pawn, where an opposing pawn blocks the king\'s escape.';

  @override
  String get puzzleThemeInterference => 'Akadályozás';

  @override
  String get puzzleThemeInterferenceDescription => 'Egy figura mozgatása két ellenséges figura közé az egyiket vagy mindkettőt védtelenné téve, például egy huszárral belépni egy védett mezőre két bástya közé.';

  @override
  String get puzzleThemeIntermezzo => 'Köztes lépés';

  @override
  String get puzzleThemeIntermezzoDescription => 'A várt lépés megtétele helyett egy olyan lépés beszúrása, amely fenyegetésére az ellenfélnek rögtön válaszolnia kell. Ismert még \"Zwischenzug\"-nak vagy \"Intermezzo\"-nak.';

  @override
  String get puzzleThemeKillBoxMate => 'Kill box matt';

  @override
  String get puzzleThemeKillBoxMateDescription => 'Egy bástya az ellenséges király mellett áll, és egy vezér támogatja, ami blokkolja a király menekülőmezőit is. A bástya és a vezér egy 3×3-as területre, ún. kill boxba zárja az ellenséges királyt.';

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
  String get puzzleThemeVukovicMate => 'Vukovic matt';

  @override
  String get puzzleThemeVukovicMateDescription => 'Egy bástya és egy huszár együttműködnek a mattadáshoz. A bástya ad mattot, miközben egy harmadik figura támogatja, a huszár pedig a király menekülőmezőit zárja le.';

  @override
  String get puzzleThemeKnightEndgame => 'Huszár végjáték';

  @override
  String get puzzleThemeKnightEndgameDescription => 'Végjáték csak huszárokkal és gyalogokkal.';

  @override
  String get puzzleThemeLong => 'Hosszú feladvány';

  @override
  String get puzzleThemeLongDescription => 'Három lépés a megoldás.';

  @override
  String get puzzleThemeMaster => 'Mesterjátszmák';

  @override
  String get puzzleThemeMasterDescription => 'Feladványok mesterek játszmáiból.';

  @override
  String get puzzleThemeMasterVsMaster => 'Mesterek egymás ellen';

  @override
  String get puzzleThemeMasterVsMasterDescription => 'Feladványok két mester egymás elleni játszmáiból.';

  @override
  String get puzzleThemeMate => 'Matt';

  @override
  String get puzzleThemeMateDescription => 'Vidd a játszmát stílusosan.';

  @override
  String get puzzleThemeMateIn1 => 'Matt 1 lépésben';

  @override
  String get puzzleThemeMateIn1Description => 'Adj mattot egy lépésben.';

  @override
  String get puzzleThemeMateIn2 => 'Matt 2 lépésben';

  @override
  String get puzzleThemeMateIn2Description => 'Adj mattot két lépésben.';

  @override
  String get puzzleThemeMateIn3 => 'Matt 3 lépésben';

  @override
  String get puzzleThemeMateIn3Description => 'Adj mattot három lépésben.';

  @override
  String get puzzleThemeMateIn4 => 'Matt 4 lépésben';

  @override
  String get puzzleThemeMateIn4Description => 'Adj mattot négy lépésben.';

  @override
  String get puzzleThemeMateIn5 => 'Matt 5 vagy több lépésben';

  @override
  String get puzzleThemeMateIn5Description => 'Találd meg a matthoz vezető hosszabb lépéssorozatot.';

  @override
  String get puzzleThemeMiddlegame => 'Középjáték';

  @override
  String get puzzleThemeMiddlegameDescription => 'Taktikák a játszma második fázisában.';

  @override
  String get puzzleThemeOneMove => 'Egy lépéses feladvány';

  @override
  String get puzzleThemeOneMoveDescription => 'Csupán egy lépésből álló feladvány.';

  @override
  String get puzzleThemeOpening => 'Megnyitás';

  @override
  String get puzzleThemeOpeningDescription => 'Taktikák a játszma kezdeti fázisában.';

  @override
  String get puzzleThemeOperaMate => 'Opera matt';

  @override
  String get puzzleThemeOperaMateDescription => 'Check the king with a rook and use a bishop to defend the rook.';

  @override
  String get puzzleThemePawnEndgame => 'Gyalogvégjáték';

  @override
  String get puzzleThemePawnEndgameDescription => 'Végjáték csak gyalogokkal.';

  @override
  String get puzzleThemePin => 'Kötés';

  @override
  String get puzzleThemePinDescription => 'A kötés, mikor egy figura nem tud ellépni anélkül, hogy felfedné az ellenfél támadását egy értékesebb figura felé.';

  @override
  String get puzzleThemePromotion => 'Átváltozás';

  @override
  String get puzzleThemePromotePawnToQueenRookOrMinor => 'Promote one of your pawns to a queen, rook or minor piece.';

  @override
  String get puzzleThemeQueenEndgame => 'Vezér végjáték';

  @override
  String get puzzleThemeQueenEndgameDescription => 'Végjáték csak vezérekkel és gyalogokkal.';

  @override
  String get puzzleThemeQueenRookEndgame => 'Vezér és bástya';

  @override
  String get puzzleThemeQueenRookEndgameDescription => 'Végjáték vezérekkel, bástyákkal és gyalogokkal.';

  @override
  String get puzzleThemeQueensideAttack => 'Vezérszárnytámadás';

  @override
  String get puzzleThemeQueensideAttackDescription => 'Vezérszárnyra sáncolt király ellen indított támadás.';

  @override
  String get puzzleThemeQuietMove => 'Csendes lépés';

  @override
  String get puzzleThemeQuietMoveDescription => 'Olyan lépés ami nem ad sakkot és nem is ütés, de védhetetlen fenyegetést készít elő egy későbbi lépéshez.';

  @override
  String get puzzleThemeRookEndgame => 'Bástya végjáték';

  @override
  String get puzzleThemeRookEndgameDescription => 'Végjáték csak bástyákkal és gyalogokkal.';

  @override
  String get puzzleThemeSacrifice => 'Áldozat';

  @override
  String get puzzleThemeSacrificeDescription => 'Olyan taktika ami enged leütni egy figurát annak érdekében, hogy később előnyre tegyen szert kényszerítő lépések által.';

  @override
  String get puzzleThemeShort => 'Rövid feladvány';

  @override
  String get puzzleThemeShortDescription => 'Két lépés a megoldás.';

  @override
  String get puzzleThemeSkewer => 'Nyárs';

  @override
  String get puzzleThemeSkewerDescription => 'Az a motívum mikor egy magasabb értékű figurát támadva az kénytelen ellépni szabaddá téve így az utat a kisebb értékű figura leütéséhez. A kötés fordítottja.';

  @override
  String get puzzleThemeSmotheredMate => 'Fojtott matt';

  @override
  String get puzzleThemeSmotheredMateDescription => 'Olyan huszárral adott matt, ahol a sakkot kapó király nem tud lépni, mert saját figurái veszik körül (fojtják meg).';

  @override
  String get puzzleThemeSuperGM => 'Szupernagymesteri játszmák';

  @override
  String get puzzleThemeSuperGMDescription => 'Feladványok a világ legjobb játékosai közötti összecsapásokból.';

  @override
  String get puzzleThemeTrappedPiece => 'Csapda';

  @override
  String get puzzleThemeTrappedPieceDescription => 'Egy figura leütése nem elkerülhető, ha nincs menekülési útja.';

  @override
  String get puzzleThemeUnderPromotion => 'Minor-átváltozás';

  @override
  String get puzzleThemeUnderPromotionDescription => 'Gyalog átváltozása huszár, futó vagy bástyára.';

  @override
  String get puzzleThemeVeryLong => 'Nagyon hosszú feladvány';

  @override
  String get puzzleThemeVeryLongDescription => 'Négy vagy több lépés a megoldáshoz.';

  @override
  String get puzzleThemeXRayAttack => 'Röntgen támadás';

  @override
  String get puzzleThemeXRayAttackDescription => 'Figura ami egy ellenséges figurán áthatolva véd vagy támad egy mezőt.';

  @override
  String get puzzleThemeZugzwang => 'Lépéskényszer';

  @override
  String get puzzleThemeZugzwangDescription => 'Az ellenfélnek kevés lehetséges lépése van, és mind csak tovább rontja a pozícióját.';

  @override
  String get puzzleThemeMix => 'Vegyes mix';

  @override
  String get puzzleThemeMixDescription => 'Egy kicsit mindenből. Nem tudod mire számíthatsz, ezért állj készen bármire! Akár egy valódi játszmában.';

  @override
  String get puzzleThemePlayerGames => 'Felhasználók játszmái';

  @override
  String get puzzleThemePlayerGamesDescription => 'A saját vagy mások játszmáiból generált feladványok keresése.';

  @override
  String puzzleThemePuzzleDownloadInformation(String param) {
    return 'Ezek a feladványok közkincsnek minősülnek és innen letölthetők: $param.';
  }

  @override
  String get recapAwaitQuestion => 'Mit csináltál idén?';

  @override
  String recapRecapReady(String param) {
    return 'Elkészült az éves összefoglalód: $param!';
  }

  @override
  String get searchSearch => 'Keresés';

  @override
  String get searchSortBy => 'Rendezés';

  @override
  String get settingsSettings => 'Beállítások';

  @override
  String get settingsCloseAccount => 'Fiók zárolása';

  @override
  String get settingsManagedAccountCannotBeClosed => 'A felhasználói fiókod felügyelet alatt áll, ezért nem zárolható.';

  @override
  String get settingsCantOpenSimilarAccount => 'Nem fogsz tudni új fiókot nyitni ugyanezzel a névvel, még eltérő kis- és nagybetűkkel sem.';

  @override
  String get settingsCancelKeepAccount => 'Mégse, és megtartom a fiókom';

  @override
  String get settingsCloseAccountAreYouSure => 'Biztosan törlöd a fiókod?';

  @override
  String get settingsThisAccountIsClosed => 'Ezt a fiókot zároltuk.';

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
  String get challengeAFriend => 'Ismerős kihívása';

  @override
  String get playAgainstComputer => 'Játék a gép ellen';

  @override
  String get gameMode => 'Játékmód';

  @override
  String get createLobbyGame => 'Játék létrehozása';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => 'Küldd el ezt a linket annak, akivel játszani szeretnél';

  @override
  String get gameOver => 'Játszma vége';

  @override
  String get waitingForOpponent => 'Várakozás az ellenfélre';

  @override
  String get orLetYourOpponentScanQrCode => 'Ellenfeled az itt látható QR-kód beolvasásával is csatlakozhat';

  @override
  String get reusableChallengeUrl => 'Többször használható kihívás URL';

  @override
  String get permanentLinkForAnyoneToChallengeYou => 'Egy örökhivatkozás amit bárki használhat arra hogy játékra hívjon téged a megadott beállításaiddal.';

  @override
  String get waiting => 'Várakozás';

  @override
  String get yourTurn => 'Te következel';

  @override
  String aiNameLevelAiLevel(String param1, String param2) {
    return '$param1 szint: $param2';
  }

  @override
  String get level => 'Szint';

  @override
  String get strength => 'Nehézség';

  @override
  String get toggleTheChat => 'Csevegő ki-be';

  @override
  String get chat => 'Csevegés';

  @override
  String get resign => 'Feladás';

  @override
  String get checkmate => 'Sakk-matt';

  @override
  String get stalemate => 'Patt';

  @override
  String get white => 'Világos';

  @override
  String get black => 'Sötét';

  @override
  String get asWhite => 'világossal';

  @override
  String get asBlack => 'sötéttel';

  @override
  String get randomColor => 'Véletlen szín';

  @override
  String get createAGame => 'Játék létrehozása';

  @override
  String get createTheGame => 'Create the game';

  @override
  String get whiteIsVictorious => 'Világos nyert';

  @override
  String get blackIsVictorious => 'Sötét nyert';

  @override
  String get youPlayTheWhitePieces => 'Világossal fogsz játszani';

  @override
  String get youPlayTheBlackPieces => 'Sötéttel fogsz játszani';

  @override
  String get itsYourTurn => 'Te következel!';

  @override
  String get cheatDetected => 'Csalás észlelve';

  @override
  String get kingInTheCenter => 'Király a centrumban';

  @override
  String get threeChecks => 'Három sakk';

  @override
  String get raceFinished => 'A verseny befejeződött';

  @override
  String get variantEnding => 'Variáns vége';

  @override
  String get newOpponent => 'Új ellenfél';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => 'Az ellenfeled visszavágót szeretne';

  @override
  String get joinTheGame => 'Csatlakozás a játékhoz';

  @override
  String get whitePlays => 'Világos lép';

  @override
  String get blackPlays => 'Sötét lép';

  @override
  String get opponentLeftChoices => 'Úgy tűnik, az ellenfeled kilépett. Győzelmet vagy döntetlent igényelhetsz, vagy várhatsz rá.';

  @override
  String get forceResignation => 'Győzelem igénylése';

  @override
  String get forceDraw => 'Döntetlen felajánlása';

  @override
  String get talkInChat => 'Légy udvarias másokkal!';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'Az első ember aki felkeresi ezt a linket, lesz az ellenfeled.';

  @override
  String get whiteResigned => 'Világos feladta';

  @override
  String get blackResigned => 'Sötét feladta';

  @override
  String get whiteLeftTheGame => 'Világos elhagyta a játékot';

  @override
  String get blackLeftTheGame => 'Sötét elhagyta a játékot';

  @override
  String get whiteDidntMove => 'Világos nem lépett';

  @override
  String get blackDidntMove => 'Sötét nem lépett';

  @override
  String get whiteAborted => 'White aborted the game';

  @override
  String get blackAborted => 'Black aborted the game';

  @override
  String get requestAComputerAnalysis => 'Számítógépes elemzés kérése';

  @override
  String get computerAnalysis => 'Számítógépes elemzés';

  @override
  String get computerAnalysisAvailable => 'Számítógépes elemzés elérhető';

  @override
  String get computerAnalysisDisabled => 'Számítógépes elemzés letiltva';

  @override
  String get analysis => 'Elemzőtábla';

  @override
  String depthX(String param) {
    return '$param mélység';
  }

  @override
  String get usingServerAnalysis => 'A szerver elemzését használja';

  @override
  String get loadingEngine => 'Motor betöltése...';

  @override
  String get calculatingMoves => 'Lépések kiszámítása...';

  @override
  String get engineFailed => 'Hiba a motor betöltésekor';

  @override
  String get cloudAnalysis => 'Elemzés felhőben';

  @override
  String get goDeeper => 'Mélyebben';

  @override
  String get showThreat => 'Fenyegetés mutatása';

  @override
  String get inLocalBrowser => 'a böngészőben';

  @override
  String get toggleLocalEvaluation => 'Helyi elemzés bekapcsolása';

  @override
  String get promoteVariation => 'Változat feljebb léptetése';

  @override
  String get makeMainLine => 'Legyen ez a főváltozat';

  @override
  String get deleteFromHere => 'Törlés innentől';

  @override
  String get collapseVariations => 'Változatok elrejtése';

  @override
  String get expandVariations => 'Változatok megjelenítése';

  @override
  String get forceVariation => 'Mentés változatként';

  @override
  String get copyVariationPgn => 'PGN másolása';

  @override
  String get copyMainLinePgn => 'Főváltozat másolása PGN-ben';

  @override
  String get move => 'Lépés';

  @override
  String get variantLoss => 'Vesztő';

  @override
  String get variantWin => 'Nyerő';

  @override
  String get insufficientMaterial => 'Nincs mattadó figura';

  @override
  String get pawnMove => 'Gyaloglépés';

  @override
  String get capture => 'Ütés';

  @override
  String get close => 'Bezár';

  @override
  String get winning => 'Nyerő';

  @override
  String get losing => 'Vesztő';

  @override
  String get drawn => 'Döntetlen';

  @override
  String get unknown => 'Ismeretlen';

  @override
  String get database => 'Adatbázis';

  @override
  String get whiteDrawBlack => 'Világos / Döntetlen / Sötét';

  @override
  String averageRatingX(String param) {
    return 'Átlagos értékszám: $param';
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
  String get recentGames => 'Legutóbbi játszmák';

  @override
  String get topGames => 'Legjobb játszmák';

  @override
  String masterDbExplanation(String param1, String param2, String param3) {
    return 'Kétmillió táblán játszott parti $param2 és $param3 között $param1 fölött rangsorolt FIDE játékosoktól';
  }

  @override
  String get dtzWithRounding => 'DTZ50\'\' kerekítéssel, a következő ütésig vagy gyalog lépésig megtett féllépések száma alapján';

  @override
  String get noGameFound => 'Nem található játszma';

  @override
  String get maxDepthReached => 'Maximális mélység elérve!';

  @override
  String get maybeIncludeMoreGamesFromThePreferencesMenu => 'Próbáltál több játszmát hozzáadni a beállítások menüben?';

  @override
  String get openings => 'Megnyitások';

  @override
  String get openingExplorer => 'Megnyitás böngésző';

  @override
  String get openingEndgameExplorer => 'Megnyitás/végjáték böngésző';

  @override
  String xOpeningExplorer(String param) {
    return '$param megnyitás böngésző';
  }

  @override
  String get playFirstOpeningEndgameExplorerMove => 'Lépd meg az első megnyitás/végjáték felfedező lépést';

  @override
  String get winPreventedBy50MoveRule => 'Az 50 lépés szabály miatt nem nyert';

  @override
  String get lossSavedBy50MoveRule => 'Az 50 lépés szabály miatt nem vesztett';

  @override
  String get winOr50MovesByPriorMistake => 'Győzelem, vagy 50 lépéses szabály korábbi hiba alapján';

  @override
  String get lossOr50MovesByPriorMistake => 'Vereség, vagy 50 lépéses szabály korábbi hiba alapján';

  @override
  String get unknownDueToRounding => 'Győzelem/vereség csak akkor garantált, ha az adatbázis által ajánlott lépéssort követték az utolsó ütés vagy gyaloglépés óta, a Syzygy tábla DTZ értékeinek lehetséges kerekítései miatt.';

  @override
  String get allSet => 'Mehet!';

  @override
  String get importPgn => 'PGN importálás';

  @override
  String get delete => 'Töröl';

  @override
  String get deleteThisImportedGame => 'Törlöd ezt az importált játszmát?';

  @override
  String get replayMode => 'Visszajátszás';

  @override
  String get realtimeReplay => 'Valós idejű';

  @override
  String get byCPL => 'CPL';

  @override
  String get enable => 'Engedélyezve';

  @override
  String get bestMoveArrow => 'Legjobb lépés mutatása';

  @override
  String get showVariationArrows => 'Változatok nyilainak megjelenítése';

  @override
  String get visualMotifs => 'Vizuális jelölések';

  @override
  String get undefendedPieces => 'Védtelen bábuk';

  @override
  String get pinnedPieces => 'Kötött bábuk';

  @override
  String get checkableKing => 'Támadható király';

  @override
  String get multipleLines => 'Több változat';

  @override
  String get multipleLinesDescription => 'A táblán megjelenő lépés javasló nyilak számának beállítása';

  @override
  String get searchTime => 'Keresési idő';

  @override
  String get searchTimeDescription => 'Friss pozíciók elemzési idejének beállítása';

  @override
  String get threads => 'Szálak';

  @override
  String get threadsDescription => 'Állítsd a processzorod szálainak száma alá ezt az értéket, a jelölések a biztonságos opciókat jelölik';

  @override
  String get threadsDescriptionMobile => 'A több szál jobb analízist eredményez, de gyorsabban meríti az akkumulátort';

  @override
  String get cpus => 'Processzorok';

  @override
  String get memory => 'Memória';

  @override
  String get memoryDescription => 'A magasabb értékek javíthatnak a teljesítményen';

  @override
  String get infiniteAnalysis => 'Végtelen elemzés';

  @override
  String get removesTheDepthLimit => 'Feloldja a mélységi korlátot, és melegen tartja a számítógéped';

  @override
  String get blunder => 'Baklövés';

  @override
  String get mistake => 'Hiba';

  @override
  String get inaccuracy => 'Pontatlanság';

  @override
  String get moveTimes => 'Lépésidő';

  @override
  String get flipBoard => 'Tábla megfordítása';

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
  String get threefoldRepetition => 'Háromszori állásismétlés';

  @override
  String get claimADraw => 'Döntetlen igénylése';

  @override
  String get drawClaimed => 'Döntetlen igényelve';

  @override
  String get offerDraw => 'Döntetlen felajánlása';

  @override
  String get draw => 'Döntetlen';

  @override
  String get drawByMutualAgreement => 'Döntetlen közös megegyezés alapján';

  @override
  String get fiftyMovesWithoutProgress => 'Ötven lépés fejlemény nélkül';

  @override
  String get currentGames => 'Futó játékok';

  @override
  String joinedX(String param) {
    return 'Csatlakozott $param';
  }

  @override
  String get viewInFullSize => 'Teljes méret';

  @override
  String get logOut => 'Kijelentkezés';

  @override
  String get signIn => 'Bejelentkezés';

  @override
  String get rememberMe => 'Maradjak bejelentkezve';

  @override
  String get youNeedAnAccountToDoThat => 'Ehhez szükséged van egy fiókra';

  @override
  String get signUp => 'Regisztráció';

  @override
  String get computersAreNotAllowedToPlay => 'Számítógépek és számítógép segítségét igénybe vevő játékosok nem játszhatnak. Kérünk játék közben ne vegyél igénybe segítséget sakk programoktól, adatbázisoktól, vagy más játékosoktól. Több fiók készítése és használata egyszerre az oldalról való kitiltást vonja maga után.';

  @override
  String get games => 'Játszmák';

  @override
  String get forum => 'Fórum';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 írt a következő témába: $param2';
  }

  @override
  String get latestForumPosts => 'Friss bejegyzések';

  @override
  String get players => 'Játékosok';

  @override
  String get friends => 'Barátok';

  @override
  String get otherPlayers => 'más játékosok';

  @override
  String get discussions => 'Beszélgetések';

  @override
  String get today => 'Ma';

  @override
  String get yesterday => 'Tegnap';

  @override
  String get minutesPerSide => 'Perc játékosonként';

  @override
  String get variant => 'Variáns';

  @override
  String get variants => 'Variánsok';

  @override
  String get variantsDescription => 'Több játékmód';

  @override
  String get timeControl => 'Játékidő';

  @override
  String get realTime => 'Valós idő';

  @override
  String get correspondence => 'Levelező';

  @override
  String get daysPerTurn => 'Nap lépésenként';

  @override
  String get oneDay => 'Egy nap';

  @override
  String get time => 'Játékidő';

  @override
  String get rating => 'Értékszám';

  @override
  String get ratingStats => 'Értékszám statisztika';

  @override
  String get username => 'Felhasználónév';

  @override
  String get usernameOrEmail => 'Felhasználónév vagy email';

  @override
  String get changeUsername => 'Felhasználónév váltás';

  @override
  String get changeUsernameNotSame => 'Csak a kis- és nagybetűket cserélheted a névben. Például: \"gipszjakab\" - \"GipszJakab\".';

  @override
  String get changeUsernameDescription => 'Változtasd meg a felhasználó nevet. Ezt csak egyszer teheted meg és csak a kis- és nagybetű váltás engedélyezett a felhasználónévben.';

  @override
  String get signupUsernameHint => 'Mindenképpen családbarát felhasználónevet válassz. Később már nem tudod megváltoztatni, a nem helyénvaló felhasználónevek fiókját zároljuk!';

  @override
  String get signupEmailPromise => 'Kizárólag a fiókoddal kapcsolatban fogunk neked emailt küldeni, és soha nem osztjuk meg az email címed.';

  @override
  String get password => 'Jelszó';

  @override
  String get showPassword => 'Show password';

  @override
  String get changePassword => 'Jelszó megváltoztatása';

  @override
  String get changeEmail => 'E-mail cím megváltoztatása';

  @override
  String get email => 'E-mail cím';

  @override
  String get passwordReset => 'Jelszó visszaállítása';

  @override
  String get forgotPassword => 'Elfelejtetted a jelszavad?';

  @override
  String get error_weakPassword => 'Ez a jelszó rettentő gyakori és túl könnyű kitalálni.';

  @override
  String get error_namePassword => 'Kérjük, ne a felhasználónevedet add meg jelszónak.';

  @override
  String get blankedPassword => 'Ugyanezt a jelszót már használtad egy másik webhelyen, ami veszélybe került. A Lichess fiókod biztonsága érdekében új jelszót kell megadnod. Köszönjük megértésed.';

  @override
  String get youAreLeavingLichess => 'Elhagyod a Lichess-t';

  @override
  String get neverTypeYourPassword => 'Soha ne írd be Lichess jelszavad más oldalon!';

  @override
  String proceedToX(String param) {
    return 'Tovább a(z) $param oldalra';
  }

  @override
  String get passwordSuggestion => 'Ne állíts be olyan jelszót, amit más ajánlott! Arra használhatják, hogy ellopják a fiókod.';

  @override
  String get emailSuggestion => 'Ne állíts be olyan email címet, amit más ajánlott! Arra használhatják, hogy ellopják a fiókod.';

  @override
  String get emailConfirmHelp => 'Segítség az email megerősítéséhez';

  @override
  String get emailConfirmNotReceived => 'Nem kaptad meg a megerősítő emailt a regisztráció után?';

  @override
  String get whatSignupUsername => 'Milyen felhasználónévvel regisztráltál?';

  @override
  String usernameNotFound(String param) {
    return 'Nem találtunk ilyen nevű felhasználót: $param.';
  }

  @override
  String get usernameCanBeUsedForNewAccount => 'Használhatod ezt a felhasználónevet új fiók létrehozásához';

  @override
  String emailSent(String param) {
    return 'Üzenetet küldtünk a $param címre.';
  }

  @override
  String get emailCanTakeSomeTime => 'Eltarthat egy ideig, amíg megérkezik.';

  @override
  String get refreshInboxAfterFiveMinutes => 'Várj 5 percet, és frissítsd az emailjeidet.';

  @override
  String get checkSpamOrJunkFolder => 'If you do not receive a confirmation email, check your Spam or Junk folder. Be sure to indicate messages from lichess.org as safe and \"not spam\", so you can stay informed of important communications.';

  @override
  String sendEmailForAccountVerification(String param) {
    return 'If you can\'t find your confirmation email, send an email to $param and we\'ll confirm your account for you.';
  }

  @override
  String accountConfirmed(String param) {
    return '$param felhasználó sikeresen megerősítve.';
  }

  @override
  String accountCanLogin(String param) {
    return 'A $param felhasználói fiókkal most már bejelentkezhetsz.';
  }

  @override
  String get accountConfirmationEmailNotNeeded => 'Nincs szükség megerősítő emailre.';

  @override
  String accountClosed(String param) {
    return 'A(z) $param felhasználói fiókot zároltuk.';
  }

  @override
  String accountRegisteredWithoutEmail(String param) {
    return 'A(z) $param felhasználói fiók e-mail-cím nélkül lett regisztrálva.';
  }

  @override
  String get rank => 'Helyezés';

  @override
  String rankX(String param) {
    return 'Helyezés: $param';
  }

  @override
  String get gamesPlayed => 'Lejátszott játszmák';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Mégse';

  @override
  String get whiteRanOutOfTime => 'White ran out of time';

  @override
  String get blackRanOutOfTime => 'Black ran out of time';

  @override
  String get drawOfferSent => 'Döntetlen felajánlva';

  @override
  String get drawOfferAccepted => 'Döntetlen elfogadva';

  @override
  String get whiteOffersDraw => 'Világos döntetlent ajánl';

  @override
  String get blackOffersDraw => 'Sötét döntetlent ajánl';

  @override
  String get whiteDeclinesDraw => 'Világos elutasította a döntetlen ajánlatot';

  @override
  String get blackDeclinesDraw => 'Sötét elutasította a döntetlen ajánlatot';

  @override
  String get yourOpponentOffersADraw => 'Az ellenfeled döntetlent ajánl';

  @override
  String get accept => 'Elfogad';

  @override
  String get decline => 'Elutasít';

  @override
  String get playingRightNow => 'Játszma folyamatban';

  @override
  String get eventInProgress => 'Éppen zajlik';

  @override
  String get finished => 'Befejezett';

  @override
  String get abortGame => 'Játszma elvetése';

  @override
  String get gameAborted => 'Játszma elvetve';

  @override
  String get standard => 'Hagyományos';

  @override
  String get customPosition => 'Megadott állásból';

  @override
  String get unlimited => 'Végtelen';

  @override
  String get unlimitedDescription => 'Szánj rá annyi időt, amennyit csak kell';

  @override
  String get mode => 'Mód';

  @override
  String get casual => 'Nem rangsorolt';

  @override
  String get rated => 'Rangsorolt';

  @override
  String get casualTournament => 'Nem rangsorolt';

  @override
  String get ratedTournament => 'Rangsorolt';

  @override
  String get thisGameIsRated => 'Ez egy rangsorolt játszma';

  @override
  String get rematch => 'Visszavágó';

  @override
  String get rematchOfferSent => 'Visszavágó felajánlva';

  @override
  String get rematchOfferAccepted => 'Visszavágó elfogadva';

  @override
  String get rematchOfferCanceled => 'Visszavágó lemondva';

  @override
  String get rematchOfferDeclined => 'Visszavágó elutasítva';

  @override
  String get cancelRematchOffer => 'Visszavágó lemondása';

  @override
  String get viewRematch => 'Visszavágó megtekintése';

  @override
  String get confirmMove => 'Erősítsd meg a lépést';

  @override
  String get play => 'Játék';

  @override
  String get inbox => 'Üzenetek';

  @override
  String get chatRoom => 'Csevegő';

  @override
  String get loginToChat => 'Jelentkezz be a csevegéshez';

  @override
  String get youHaveBeenTimedOut => 'Lenémítottak egy időre.';

  @override
  String get spectatorRoom => 'Figyelőszoba';

  @override
  String get composeMessage => 'Új üzenet';

  @override
  String get subject => 'Tárgy';

  @override
  String get send => 'Küldés';

  @override
  String get incrementInSeconds => 'Többletidő (másodpercben)';

  @override
  String get freeOnlineChess => 'Ingyenes Online Sakk';

  @override
  String get exportGames => 'Játszmák exportálása';

  @override
  String get ratingFilter => 'Értékszámszűrő';

  @override
  String get thisAccountViolatedTos => 'Ez a fiók megsértette a Lichess Felhasználási Feltételeit';

  @override
  String get openingExplorerAndTablebase => 'Megnyitás- és állásböngésző';

  @override
  String get takeback => 'Visszalépés';

  @override
  String get proposeATakeback => 'Visszalépés kérése';

  @override
  String get whiteProposesTakeback => 'Világos visszalépést kér';

  @override
  String get blackProposesTakeback => 'Sötét visszalépést kér';

  @override
  String get takebackPropositionSent => 'Visszalépés elküldve';

  @override
  String get whiteDeclinesTakeback => 'Világos elutasítja a visszalépést';

  @override
  String get blackDeclinesTakeback => 'Sötét elutasítja a visszalépést';

  @override
  String get whiteAcceptsTakeback => 'Világos elfogadja a visszalépést';

  @override
  String get blackAcceptsTakeback => 'Sötét elfogadja a visszalépést';

  @override
  String get whiteCancelsTakeback => 'Világos érvényteleníti a visszalépést';

  @override
  String get blackCancelsTakeback => 'Sötét érvényteleníti a visszalépést';

  @override
  String get yourOpponentProposesATakeback => 'Az ellenfeled vissza szeretne lépni';

  @override
  String get bookmarkThisGame => 'Játszma könyvjelzőzése';

  @override
  String get tournament => 'Verseny';

  @override
  String get tournaments => 'Versenyek';

  @override
  String get tournamentPoints => 'Verseny pont';

  @override
  String get viewTournament => 'Verseny megtekintése';

  @override
  String get backToTournament => 'Vissza a versenyhez';

  @override
  String get noDrawBeforeSwissLimit => 'Nem ajánlhatsz döntetlent 30 lépés előtt egy svájci rendszerű versenyen.';

  @override
  String get thematic => 'Tematikus';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'A $param pontszámod ideiglenes';
  }

  @override
  String get cannotFilterByUnstableRating => 'It is not possible to filter by rating because your rating is not stable.\nPlaying rated games will increase stability.';

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return 'A $param1 pontszámod ($param2) túl magas';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return 'A $param1 heti csúcs pontszámod ($param2) túl magas';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return 'A $param1 pontszámod ($param2) túl alacsony';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '$param2 pontszám ≥ $param1';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '$param2 pontszám ≤ $param1';
  }

  @override
  String mustBeInTeam(String param) {
    return 'Csak $param tagoknak';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'Nem vagy a $param csapatban';
  }

  @override
  String get backToGame => 'Vissza a játékhoz';

  @override
  String get siteDescription => 'Ingyenes online sakkszerver letisztult kezelőfelülettel. Nem szükséges regisztráció, nincsenek hirdetések, sem telepítendő bővítmények. Játssz számítógép ellen, barátokkal vagy ismeretlen ellenfelekkel.';

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 csatlakozott a következő csapathoz: $param2';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 elkészítette a következő csapatot: $param2';
  }

  @override
  String get startedStreaming => 'közvetítések kezdete';

  @override
  String xStartedStreaming(String param) {
    return '$param élő műsort ad';
  }

  @override
  String get averageElo => 'Átlag értékszám';

  @override
  String get location => 'Hely';

  @override
  String get filterGames => 'Játékok szűrése';

  @override
  String get reset => 'Alaphelyzet';

  @override
  String get apply => 'Mentés';

  @override
  String get save => 'Mentés';

  @override
  String get leaderboard => 'Ranglista';

  @override
  String get positionAsImage => 'Position as image';

  @override
  String get gameAsGIF => 'Játszma GIF-ként';

  @override
  String get playerNames => 'Játékosok nevei';

  @override
  String get moveAnnotations => 'Lépés jelölések';

  @override
  String get pasteTheFenStringHere => 'Másold ide a FEN szöveget';

  @override
  String get pasteThePgnStringHere => 'Másold ide a PGN szöveget';

  @override
  String get orUploadPgnFile => 'Vagy tölts fel egy PGN fájlt';

  @override
  String get selectImage => 'Select image';

  @override
  String get continueFromHere => 'Folytatás innen';

  @override
  String get toStudy => 'Tanulmány';

  @override
  String get importGame => 'Játszma importálása';

  @override
  String get importGameExplanation => 'Ha PGN formátumban adsz hozzá játszmát, visszanézheted a partit, elemezheted számítógéppel, chatelhetsz és linkkel meg tudod osztani másokkal.';

  @override
  String get importGameDataPrivacyWarning => 'Az itt importált PGN fájl mindenki számára elérhetővé válik. Ha privátan szeretnéd a partidat importálni, akkor használd a Tanulmányok menüpontot.';

  @override
  String get thisIsAChessCaptcha => 'Ez egy sakkos CAPTCHA.';

  @override
  String get clickOnTheBoardToMakeYourMove => 'Kattints a táblára és lépj - innen tudjuk, hogy ember vagy.';

  @override
  String get captcha_fail => 'Kérünk, oldd meg a sakk captchát.';

  @override
  String get notACheckmate => 'Ez nem matt';

  @override
  String get whiteCheckmatesInOneMove => 'Világos egy lépésben mattot ad';

  @override
  String get blackCheckmatesInOneMove => 'Sötét egy lépésben mattot ad';

  @override
  String get retry => 'Újra';

  @override
  String get reconnecting => 'Újrakapcsolódás';

  @override
  String get noNetwork => 'Offline';

  @override
  String friendsOnlineAndPlaying(String param1, String param2) {
    return 'Friends online: $param1\nFriends playing: $param2';
  }

  @override
  String get favoriteOpponents => 'Kedvenc ellenfelek';

  @override
  String get follow => 'Követés';

  @override
  String get following => 'Követve';

  @override
  String get unfollow => 'Követés vége';

  @override
  String followX(String param) {
    return '$param követése';
  }

  @override
  String unfollowX(String param) {
    return '$param követésének kikapcsolása';
  }

  @override
  String get block => 'Letiltás';

  @override
  String get blocked => 'Letiltva';

  @override
  String get unblock => 'Letiltás feloldása';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1 $param2 követője lett';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'Több';

  @override
  String get memberSince => 'Tagság kezdete:';

  @override
  String lastSeenActive(String param) {
    return 'Utoljára aktív: $param';
  }

  @override
  String get player => 'Játékos';

  @override
  String get list => 'Lista';

  @override
  String get graph => 'Grafikon';

  @override
  String get required => 'Kötelező.';

  @override
  String get openTournaments => 'Nyílt versenyek';

  @override
  String get duration => 'Időtartam';

  @override
  String get winner => 'Győztes';

  @override
  String get standings => 'Állás';

  @override
  String get createANewTournament => 'Új verseny indítása';

  @override
  String get tournamentCalendar => 'Versenynaptár';

  @override
  String get conditionOfEntry => 'Nevezés feltétele:';

  @override
  String get advancedSettings => 'Haladó beállítások';

  @override
  String get safeTournamentName => 'Válassz egy nevet a versenyednek.';

  @override
  String get inappropriateNameWarning => 'Akár a legkisebb pontatlanság is a fiókod zárolását eredményezheti.';

  @override
  String get emptyTournamentName => 'Hagyd üresen, ha azt szeretnéd, hogy a versenyed egy nagymesterről kapjon nevet.';

  @override
  String get makePrivateTournament => 'A torna priváttá tétele a fenti jelszóval';

  @override
  String get join => 'Csatlakozás';

  @override
  String get withdraw => 'Visszavon';

  @override
  String get points => 'Pont';

  @override
  String get wins => 'Győzelmek';

  @override
  String get losses => 'Vereségek';

  @override
  String get startingIn => 'Kezdésig még';

  @override
  String standByX(String param) {
    return 'Állj készen $param, hamarosan ellenfelet kapsz!';
  }

  @override
  String get pause => 'Szünet';

  @override
  String get resume => 'Folytatás';

  @override
  String get stop => 'Stop';

  @override
  String get youArePlaying => 'Te következel!';

  @override
  String get winRate => 'Győzelmi arány';

  @override
  String get performance => 'Teljesítmény';

  @override
  String get tournamentComplete => 'Verseny összefoglaló';

  @override
  String get movesPlayed => 'Lépések száma';

  @override
  String get whiteWins => 'Világos győzelmek';

  @override
  String get blackWins => 'Sötét győzelmek';

  @override
  String get drawRate => 'Döntetlenek aránya';

  @override
  String get draws => 'Döntetlenek';

  @override
  String get averageOpponent => 'Ellenfelek átlaga';

  @override
  String get boardEditor => 'Táblaszerkesztő';

  @override
  String get setTheBoard => 'Táblaállás';

  @override
  String get popularOpenings => 'Népszerű megnyitások';

  @override
  String get endgamePositions => 'Végjáték állások';

  @override
  String chess960StartPosition(String param) {
    return 'Chess960 kezdőállás: $param';
  }

  @override
  String get randomChess960Position => 'Random Chess960 position';

  @override
  String get startPosition => 'Alapállás';

  @override
  String get clearBoard => 'Tábla törlése';

  @override
  String get loadPosition => 'Állás betöltése';

  @override
  String get isPrivate => 'Privát';

  @override
  String reportXToModerators(String param) {
    return '$param jelentése a moderátoroknak';
  }

  @override
  String profileCompletion(String param) {
    return 'Profil teljessége: $param';
  }

  @override
  String xRating(String param) {
    return '$param értékszám';
  }

  @override
  String get ifNoneLeaveEmpty => 'Ha nincs, hagyd üresen';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Profil szerkesztése';

  @override
  String get realName => 'Valódi név';

  @override
  String get setFlair => 'Állítsd be az ikonod';

  @override
  String get flair => 'Ikon';

  @override
  String get youCanHideFlair => 'Van egy beállítás amivel elrejtheted az összes felhasználói ikont az egész oldalon.';

  @override
  String get biography => 'Bemutatkozás';

  @override
  String get countryRegion => 'Országod vagy régiód:';

  @override
  String get thankYou => 'Köszönjük!';

  @override
  String get socialMediaLinks => 'Közösségi média';

  @override
  String get oneUrlPerLine => 'Egy URL soronként.';

  @override
  String get inlineNotation => 'Megjegyzések beszúrása';

  @override
  String get makeAStudy => 'A biztonság kedvéért és a későbbi megosztás lehetőségéért fontold meg egy tanulmány létrehozását.';

  @override
  String get clearLocalData => 'Clear local data';

  @override
  String get previouslyOnLichessTV => 'A Lichess TV korábbi műsorai';

  @override
  String get onlinePlayers => 'Online játékosok';

  @override
  String get activePlayers => 'Aktív játékosok';

  @override
  String get bewareTheGameIsRatedButHasNoClock => 'A játszma értékelt, de nincs időmérés!';

  @override
  String get success => 'Sikerült';

  @override
  String get automaticallyProceedToNextGameAfterMoving => 'Lépés után ugrás a következő játékra';

  @override
  String get autoSwitch => 'Automatikus váltás';

  @override
  String get puzzles => 'Feladvány';

  @override
  String get onlineBots => 'Internetes botok';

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
  String get name => 'Név';

  @override
  String get description => 'Leírás';

  @override
  String get descPrivate => 'Privát leírás';

  @override
  String get descPrivateHelp => 'Szöveg, amit csak a csapattagok láthatnak. Kitöltés esetén lecseréli a nyilvános leírást a csapattagok számára.';

  @override
  String get no => 'Nem';

  @override
  String get yes => 'Igen';

  @override
  String get website => 'Weboldal';

  @override
  String get mobile => 'Mobil';

  @override
  String get help => 'Segítség';

  @override
  String get createANewTopic => 'Új téma létrehozása';

  @override
  String get topics => 'Témák';

  @override
  String get posts => 'Hozzászólások';

  @override
  String get lastPost => 'Utolsó hozzászólás';

  @override
  String get views => 'Megtekintések';

  @override
  String get replies => 'Hozzászólások';

  @override
  String get replyToThisTopic => 'Hozzászólás';

  @override
  String get reply => 'Hozzászólás küldése';

  @override
  String get reopen => 'Reopen';

  @override
  String get quote => 'Quote';

  @override
  String get postEdited => 'edited';

  @override
  String get message => 'Üzenet';

  @override
  String get createTheTopic => 'Téma létrehozása';

  @override
  String get reportAUser => 'Felhasználó jelentése';

  @override
  String get user => 'Felhasználó';

  @override
  String get reason => 'Ok';

  @override
  String get cheat => 'Csalás';

  @override
  String get troll => 'Trollkodás';

  @override
  String get other => 'Egyéb';

  @override
  String get reportCheatBoostHelp => 'Illeszd be a játszma vagy játszmák linkjét, és magyarázd el, mi a probléma a felhasználó viselkedésével! Ne csak annyit írj, hogy \"csal”, hanem fejtsd ki, hogyan jutottál erre a következtetésre.';

  @override
  String get reportUsernameHelp => 'Magyarázd el, miért sértő ez a felhasználónév! Ne csak annyit írj, hogy \"sértő/nem megfelelő\", hanem fejtsd ki, hogyan jutottál erre a következtetésre, különösen akkor, ha a sértés burkolt, nem angol nyelvű, szleng, vagy történelmi/kulturális hátterű.';

  @override
  String get processReportFasterInEnglish => 'We can process your report faster if you write in English.';

  @override
  String by(String param) {
    return 'Létrehozta: $param';
  }

  @override
  String importedByX(String param) {
    return 'Importálva $param által';
  }

  @override
  String get thisTopicIsNowClosed => 'Lezárt téma.';

  @override
  String get blog => 'Blog';

  @override
  String get notes => 'Jegyzetek';

  @override
  String get typePrivateNotesHere => 'Ide írd a saját jegyzeteidet';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Jegyzet hozzáadása';

  @override
  String get noNoteYet => 'Nincsenek jegyzetek';

  @override
  String get invalidUsernameOrPassword => 'Érvénytelen felhasználónév vagy jelszó';

  @override
  String get incorrectPassword => 'Hibás jelszó';

  @override
  String get invalidAuthenticationCode => 'Érvénytelen hitelesítő kód';

  @override
  String get clearField => 'Mező törlése';

  @override
  String get orSeparator => 'Vagy';

  @override
  String get logInByEmail => 'Bejelentkezés e-maillel';

  @override
  String get emailLoginInstructions => 'We will send you an email containing a link to log you in.';

  @override
  String get emailMeALink => 'Link küldése e-mailben';

  @override
  String get currentPassword => 'Jelenlegi jelszó';

  @override
  String get newPassword => 'Új jelszó';

  @override
  String get newPasswordAgain => 'Új jelszó (ismét)';

  @override
  String get newPasswordsDontMatch => 'A megadott jelszavak nem egyeznek';

  @override
  String get newPasswordStrength => 'Jelszó erőssége';

  @override
  String get clockInitialTime => 'Kiindulási idő';

  @override
  String get clockIncrement => 'Növekmény';

  @override
  String get privacy => 'Adatvédelem';

  @override
  String get privacyPolicy => 'Adatvédelmi irányelvek';

  @override
  String get letOtherPlayersFollowYou => 'Mások követhetnek téged';

  @override
  String get letOtherPlayersChallengeYou => 'Mások kihívhatnak egy játszmára';

  @override
  String get letOtherPlayersInviteYouToStudy => 'Mások meghívhatnak játszma tanulmányozásra';

  @override
  String get sound => 'Hang';

  @override
  String get none => 'Nincs';

  @override
  String get fast => 'Gyors';

  @override
  String get normal => 'Normál';

  @override
  String get slow => 'Lassú';

  @override
  String get insideTheBoard => 'A táblán belül';

  @override
  String get outsideTheBoard => 'A táblán kívül';

  @override
  String get allSquaresOfTheBoard => 'A tábla minden mezőjében';

  @override
  String get onSlowGames => 'Lassú játékok esetén';

  @override
  String get always => 'Mindig';

  @override
  String get never => 'Soha';

  @override
  String get defeatOnly => 'Defeat only';

  @override
  String get drawAndDefeat => 'Draw and defeat';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 részt vett ezen a versenyen: $param2';
  }

  @override
  String get victory => 'Győzelem';

  @override
  String get defeat => 'Vereség';

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1 $param2 ellen $param3 játszmában';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1 $param2 ellen $param3 játszmában';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1 $param2 ellen $param3 játszmában';
  }

  @override
  String get timeline => 'Idővonal';

  @override
  String get starting => 'Kezdés:';

  @override
  String get allInformationIsPublicAndOptional => 'Minden adat nyilvános, megadása nem kötelező.';

  @override
  String get biographyDescription => 'Írj valamit magadról, mit szeretsz a sakkban, melyek a kedvenc megnyitásaid, játszmáid, játékosaid…';

  @override
  String get listBlockedPlayers => 'Letiltott játékosok listázása';

  @override
  String get human => 'Ember';

  @override
  String get computer => 'Számítógép';

  @override
  String get side => 'Szín';

  @override
  String get clock => 'Óra';

  @override
  String get opponent => 'Ellenfél';

  @override
  String get learnMenu => 'Tanulás';

  @override
  String get studyMenu => 'Tanulmányok';

  @override
  String get practice => 'Gyakorlás';

  @override
  String get community => 'Közösség';

  @override
  String get tools => 'Eszközök';

  @override
  String get increment => 'Többletidő';

  @override
  String get error_unknown => 'Érvénytelen érték';

  @override
  String get error_required => 'A mező kitöltése kötelező';

  @override
  String get error_email => 'Ez az email cím érvénytelen';

  @override
  String get error_email_acceptable => 'A megadott email cím nem használható. Kérjük ellenőrizd és próbáld újra.';

  @override
  String get error_email_unique => 'Érvénytelen vagy már foglalt email cím';

  @override
  String get error_email_different => 'Már ez az email címed';

  @override
  String error_minLength(String param) {
    return 'Legalább $param karakter';
  }

  @override
  String error_maxLength(String param) {
    return 'Legfeljebb $param karakter';
  }

  @override
  String error_min(String param) {
    return 'Nagyobbnak vagy egyenlőnek kell lennie mint $param';
  }

  @override
  String error_max(String param) {
    return 'Kisebbnek vagy egyenlőnek kell lennie mint $param';
  }

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'Ha a pontszám ± $param';
  }

  @override
  String get ifRegistered => 'Csak regisztrált';

  @override
  String get onlyExistingConversations => 'Csak megkezdett csevegések';

  @override
  String get onlyFriends => 'Csak ismerősöktől';

  @override
  String get menu => 'Menü';

  @override
  String get castling => 'Sáncolás';

  @override
  String get whiteCastlingKingside => 'Világos rövidre sáncolhat';

  @override
  String get blackCastlingKingside => 'Sötét rövidre sáncolhat';

  @override
  String tpTimeSpentPlaying(String param) {
    return 'Játékkal töltött idő: $param';
  }

  @override
  String get watchGames => 'Játszmák megtekintése';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'TV-n töltött idő: $param';
  }

  @override
  String get watch => 'Műsor';

  @override
  String get videoLibrary => 'Videó könyvtár';

  @override
  String get streamersMenu => 'Közvetítők';

  @override
  String get mobileApp => 'Mobil alkalmazás';

  @override
  String get webmasters => 'Webmester';

  @override
  String get about => 'Rólunk';

  @override
  String aboutX(String param) {
    return '$param névjegy';
  }

  @override
  String xIsAFreeYLibreOpenSourceChessServer(String param1, String param2) {
    return 'A $param1 egy ingyenes ($param2), szabad, reklámmentes, nyílt forráskódú sakkszerver.';
  }

  @override
  String get really => 'tényleg';

  @override
  String get lichessUpdates => 'Lichess feed';

  @override
  String get contribute => 'Hozzájárul';

  @override
  String get changelog => 'Changelog';

  @override
  String get termsOfService => 'Felhasználási feltételek';

  @override
  String get titleVerification => 'Cím igazolása';

  @override
  String get sourceCode => 'Forráskód';

  @override
  String get blockAds => 'Block ads';

  @override
  String get simultaneousExhibitions => 'Szimultán játékok';

  @override
  String get host => 'Létrehozó';

  @override
  String hostColorX(String param) {
    return 'Szimultánt adó színe: $param';
  }

  @override
  String get yourPendingSimuls => 'Folyamatban lévő szimultánjaid';

  @override
  String get createdSimuls => 'Új szimultán játékok';

  @override
  String get hostANewSimul => 'Új szimultán csata létrehozása';

  @override
  String get signUpToHostOrJoinASimul => 'Új szimultán indításához vagy egy már futóba becsatlakozáshoz regisztrálnod szükséges';

  @override
  String get noSimulFound => 'Szimultán csata nem található';

  @override
  String get noSimulExplanation => 'Ez a szimultán játék nem létezik.';

  @override
  String get returnToSimulHomepage => 'Visszatérés a szimultán játékok főoldalára';

  @override
  String get aboutSimul => 'A szimultán játékban egy játékos játszik több ellen.';

  @override
  String get aboutSimulImage => '50 ellenfél ellen, Fischer 47-szer nyert, kétszer játszott döntetlent és egyszer vesztett.';

  @override
  String get aboutSimulRealLife => 'Ez a fejlesztés a való életre alapoz, ahol a szimultán játékos táblától tábláig megy és egy lépést tesz.';

  @override
  String get aboutSimulRules => 'Minden játékos a szimultánt adó játékos ellen játszik, aki a világos bábukat vezeti. A szimultán akkor ér véget, amikor az összes játszma befejeződik.';

  @override
  String get aboutSimulSettings => 'A szimultán játékok mindig fixáltak. Visszavágó, visszalépés és több idő adás funkciók nem elérhetőek.';

  @override
  String get create => 'Létrehozás';

  @override
  String get creatingASimul => 'Creating a simul lets you play against multiple opponents at the same time.';

  @override
  String get simulVariantsHint => 'Ha több variánst hozol létre, minden játékos eldöntheti mihez csatlakozik.';

  @override
  String get simulClockHint => 'Fisher óra beállítás. Minél több játékossal játszol, annál több időre lesz szükség';

  @override
  String get simulAddExtraTime => 'Plusz időt adhatsz az órához, hogy a szimultán könnyebb legyen.';

  @override
  String get extraClockTimeForHost => 'Extra clock time for the host:';

  @override
  String get simulAddExtraTimePerPlayer => 'A beállított idő hozzáadása az órádhoz minden szimultánhoz csatlakozó játékos után.';

  @override
  String get simulHostExtraTimePerPlayer => 'Játékosonként extra idő az órához';

  @override
  String get lichessTournaments => 'Lichess versenyek';

  @override
  String get tournamentFAQ => 'Aréna verseny GYIK';

  @override
  String get timeBeforeTournamentStarts => 'Kezdés ennyi perc múlva';

  @override
  String get averageCentipawnLoss => 'Átlagos gyalogveszteség';

  @override
  String get accuracy => 'Pontosság';

  @override
  String get keyboardShortcuts => 'Billentyű kombinációk';

  @override
  String get keyMoveBackwardOrForward => 'lépj előre/hátra';

  @override
  String get keyGoToStartOrEnd => 'menjen az elejére/végére';

  @override
  String get keyGoToPreviousOrNextLine => 'go to previous/next line';

  @override
  String get keyCycleSelectedVariation => 'A választott változatok váltogatása';

  @override
  String get keyShowOrHideComments => 'kommentek megjelenítése/elrejtése';

  @override
  String get keyShowOrHideCurrentVariation => 'show/hide current variation';

  @override
  String get keyEnterOrExitVariation => 'ki/belépés változatba';

  @override
  String get keyPreviousBranch => 'Előző elágazás';

  @override
  String get keyNextBranch => 'Következő elágazás';

  @override
  String get toggleVariationArrows => 'Változatnyilak ki-be';

  @override
  String get cyclePreviousOrNextVariation => 'Az előző/következő változatok váltogatása';

  @override
  String get toggleGlyphAnnotations => 'Lépésjegyzetek ki-be';

  @override
  String get togglePositionAnnotations => 'Helyzetelemzések ki-be';

  @override
  String get toggleObservationAnnotations => 'Helyzetelemzések ki-be';

  @override
  String get variationArrowsInfo => 'A változatnyilakkal a lépéslista használata nélkül is navigálhatsz.';

  @override
  String get playSelectedMove => 'játszd a kijelölt lépést';

  @override
  String get newTournament => 'Új torna';

  @override
  String get tournamentHomeTitle => 'A sakk bajnokságokban lehetőség van különböző időbeállítások és változatok beállítására';

  @override
  String get tournamentHomeDescription => 'Vegyél részt pörgős versenyeken! Csatlakozz hivatalos versenyekhez, vagy hozz létre egyet saját magad. Bullet, Blitz, Hagyományos, Chess960, King of the Hill, Threecheck és sok más lehetőség elérhető, hogy minél jobban élvezd a sakkot.';

  @override
  String get tournamentNotFound => 'A verseny nem található';

  @override
  String get tournamentDoesNotExist => 'Ez a torna nem létezik.';

  @override
  String get tournamentMayHaveBeenCanceled => 'A versenyt törölték, mivel az összes játékos kilépett, mielőtt elkezdődött volna.';

  @override
  String get returnToTournamentsHomepage => 'Térj vissza a torna oldalára';

  @override
  String weeklyPerfTypeRatingDistribution(String param) {
    return 'Az e havi $param pontszámok eloszlása';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'A te $param1 pontszámod $param2.';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'Jobb vagy, mint a $param2 játékosok $param1-a.';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 jobb, mint a $param3 játékosok $param2-a.';
  }

  @override
  String betterThanPercentPlayers(String param1, String param2) {
    return 'Jobb vagy, mint a $param2 játékosok $param1 -a';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'Még nincs meghatározott $param pontszámod.';
  }

  @override
  String get yourRating => 'Értékszámod';

  @override
  String get cumulative => 'Összesített';

  @override
  String get glicko2Rating => 'Glicko-2 pontszám';

  @override
  String get checkYourEmail => 'Ellenőrizd az email fiókod.';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'Küldtünk neked egy email-t. A fiókod aktiválásához kattints az email-ben lévő linkre.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'Ha nem látod az email-t, ellenőrizd, hogy nincs-e a szemetes, a spam vagy a közösségi mappában, vagy egyéb mappákban.';

  @override
  String get ifYouDoNotGetTheEmail => 'Ha 5 percen belül nem kapod meg az emailt:';

  @override
  String get checkAllEmailFolders => 'Ellenőrizd az összes levélszemét-, spam- és egyéb mappát';

  @override
  String verifyYourAddress(String param) {
    return 'Ellenőrizd, hogy a(z) $param valóban a te email-címed';
  }

  @override
  String weHaveSentYouAnEmailTo(String param) {
    return 'Üzenetet küldtünk a(z) $param e-mail-címre.\nJelszavad megváltoztatásához kattints az üzenetben lévő linkre.';
  }

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return 'A regisztrációval elfogadod a $param-t.';
  }

  @override
  String readAboutOur(String param) {
    return 'Itt olvashatók az $param.';
  }

  @override
  String get networkLagBetweenYouAndLichess => 'Hálózati késleltetés a számítógéped és a Lichess szervere között';

  @override
  String get timeToProcessAMoveOnLichessServer => 'Az az idő, amíg a Lichess szerver egy lépést feldolgoz';

  @override
  String get downloadAnnotated => 'Letöltés elemzéssel';

  @override
  String get downloadRaw => 'Letöltés elemzés nélkül';

  @override
  String get downloadImported => 'Importált PGN letöltése';

  @override
  String get downloadMyGames => 'Download my games';

  @override
  String get downloadAllGames => 'Összes játszma letöltése';

  @override
  String get downloadResults => 'Download results';

  @override
  String get crosstable => 'Eredménytábla';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => 'Görgess az egérgörgővel a tábla felett, hogy láthasd lépéseket.';

  @override
  String get scrollOverComputerVariationsToPreviewThem => 'Vidd a kurzort a számítógép variációk fölé az előnézethez.';

  @override
  String get analysisShapesHowTo => 'Shift-kattintva vagy jobb egérgombbal rajzolhatsz karikákat és nyilakat a táblára';

  @override
  String get primaryColorArrowsHowTo => 'Ctrl vagy shift = piros; command, alt, vagy meta = kék; egy billentyű mindegyikből = sárga.';

  @override
  String get letOtherPlayersMessageYou => 'Mások küldhetnek neked üzenetet';

  @override
  String get receiveForumNotifications => 'Értesítést kérek, ha megemlítenek a fórumban';

  @override
  String get shareYourInsightsData => 'Éleslátó adatbepillantás megosztása másokkal';

  @override
  String get withNobody => 'Senkivel';

  @override
  String get withFriends => 'Barátokkal';

  @override
  String get withEverybody => 'Mindenkivel';

  @override
  String get kidMode => 'Gyereküzemmód';

  @override
  String get kidModeIsEnabled => 'Gyermek mód aktiválva van.';

  @override
  String get kidModeExplanation => 'A Gyereküzemmód a biztonságról szól. A mód bekapcsolásával az összes kommunikáció megszűnik a többi játékossal, így megvédheted a gyermekeid vagy a diákjaid a többi felhasználó elől.';

  @override
  String inKidModeTheLichessLogoGetsIconX(String param) {
    return 'Gyereküzemmódban a Lichess logón megjelenik egy $param ikon, így tudhatod, hogy gyermekeid biztonságos felületen játszanak.';
  }

  @override
  String get askYourChessTeacherAboutLiftingKidMode => 'A felhasználói fiókodat a tanárod felügyeli. Kérd meg, hogy inaktiválja a gyerek módot.';

  @override
  String get enableKidMode => 'Gyereküzemmód bekapcsolása';

  @override
  String get disableKidMode => 'Gyereküzemmód kikapcsolása';

  @override
  String get security => 'Biztonság';

  @override
  String activeSessionsDescription(String param1, String param2) {
    return 'This is a list of devices and applications that are logged into your account. If you notice any suspicious activity, make sure to <a href=\'$param1\'>check your recovery email address</a> and <a href=\'$param2\'>change your password</a>.';
  }

  @override
  String get sessions => 'Munkamenetek';

  @override
  String get revokeAllSessions => 'eltávolíthatod az összes eszközt';

  @override
  String get playChessEverywhere => 'Sakkozz bárhol!';

  @override
  String get everybodyGetsAllFeaturesForFree => 'Az összes funkció ingyenes, mindenki számára';

  @override
  String get viewTheSolution => 'Megoldás megtekintése';

  @override
  String get noChallenges => 'Nincs kihívás.';

  @override
  String get browserNotificationsDenied => 'Notification popups disabled by browser setting';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 létrehozta a $param2-t';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 csatlakozott a ${param2}hoz';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1 kedvel egy tanulmányt: $param2';
  }

  @override
  String get like => 'Like';

  @override
  String get liked => 'Liked';

  @override
  String get quickPairing => 'Gyors játszma';

  @override
  String get lobby => 'Lobbi';

  @override
  String get anonymous => 'Névtelen';

  @override
  String yourScore(String param) {
    return 'A te eredményed: $param';
  }

  @override
  String get language => 'Nyelv';

  @override
  String get allLanguages => 'Minden nyelv';

  @override
  String get background => 'Háttér';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Világos';

  @override
  String get dark => 'Sötét';

  @override
  String get picture => 'Picture';

  @override
  String get deviceTheme => 'Operációs rendszer';

  @override
  String get roundness => 'Roundness';

  @override
  String get backgroundImage => 'Background image';

  @override
  String get backgroundImageUrl => 'Háttérkép URL címe:';

  @override
  String get imageOpacity => 'Image opacity';

  @override
  String get board => 'Sakktábla';

  @override
  String get size => 'Méret';

  @override
  String get opacity => 'Átlátszóság';

  @override
  String get brightness => 'Fényerő';

  @override
  String get contrast => 'Kontraszt';

  @override
  String get hue => 'Árnyalat';

  @override
  String get boardReset => 'Színek visszaállítása az alapértékre';

  @override
  String get pieceSet => 'Figurakészlet';

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get embedInYourWebsite => 'Beágyazás weboldalba';

  @override
  String get usernameAlreadyUsed => 'Ez a felhasználónév már foglalt, kérjük válassz másikat.';

  @override
  String get usernamePrefixInvalid => 'A felhasználói névnek betűvel kell kezdődnie.';

  @override
  String get usernameSuffixInvalid => 'A felhasználói névnek betűvel vagy számmal kell végződnie.';

  @override
  String get usernameCharsInvalid => 'A felhasználói névben nem szerepelhet más mint betűk, számok, aláhúzás- és kötőjel.';

  @override
  String get usernameUnacceptable => 'A felhasználói név nem megfelelő.';

  @override
  String get playChessInStyle => 'Sakkozz stílusosan';

  @override
  String get chessBasics => 'A sakk alapjai';

  @override
  String get coaches => 'Edzők';

  @override
  String get invalidPgn => 'Hibás PGN';

  @override
  String get invalidFen => 'Hibás FEN';

  @override
  String get custom => 'Egyéni';

  @override
  String get notifications => 'Értesítések';

  @override
  String notificationsX(String param1) {
    return 'Értesítések: $param1';
  }

  @override
  String perfRatingLabel(String param) {
    return 'Rating: $param.';
  }

  @override
  String yourRatingIsX(String param) {
    return 'Értékszámod $param';
  }

  @override
  String get practiceWithComputer => 'Gyakorlás a géppel';

  @override
  String anotherWasX(String param) {
    return 'Ez is jó lett volna: $param';
  }

  @override
  String bestWasX(String param) {
    return 'Legjobb lépés: $param';
  }

  @override
  String get youBrowsedAway => 'Elnavigáltál';

  @override
  String get resumePractice => 'Gyakorlás folytatása';

  @override
  String get drawByFiftyMoves => 'Az 50 lépéses szabály értelmében a játszma döntetlen.';

  @override
  String get theGameIsADraw => 'A játék döntetlen.';

  @override
  String get computerThinking => 'A gép gondolkodik...';

  @override
  String get seeBestMove => 'A legjobb lépés mutatása';

  @override
  String get hideBestMove => 'A legjobb lépés elrejtése';

  @override
  String get getAHint => 'Tipp kérése';

  @override
  String get evaluatingYourMove => 'Lépés értékelése ...';

  @override
  String get whiteWinsGame => 'Világos nyert';

  @override
  String get blackWinsGame => 'Sötét nyert';

  @override
  String get learnFromYourMistakes => 'Tanulj a hibáidból';

  @override
  String get learnFromThisMistake => 'Tanulok a hibámból';

  @override
  String get skipThisMove => 'Lépés kihagyása';

  @override
  String get next => 'Tovább';

  @override
  String xWasPlayed(String param) {
    return 'lépés: $param';
  }

  @override
  String get findBetterMoveForWhite => 'Találj egy jobb lépést világossal';

  @override
  String get findBetterMoveForBlack => 'Találj egy jobb lépést sötéttel';

  @override
  String get resumeLearning => 'Tanulás folytatása';

  @override
  String get youCanDoBetter => 'Van jobb lépés is';

  @override
  String get tryAnotherMoveForWhite => 'Próbálj mást lépni világossal';

  @override
  String get tryAnotherMoveForBlack => 'Próbálj mást lépni feketével';

  @override
  String get solution => 'Megoldás';

  @override
  String get waitingForAnalysis => 'Készül az analízis';

  @override
  String get noMistakesFoundForWhite => 'Nem talált hibát világos játékában';

  @override
  String get noMistakesFoundForBlack => 'Nem talált hibát sötét játékában';

  @override
  String get doneReviewingWhiteMistakes => 'Világos hibáinak elemzése befejeződött';

  @override
  String get doneReviewingBlackMistakes => 'Sötét hibáinak elemzése befejeződött';

  @override
  String get doItAgain => 'Újra';

  @override
  String get reviewWhiteMistakes => 'Világos hibáinak áttekintése';

  @override
  String get reviewBlackMistakes => 'Sötét hibáinak áttekintése';

  @override
  String get advantage => 'Előny';

  @override
  String get opening => 'Megnyitás';

  @override
  String get middlegame => 'Középjáték';

  @override
  String get endgame => 'Végjáték';

  @override
  String get conditionalPremoves => 'Feltételes előre megadott lépések';

  @override
  String get addCurrentVariation => 'Változat hozzáadása';

  @override
  String get playVariationToCreateConditionalPremoves => 'Egy változat megjátszásával, hozzáadható feltételes előre megadott lépés';

  @override
  String get noConditionalPremoves => 'Nincs feltételes előre megadott lépés';

  @override
  String playX(String param) {
    return '$param megjátszása';
  }

  @override
  String challengeX(String param) {
    return '$param kihívása';
  }

  @override
  String get showUnreadLichessMessage => 'Üzeneted jött Lichesstől!';

  @override
  String get readTheMessage => 'Read the message';

  @override
  String get sorry => 'Sajnáljuk';

  @override
  String get weHadToTimeYouOutForAWhile => 'Kénytelenek vagyunk egy kis időre kizárni.';

  @override
  String get why => 'Miért?';

  @override
  String get pleasantChessExperience => 'Célunk mindenki számára jó felhasználói élményt biztosítani.';

  @override
  String get goodPractice => 'Ennek érdekében minden játékosnak követnie kell megfelelő magatartást.';

  @override
  String get potentialProblem => 'Akkor mutatjuk ezt az üzenetet, ha potenciális problémát észlelünk.';

  @override
  String get howToAvoidThis => 'Hogyan kerülhető el mindez?';

  @override
  String get playEveryGame => 'Játssz végig minden megkezdett partit.';

  @override
  String get tryToWin => 'Minden játszmát próbálj megnyerni, vagy legalább döntetlent kihozni.';

  @override
  String get resignLostGames => 'Az elveszett játszmákat add fel (ne hagyd lejárni az időt).';

  @override
  String get temporaryInconvenience => 'Elnézést kérünk az átmeneti kellemetlenségért';

  @override
  String get wishYouGreatGames => 'és további sok jó játékot kívánunk a lichess.org-on.';

  @override
  String get thankYouForReading => 'Köszönjük, hogy elolvastad!';

  @override
  String get lifetimeScore => 'Mindenkori pontszám';

  @override
  String get currentMatchScore => 'Jelenlegi pontszám';

  @override
  String get agreementAssistance => 'Elfogadom, hogy játék közben soha semmilyen segítséget (sakkprogram, könyv, adatbázis vagy másik személy) nem használok fel.';

  @override
  String get agreementNice => 'Elfogadom, hogy tisztelettudó leszek a többi játékossal szemben.';

  @override
  String agreementMultipleAccounts(String param) {
    return 'Beleegyezem, hogy nem fogok egynél több felhasználói fiókot létrehozni (kivéve a $param között ismertetett okok miatt).';
  }

  @override
  String get searchOrStartNewDiscussion => 'Keresés, vagy új beszélgetés indítása';

  @override
  String get edit => 'Szerkeszt';

  @override
  String get ultraBullet => 'UltraBullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Blitz';

  @override
  String get rapid => 'Rapid';

  @override
  String get classical => 'Klasszikus';

  @override
  String get ultraBulletDesc => 'Rendkívül gyors játszmák: kevesebb, mint 30 másodperc';

  @override
  String get bulletDesc => 'Nagyon gyors játszmák: kevesebb, mint 3 perc';

  @override
  String get blitzDesc => 'Gyors játszmák: 3 és 8 perc között';

  @override
  String get rapidDesc => 'Rapid játszmák: 8 és 25 perc között';

  @override
  String get classicalDesc => 'Klasszikus játszmák: 25 perc vagy több';

  @override
  String get correspondenceDesc => 'Levelező játszmák: egy vagy több nap lépésenként';

  @override
  String get puzzleDesc => 'Taktikai edző';

  @override
  String get important => 'Fontos';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'A kérdésedre talán megtalálod a választ a $param1';
  }

  @override
  String get inTheFAQ => 'GY.I.K. oldalon.';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return 'Felhasználó jelentése csalás vagy nem megfelelő magatartás miatt $param1';
  }

  @override
  String get useTheReportForm => 'ezen az oldalon';

  @override
  String toRequestSupport(String param1) {
    return 'Segítségért $param1';
  }

  @override
  String get tryTheContactPage => 'lépjen velünk kapcsolatba';

  @override
  String makeSureToRead(String param1) {
    return 'Olvasd el $param1';
  }

  @override
  String get theForumEtiquette => 'a fórum etikettet';

  @override
  String get pleaseBeNiceInTheForum => 'Please be nice in the forum.';

  @override
  String get thisTopicIsArchived => 'Ezt a témát archiváltuk, ezért nem lehet már hozzászólni.';

  @override
  String joinTheTeamXToPost(String param1) {
    return 'Csatlakozz $param1 csapathoz, hogy írhass ebbe a fórumba';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 csapat';
  }

  @override
  String get youCannotPostYetPlaySomeGames => 'Még nem írhatsz a fórumokba. Játssz néhány partit!';

  @override
  String get subscribe => 'Feliratkozás';

  @override
  String get unsubscribe => 'Leiratkozás';

  @override
  String mentionedYouInX(String param1) {
    return 'megemlített itt: \"$param1\".';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1 megemlített itt: \"$param2\".';
  }

  @override
  String invitedYouToX(String param1) {
    return 'meghívott ide: \"$param1\".';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1 meghívott ide: \"$param2\".';
  }

  @override
  String get youAreNowPartOfTeam => 'Most már a csapat tagja vagy.';

  @override
  String youHaveJoinedTeamX(String param1) {
    return 'Csatlakoztál ide: \"$param1\".';
  }

  @override
  String get congratsYouWon => 'Gratulálunk, nyertél!';

  @override
  String gameVsX(String param1) {
    return 'Játszma $param1 ellen';
  }

  @override
  String resVsX(String param1, String param2) {
    return '$param1 $param2 ellen';
  }

  @override
  String get lostAgainstTOSViolator => 'Vesztettél valaki ellen, aki megszegte a Lichess szabályait';

  @override
  String refundXpointsTimeControlY(String param1, String param2) {
    return 'Visszakaptál $param1 $param2 pontot.';
  }

  @override
  String get timeAlmostUp => 'Hamarosan lejár az idő!';

  @override
  String get clickToRevealEmailAddress => '[Kattints az email cím megtekintéséhez]';

  @override
  String get download => 'Letöltés';

  @override
  String get coachManager => 'Edzői vezérlőpult';

  @override
  String get streamerManager => 'Közvetítői vezérlőpult';

  @override
  String get cancelTournament => 'Versenykiírás törlése';

  @override
  String get tournDescription => 'Verseny leírása';

  @override
  String get tournDescriptionHelp => 'Bármi különleges amit a résztvevőkkel közölnél? Próbáld rövidre fogni. Markdown linkek elérhetőek: [name](https://url)';

  @override
  String get ratedFormHelp => 'Rangsorolt játszmák amik\nbefolyásolják a játékosok értékszámát';

  @override
  String get onlyMembersOfTeam => 'Kizárólag csapattagoknak';

  @override
  String get noRestriction => 'Korlátozás nélkül';

  @override
  String get minimumRatedGames => 'Legkevesebb értékelt játszma';

  @override
  String get minimumAccountAge => 'Minimum account age';

  @override
  String get titledPlayersBypassRestriction => 'Titled players bypass this restriction.';

  @override
  String get minimumRating => 'Legalacsonyabb értékszám';

  @override
  String get maximumWeeklyRating => 'Legmagasabb heti értékszám';

  @override
  String positionInputHelp(String param) {
    return 'Illessz be egy FEN sort, hogy minden játszma adott állásból induljon.\nCsak hagyományos játszmákkal működik, variánsokkal nem.\nHasználhatod a $param a FEN készítésére, azt illeszd be ide.\nHagyd üresen és a játszmák a kezdőállásból indulnak.';
  }

  @override
  String get cancelSimul => 'Szimultán törlése';

  @override
  String get simulHostcolor => 'Szimultánt adó színe minden játszmában';

  @override
  String get estimatedStart => 'Kezdés becsült ideje';

  @override
  String simulFeatured(String param) {
    return 'Közzététel $param';
  }

  @override
  String simulFeaturedHelp(String param) {
    return 'Szimultán közzététele $param oldalon. Kapcsold ki privát szimultánhoz.';
  }

  @override
  String get simulDescription => 'Szimultán leírása';

  @override
  String get simulDescriptionHelp => 'Van bármi amit elmondanál a résztvevőknek?';

  @override
  String youCanFormatTextUsing(String param) {
    return 'You can format text using $param.';
  }

  @override
  String get embedsAvailable => 'Illeszd be a játék vagy a tanulmány URL-jét a beágyazáshoz.';

  @override
  String get inYourLocalTimezone => 'Saját időzónád szerint';

  @override
  String get tournChat => 'Verseny csevegő';

  @override
  String get noChat => 'Nincs csevegő';

  @override
  String get onlyTeamLeaders => 'Csak csapatvezetőknek';

  @override
  String get onlyTeamMembers => 'Csak csapattagoknak';

  @override
  String get moveListNavigation => 'Move list navigation';

  @override
  String get mouseTricks => 'Trükkök az egérrel';

  @override
  String get toggleLocalAnalysis => 'Helyi számítógépes elemzés engedélyezése';

  @override
  String get toggleAllAnalysis => 'Összes számítógépes elemzés engedélyezése';

  @override
  String get playComputerMove => 'Számítógép szerinti legjobb lépés megjátszása';

  @override
  String get analysisOptions => 'Elemzés beállításai';

  @override
  String get focusChat => 'Fókusz a csevegőre';

  @override
  String get showHelpDialog => 'Mutasd ezt a súgót';

  @override
  String get reopenYourAccount => 'Fiók újranyitása';

  @override
  String get reopenYourAccountDescription => 'Ha bezártad a fiókod, de meggondoltad magad, visszaszerezheted a fiókod.';

  @override
  String get emailAssociatedToaccount => 'A fiókhoz rendelt email cím';

  @override
  String get sentEmailWithLink => 'Küldtünk neked egy linket e-mailben.';

  @override
  String get tournamentEntryCode => 'Verseny belépési kód';

  @override
  String get hangOn => 'Várj csak!';

  @override
  String gameInProgress(String param) {
    return 'Van egy folyamatban lévő játszmád $param ellen.';
  }

  @override
  String get abortTheGame => 'Játszma elvetése';

  @override
  String get resignTheGame => 'Játszma feladása';

  @override
  String get youCantStartNewGame => 'You can\'t start a new game while it\'s your turn.';

  @override
  String get since => 'Ettől';

  @override
  String get until => 'Eddig';

  @override
  String get lichessDbExplanation => 'A Lichess játékosok értékelt játszmáiból összeállítva';

  @override
  String get switchSides => 'Oldal megfordítása';

  @override
  String get closingAccountWithdrawAppeal => 'A fiókod lezárása visszavonja a fellebbezésed';

  @override
  String get ourEventTips => 'Tippjeink események szervezéséhez';

  @override
  String get instructions => 'Használati útmutató';

  @override
  String get showMeEverything => 'Az összes parancs megjelenítése';

  @override
  String get lichessPatronInfo => 'Lichess is a charity and entirely free/libre open source software. We depend on user donations to support our operating costs, development, and content. Without our generous community, we would not be able to keep the site running. Thank you for joining us!';

  @override
  String get nothingToSeeHere => 'Itt nincs semmi látnivaló jelenleg.';

  @override
  String get stats => 'Statisztikák';

  @override
  String get accessibility => 'Hozzáférhetőség';

  @override
  String get enableBlindMode => 'Vak mód bekapcsolása';

  @override
  String get disableBlindMode => 'Vak mód kikapcsolása';

  @override
  String get copyToClipboard => 'Másold vágólapra';

  @override
  String get online => 'online';

  @override
  String get offline => 'offline';

  @override
  String get search => 'Keresés';

  @override
  String get clearSearch => 'Keresési előzmények törlése';

  @override
  String searchInX(String param) {
    return 'Search in \"$param\"';
  }

  @override
  String thereAreNoResultsForX(String param) {
    return 'Nincs találat a következőre: \"$param\"';
  }

  @override
  String get tags => 'Címkék';

  @override
  String get enPassant => 'En passant';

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
      other: 'Az ellenfeled elhagyta a játékot, $count másodperc múlva győzelmet igényelhetsz.',
      one: 'Az ellenfeled elhagyta a játékot, $count másodperc múlva győzelmet igényelhetsz.',
    );
    return '$_temp0';
  }

  @override
  String mateInXHalfMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Matt $count féllépésben',
      one: 'Matt $count féllépésben',
    );
    return '$_temp0';
  }

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Súlyos hiba',
      one: '$count Súlyos hiba',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hiba',
      one: '$count Hiba',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pontatlanság',
      one: '$count Pontatlanság',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count játékos',
      one: '$count játékos',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count játszma',
      one: '$count játszma',
    );
    return '$_temp0';
  }

  @override
  String ratingXOverYGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pontszám $param2 játszma alapján',
      one: '$count pontszám $param2 játszma alapján',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kedvenc',
      one: '$count kedvenc',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nap',
      one: '$count nap',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count óra',
      one: '$count óra',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perc',
      one: '$count perc',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A helyezés $count percenként frissül',
      one: 'A helyezés percenként frissül',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count feladvány',
      one: '$count feladvány',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count játék veled',
      one: '$count játszma veled',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rangsorolt',
      one: '$count rangsorolt',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count győzelem',
      one: '$count győzelem',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vereség',
      one: '$count vereség',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count döntetlen',
      one: '$count döntetlen',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folyamatban',
      one: '$count folyamatban',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adj $count másodpercet',
      one: 'Adj $count másodpercet',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versenypont',
      one: '$count versenypont',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tanulmány',
      one: '$count tanulmány',
    );
    return '$_temp0';
  }

  @override
  String nbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count szimultán',
      one: '$count szimultán',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count értékelt játszma',
      one: '≥ $count értékelt játszma',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count értékelt $param2 játszma',
      one: '≥ $count értékelt $param2 játszma',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Még $count további $param2 rangsorolt játszma szükséges',
      one: 'Még $count további $param2 rangsorolt játszma szükséges',
    );
    return '$_temp0';
  }

  @override
  String needNbMoreGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Még $count további rangsorolt játszma szükséges',
      one: 'Még $count további rangsorolt játszma szükséges',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Importált játszma',
      one: '$count importált játszma',
    );
    return '$_temp0';
  }

  @override
  String nbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barát online',
      one: '$count barát online',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count követő',
      one: '$count követő',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count követve',
      one: '$count követve',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count játszma fut',
      one: '$count játszma fut',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Legfeljebb $count karakter.',
      one: 'Legfeljebb $count karakter.',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letiltott játékos',
      one: '$count letiltott játékos',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fórumbejegyzés',
      one: '$count fórumbejegyzés',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisWeek(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 játékos ezen a héten.',
      one: '$count $param2 játékos ezen a héten.',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elérhető $count nyelven',
      one: 'Elérhető $count nyelven',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count másodperc a kezdőlépés megtételére',
      one: '$count másodperc a kezdőlépés megtételére',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count másodperc',
      one: '$count másodperc',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'és $count változat mentése',
      one: 'és $count változat mentése',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => 'Lépj a kezdéshez';

  @override
  String get stormYouPlayTheWhitePiecesInAllPuzzles => 'Világossal játszol az összes feladványban';

  @override
  String get stormYouPlayTheBlackPiecesInAllPuzzles => 'Sötéttel játszol az összes feladványban';

  @override
  String get stormPuzzlesSolved => 'megoldott feladványok';

  @override
  String get stormNewDailyHighscore => 'Új napi rekord!';

  @override
  String get stormNewWeeklyHighscore => 'Új heti rekord!';

  @override
  String get stormNewMonthlyHighscore => 'Új havi rekord!';

  @override
  String get stormNewAllTimeHighscore => 'Új abszolút rekord!';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return 'Az előző rekordod $param volt';
  }

  @override
  String get stormPlayAgain => 'Játssz újra';

  @override
  String stormHighscoreX(String param) {
    return 'Rekord: $param';
  }

  @override
  String get stormScore => 'Pontszám';

  @override
  String get stormMoves => 'Lépések';

  @override
  String get stormAccuracy => 'Pontosság';

  @override
  String get stormCombo => 'Széria';

  @override
  String get stormTime => 'Idő';

  @override
  String get stormTimePerMove => 'Idő lépésenként';

  @override
  String get stormHighestSolved => 'Legnehezebb megoldott';

  @override
  String get stormPuzzlesPlayed => 'Játszott feladványok';

  @override
  String get stormNewRun => 'Új futam (gyorsbill.: Szóköz)';

  @override
  String get stormEndRun => 'Futam vége (gyorsbillentyű: Enter)';

  @override
  String get stormHighscores => 'Rekordok';

  @override
  String get stormViewBestRuns => 'Legjobb futamok';

  @override
  String get stormBestRunOfDay => 'Napi legjobb futam';

  @override
  String get stormRuns => 'Futamok';

  @override
  String get stormGetReady => 'Felkészülni!';

  @override
  String get stormWaitingForMorePlayers => 'További játékosok csatlakozására várunk...';

  @override
  String get stormRaceComplete => 'Vége a versenynek!';

  @override
  String get stormSpectating => 'Megfigyelés';

  @override
  String get stormJoinTheRace => 'Csatlakozz a versenyhez!';

  @override
  String get stormStartTheRace => 'Kezdés';

  @override
  String stormYourRankX(String param) {
    return 'Helyezésed: $param';
  }

  @override
  String get stormWaitForRematch => 'Várj az újrajátszásig';

  @override
  String get stormNextRace => 'Következő futam';

  @override
  String get stormJoinRematch => 'Csatlakozás';

  @override
  String get stormWaitingToStart => 'Várakozás a kezdésig';

  @override
  String get stormCreateNewGame => 'Új játék létrehozása';

  @override
  String get stormJoinPublicRace => 'Csatlakozás egy nyilvános versenyhez';

  @override
  String get stormRaceYourFriends => 'Versenyezz a barátaiddal';

  @override
  String get stormSkip => 'kihagy';

  @override
  String get stormSkipHelp => 'Kihagyhatsz egy lépést versenyenként:';

  @override
  String get stormSkipExplanation => 'Ugord át ezt a lépést a szériád megőrzéséhez! Egy menetben csak egyszer működik.';

  @override
  String get stormFailedPuzzles => 'Sikertelen feladványok';

  @override
  String get stormSlowPuzzles => 'Lassú megfejtések';

  @override
  String get stormSkippedPuzzle => 'Kihagyott feladvány';

  @override
  String get stormThisWeek => 'Ezen a héten';

  @override
  String get stormThisMonth => 'Ebben a hónapban';

  @override
  String get stormAllTime => 'Mindenkori';

  @override
  String get stormClickToReload => 'Kattints az újratöltéshez';

  @override
  String get stormThisRunHasExpired => 'Ez a futam lejárt!';

  @override
  String get stormThisRunWasOpenedInAnotherTab => 'Ez a futam egy másik lapon nyílt meg!';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count futam',
      one: '1 futam',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 futamot játszott',
      one: 'Egy $param2 futamot játszott',
    );
    return '$_temp0';
  }

  @override
  String get streamerLichessStreamers => 'Lichess streamerek';

  @override
  String get studyPrivate => 'Privát';

  @override
  String get studyMyStudies => 'Tanulmányaim';

  @override
  String get studyStudiesIContributeTo => 'Tanulmányaim szerkesztőként';

  @override
  String get studyMyPublicStudies => 'Nyilvános tanulmányaim';

  @override
  String get studyMyPrivateStudies => 'Saját tanulmányaim';

  @override
  String get studyMyFavoriteStudies => 'Kedvenc tanulmányaim';

  @override
  String get studyWhatAreStudies => 'Mik azok a tanulmányok?';

  @override
  String get studyAllStudies => 'Összes tanulmány';

  @override
  String studyStudiesCreatedByX(String param) {
    return '$param tanulmányai';
  }

  @override
  String get studyNoneYet => 'Nincs még ilyen tanulmány.';

  @override
  String get studyHot => 'Felkapott';

  @override
  String get studyDateAddedNewest => 'Adatok hozzáadva (újabbak elöl)';

  @override
  String get studyDateAddedOldest => 'Hozzáadva (legrégebbi)';

  @override
  String get studyRecentlyUpdated => 'Legutóbb frissítve';

  @override
  String get studyMostPopular => 'Legnépszerűbb';

  @override
  String get studyAlphabetical => 'Betűrendben';

  @override
  String get studyRelevant => 'Releváns';

  @override
  String get studyAddNewChapter => 'Új fejezet hozzáadása';

  @override
  String get studyAddMembers => 'Tagok hozzáadása';

  @override
  String get studyInviteToTheStudy => 'Meghívás a tanulmányba';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'Csak olyan ismerőst hívj meg, aki szeretne részt venni a tanulmány készítésében.';

  @override
  String get studySearchByUsername => 'Keresés felhasználónév alapján';

  @override
  String get studySpectator => 'Néző';

  @override
  String get studyContributor => 'Szerkesztő';

  @override
  String get studyRemove => 'Remove';

  @override
  String get studyLeaveTheStudy => 'Tanulmány elhagyása';

  @override
  String get studyYouAreNowAContributor => 'Szerkesztő lettél';

  @override
  String get studyYouAreNowASpectator => 'Néző lettél';

  @override
  String get studyPgnTags => 'PGN címkék';

  @override
  String get studyLike => 'Tetszik';

  @override
  String get studyNewTag => 'Új címke';

  @override
  String get studyCommentThisPosition => 'Megjegyzés ehhez az álláshoz';

  @override
  String get studyCommentThisMove => 'Megjegyzés ehhez a lépéshez';

  @override
  String get studyAnnotateWithGlyphs => 'Lépések megjelölése';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => 'A fejezet túl rövid számítógépes elemzéshez.';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'Csak a tanulmány szerkesztői kérhetnek számítógépes elemzést.';

  @override
  String get studyMakeSureTheChapterIsComplete => 'Ellenőrizd, hogy a fejezet elkészült-e. Csak egyszer kérhető számítógépes elemzés.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'Minden szinkronizált tag ugyanazt az állást látja';

  @override
  String get studyShareChanges => 'A módosítások láthatóak a nézők számára, és mentésre kerülnek a szerveren';

  @override
  String get studyPlaying => 'Folyamatban';

  @override
  String get studyShowResults => 'Eredmények';

  @override
  String get studyShowEvalBar => 'Állásértékelő oldaljelzés';

  @override
  String get studyNext => 'Következő';

  @override
  String get studyShareAndExport => 'Megosztás és exportálás';

  @override
  String get studyCloneStudy => 'Klónozás';

  @override
  String get studyStudyPgn => 'PGN a tanulmányról';

  @override
  String get studyChapterPgn => 'Fejezet PGN';

  @override
  String get studyCopyChapterPgn => 'PGN másolása';

  @override
  String get studyCopyRawChapterPgn => 'Eredeti PGN másolása';

  @override
  String get studyDownloadGame => 'Játszma letöltése';

  @override
  String get studyStudyUrl => 'Tanulmány URL';

  @override
  String get studyCurrentChapterUrl => 'URL erre a fejezetre';

  @override
  String get studyPasteToEmbedChapterInForumOrBlog => 'You can paste this in the forum or your Lichess blog to embed the chapter.';

  @override
  String get studyStartAtInitialPosition => 'Kezdés a kiinduló állásból';

  @override
  String studyStartAtX(String param) {
    return 'Kezdés innen: $param';
  }

  @override
  String get studyEmbedInYourWebsite => 'Beágyazás saját weboldalba';

  @override
  String get studyReadMoreAboutEmbedding => 'A beágyazásról bővebben';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'Csak nyilvános tanulmányokat lehet beágyazni!';

  @override
  String get studyOpen => 'Megnyitás';

  @override
  String studyXBroughtToYouByY(String param1, String param2) {
    return '$param1, a $param2 jóvoltából';
  }

  @override
  String get studyStudyNotFound => 'Tanulmány nem található';

  @override
  String get studyEditChapter => 'Fejezet szerkesztése';

  @override
  String get studyNewChapter => 'Új fejezet';

  @override
  String studyImportFromChapterX(String param) {
    return 'Importálás innen: $param';
  }

  @override
  String get studyOrientation => 'Szemszög';

  @override
  String get studyAnalysisMode => 'Elemzés típusa';

  @override
  String get studyPinnedChapterComment => 'Rögzített megjegyzés a fejezethez';

  @override
  String get studySaveChapter => 'Fejezet mentése';

  @override
  String get studyClearAnnotations => 'Megjegyzések törlése';

  @override
  String get studyClearVariations => 'Változatok törlése';

  @override
  String get studyDeleteChapter => 'Fejezet törlése';

  @override
  String get studyDeleteThisChapter => 'Törlöd a fejezetet? Ezt nem lehet visszavonni!';

  @override
  String get studyClearAllCommentsInThisChapter => 'Minden megjegyzés, lépésjelölés és rajz törlése a fejezetből';

  @override
  String get studyRightUnderTheBoard => 'Közvetlenül a tábla alatt';

  @override
  String get studyNoPinnedComment => 'Nincs';

  @override
  String get studyNormalAnalysis => 'Normál elemzés';

  @override
  String get studyHideNextMoves => 'Következő lépések elrejtése';

  @override
  String get studyInteractiveLesson => 'Interaktív lecke';

  @override
  String studyChapterX(String param) {
    return '$param. fejezet';
  }

  @override
  String get studyEmpty => 'Üres';

  @override
  String get studyStartFromInitialPosition => 'Kezdés az alapállásból';

  @override
  String get studyEditor => 'Szerkesztő';

  @override
  String get studyStartFromCustomPosition => 'Kezdés tetszőleges állásból';

  @override
  String get studyLoadAGameByUrl => 'Játszmák betöltése linkkel';

  @override
  String get studyLoadAPositionFromFen => 'Állás betöltése FEN-ből';

  @override
  String get studyLoadAGameFromPgn => 'Játszmák betöltése PGN-ből';

  @override
  String get studyAutomatic => 'Automatikus';

  @override
  String get studyUrlOfTheGame => 'Játszmák linkje, soronként egy';

  @override
  String get studyCreateChapter => 'Fejezet létrehozása';

  @override
  String get studyCreateStudy => 'Tanulmány létrehozása';

  @override
  String get studyEditStudy => 'Tanulmány szerkesztése';

  @override
  String get studyVisibility => 'Láthatóság';

  @override
  String get studyPublic => 'Nyilvános';

  @override
  String get studyUnlisted => 'Nincs listázva';

  @override
  String get studyInviteOnly => 'Csak meghívással';

  @override
  String get studyAllowCloning => 'Klónozható';

  @override
  String get studyNobody => 'Senki';

  @override
  String get studyOnlyMe => 'Csak én';

  @override
  String get studyContributors => 'Szerkesztők';

  @override
  String get studyMembers => 'Tagok';

  @override
  String get studyEveryone => 'Mindenki';

  @override
  String get studyEnableSync => 'Sync engedélyezése';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'Igen: mindenki ugyanazt az állást látja';

  @override
  String get studyNoLetPeopleBrowseFreely => 'Nem: szabadon böngészhető';

  @override
  String get studyPinnedStudyComment => 'Rögzített megjegyzés a tanulmányhoz';

  @override
  String get studyStart => 'Mehet';

  @override
  String get studyClearChat => 'Chat törlése';

  @override
  String get studyDeleteTheStudyChatHistory => 'Biztosan törlöd a chat előzményeket a tanulmányból? Ezt nem lehet visszavonni!';

  @override
  String get studyDeleteStudy => 'Tanulmány törlése';

  @override
  String studyConfirmDeleteStudy(String param) {
    return 'Törlöd a teljes tanulmányt? Ezt nem lehet visszavonni! Gépeld be a tanulmány nevét a megerősítéshez: $param';
  }

  @override
  String get studyWhereDoYouWantToStudyThat => 'Melyik tanulmányba kerüljön?';

  @override
  String get studyGoodMove => 'Jó lépés';

  @override
  String get studyBrilliantMove => 'Kiváló lépés';

  @override
  String get studyInterestingMove => 'Érdekes lépés';

  @override
  String get studyDubiousMove => 'Szokatlan lépés';

  @override
  String get studyOnlyMove => 'Egyetlen lépés';

  @override
  String get studyZugzwang => 'Lépéskényszer';

  @override
  String get studyEqualPosition => 'Egyenlő állás';

  @override
  String get studyUnclearPosition => 'Zavaros állás';

  @override
  String get studyWhiteIsSlightlyBetter => 'Világos kicsit jobban áll';

  @override
  String get studyBlackIsSlightlyBetter => 'Sötét kicsit jobban áll';

  @override
  String get studyWhiteIsBetter => 'Világos jobban áll';

  @override
  String get studyBlackIsBetter => 'Sötét jobban áll';

  @override
  String get studyWhiteIsWinning => 'Világos nyerésre áll';

  @override
  String get studyBlackIsWinning => 'Sötét nyerésre áll';

  @override
  String get studyNovelty => 'Újítás';

  @override
  String get studyDevelopment => 'Fejlődés';

  @override
  String get studyInitiative => 'Kezdeményezés';

  @override
  String get studyAttack => 'Támadás';

  @override
  String get studyCounterplay => 'Ellenjáték';

  @override
  String get studyTimeTrouble => 'Időzavar';

  @override
  String get studyWithCompensation => 'Kompenzáció';

  @override
  String get studyWithTheIdea => 'Elképzelés';

  @override
  String get studyNextChapter => 'Következő fejezet';

  @override
  String get studyPrevChapter => 'Előző fejezet';

  @override
  String get studyStudyActions => 'Műveletek a tanulmányban';

  @override
  String get studyTopics => 'Témakörök';

  @override
  String get studyMyTopics => 'Témaköreim';

  @override
  String get studyPopularTopics => 'Népszerű témakörök';

  @override
  String get studyManageTopics => 'Témakörök kezelése';

  @override
  String get studyBack => 'Vissza';

  @override
  String get studyPlayAgain => 'Újra';

  @override
  String get studyWhatWouldYouPlay => 'Mit lépnél ebben az állásban?';

  @override
  String get studyYouCompletedThisLesson => 'Gratulálok! A fejezet végére értél.';

  @override
  String studyPerPage(String param) {
    return 'Oldalanként $param';
  }

  @override
  String get studyGetTheTour => 'Segítség kell? Indítsd el a bemutatót!';

  @override
  String get studyWelcomeToLichessStudyTitle => 'Üdvözöl a Lichess Tanulmányok!';

  @override
  String get studyWelcomeToLichessStudyText => 'Ez egy megosztott elemző tábla.<br><br>\nHasználd játszmák elemzésére és jegyzetek készítésére,<br>beszélgess állásokról barátaiddal,<br>és természetesen sakkleckékhez is jó!<br><br>Ez egy erőteljes eszköz, szánjunk rá időt, hogy lássuk, hogy működik.';

  @override
  String get studySharedAndSaveTitle => 'Megosztva és elmentve';

  @override
  String get studySharedAndSavedText => 'Más tagok valós időben láthatják a lépéseidet!<br>Ráadásul minden örökre elmentődik.';

  @override
  String get studyStudyMembersTitle => 'Tanulmányszerzők';

  @override
  String studyStudyMembersText(String param1, String param2) {
    return '$param1 A nézők megtekinthetik a tanulmányt, és beszélgethetnek a csevegésben.<br><br>$param2 A közreműködők lépéseket tehetnek, és frissíthetik a tanulmányt.';
  }

  @override
  String studyAddMembersText(String param) {
    return 'Kattints a $param parancsra!<br>Majd döntsd el, ki lehet közreműködő.';
  }

  @override
  String get studyStudyChaptersTitle => 'Tanulmány fejezetek';

  @override
  String get studyStudyChaptersText => 'Egy tanulmány több fejezetet is tartalmazhat.<br>Minden fejezetnek saját kezdőállása és külön lépésváltozata van.';

  @override
  String get studyCommentPositionTitle => 'Kommentáld az állást';

  @override
  String studyCommentPositionText(String param) {
    return 'Kattints a $param parancsra, vagy jobb klikk a jobb oldali lépéslistára.<br>A megjegyzéseket megosztod és elmented.';
  }

  @override
  String get studyAnnotatePositionTitle => 'Jegyezd le az állást';

  @override
  String get studyAnnotatePositionText => 'Kattints a !? gombra, vagy jobb klikk a jobb oldali lépéslistára.<br>Így a jelöléseket megosztod és elmented.';

  @override
  String get studyConclusionTitle => 'Köszönjük az idődet';

  @override
  String get studyConclusionText => 'Megtalálod<a href=\'/study/mine/hot\'>korábbi tanulmányaidat</a>a profilod oldalán.<br>Van egy <ahref=\'//lichess.org/blog/V0KrLSkAAMo3hsi4/study-chess-the-lichess-way\'>blog poszt is a tanulmányokról</a>.<br>A haladó felhasználók a \"?\" megnyomásával megnézhetik a billentyűparancsokat.<br>Jó szórakozást!';

  @override
  String get studyCreateChapterTitle => 'Hozzunk létre egy tanulmány fejezetet';

  @override
  String get studyCreateChapterText => 'Egy tanulmány több fejezetet is tartalmazhat.<br>Minden fejezetnek különböző lépésváltozatai vannak,<br>és számos módon hozhatók létre.';

  @override
  String get studyFromInitialPositionTitle => 'Kezdőállásból';

  @override
  String get studyFromInitialPositionText => 'Csak egy táblaelrendezés egy új játékhoz.<br>Ideális megnyitások tanulmányozásához.';

  @override
  String get studyCustomPositionTitle => 'Saját állás';

  @override
  String get studyCustomPositionText => 'Állítsd be a táblát neked megfelelően!<br>Ideális mattvégjátékok felfedezéséhez.';

  @override
  String get studyLoadGameFromTheWebTitle => 'Load a game from the web';

  @override
  String get studyLoadGameFromTheWebText => 'Paste a game URL<br>(like lichess.org/game/7fHIU0XI)<br>to load game moves in the chapter.';

  @override
  String get studyFromFenStringTitle => 'Egy FEN karakterláncból';

  @override
  String get studyFromFenStringText => 'Illessz be egy állást FET formátumban<br><i>4k3/4rb2/8/7p/8/5Q2/1PP5/1K6 w</i><br>,hogy egy állásból kezdd a fejezetet.';

  @override
  String get studyFromPgnGameTitle => 'Egy PGN játszmából';

  @override
  String get studyFromPgnGameText => 'Illessz be egy partit PGN formátumban!<br>,hogy betölthess a lépéseket, megjegyzéseket és változatokat a fejezetbe.';

  @override
  String get studyVariantsAreSupportedTitle => 'Tanulmányok támasztják alá a változatokat';

  @override
  String get studyVariantsAreSupportedText => 'Igen, tanulhatsz crazyhouse-t<br>és minden Lichess játéktípust!';

  @override
  String get studyChapterConclusionText => 'A fejezeteket örökre elmentjük.<br>Jó szórakozást a sakktartalom rendszerezéséhez!';

  @override
  String get studyDoubleDefeat => 'Kettős vereség';

  @override
  String get studyBlackDefeatWhiteCanNotWin => 'Sötét vesztésre áll, de világos nem tud nyerni';

  @override
  String get studyWhiteDefeatBlackCanNotWin => 'Világos vesztésre áll, de sötét nem tud nyerni';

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
      other: '$count Fejezet',
      one: '$count Fejezet',
    );
    return '$_temp0';
  }

  @override
  String studyNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Játszma',
      one: '$count Játszma',
    );
    return '$_temp0';
  }

  @override
  String studyNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tag',
      one: '$count Tag',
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
  String get teamTeam => 'Csapat';

  @override
  String get teamTeamUpdates => 'Team updates';

  @override
  String get teamIncorrectEntryCode => 'Érvénytelen belépési kód.';

  @override
  String teamBattleOfNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ez $count csapat csatája',
      one: '$count csapat csatája',
    );
    return '$_temp0';
  }

  @override
  String teamNbLeadersPerTeam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezető csapatonként',
      one: 'Egy vezető csapatonként',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'Kétlépcsős azonosítás';

  @override
  String get tfaAuthenticationCode => 'Hitelesítő kód';

  @override
  String get tfaOpenTwoFactorApp => 'Nyisd meg a kétlépcsős azonosítási alkalmazást az eszközödön az azonosító kódért, és igazold a személyazonosságod.';

  @override
  String get timeagoJustNow => 'épp most';

  @override
  String get timeagoRightNow => 'épp most';

  @override
  String get timeagoCompleted => 'befejeződött';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count másodperc múlva',
      one: '$count másodperc múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perc múlva',
      one: '$count perc múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count óra múlva',
      one: '$count óra múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nap múlva',
      one: '$count nap múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hét múlva',
      one: '$count hét múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hónap múlva',
      one: '$count hónap múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count év múlva',
      one: '$count év múlva',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perce',
      one: '$count perce',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count órája',
      one: '$count órája',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count napja',
      one: '$count napja',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hete',
      one: '$count hete',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hónapja',
      one: '$count hónapja',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éve',
      one: '$count éve',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perc van hátra',
      one: '$count perc van hátra',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count óra van hátra',
      one: '$count óra van hátra',
    );
    return '$_temp0';
  }

  @override
  String get ublogCommunity => 'Közösség';

  @override
  String ublogXBlog(String param) {
    return '$param blogja';
  }

  @override
  String get ublogLatestBlogPosts => 'Legutóbbi blogbejegyzések';

  @override
  String get variantStandard => 'Normál';

  @override
  String get variantStandardTitle => 'Standard sakk szabályok (FIDE)';

  @override
  String get variantChess960 => 'Fischer Random';

  @override
  String get variantChess960Title => 'Az alapsori bábuk véletlenszerű mezőről indulnak.';

  @override
  String get variantKingOfTheHill => 'A hegy királya';

  @override
  String get variantKingOfTheHillTitle => 'Juttasd a királyt a centrumba, hogy megnyerd a partit.';

  @override
  String get variantThreeCheck => 'Három sakk';

  @override
  String get variantThreeCheckTitle => 'Adj 3 sakkot a győzelemért.';

  @override
  String get variantAntichess => 'Francia sakk';

  @override
  String get variantAntichessTitle => 'Veszítsd el az összes bábudat (vagy kerülj patthelyzetbe) a játék megnyeréséhez.';

  @override
  String get variantAtomic => 'Atomsakk';

  @override
  String get variantAtomicTitle => 'Robbantsd fel az ellenfél királyát a győzelemért.';

  @override
  String get variantHorde => 'Horda';

  @override
  String get variantHordeTitle => 'Világos nagy számú gyaloggal kezd, sötétnek minden bábuja megvan.';

  @override
  String get variantRacingKings => 'Racing Kings';

  @override
  String get variantRacingKingsTitle => 'Juttasd királyod a tábla túloldalára a győzelemért.';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => 'A leütött bábukat vissza lehet helyezni a táblára egy lépés helyett.';

  @override
  String get variantFromPosition => 'From Position';

  @override
  String get variantFromPositionTitle => 'Standard chess from a custom position';
}
