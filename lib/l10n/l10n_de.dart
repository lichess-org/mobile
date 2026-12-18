// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get mobileAcceptDraw => 'Remis akzeptieren?';

  @override
  String get mobileAccount => 'Konto';

  @override
  String get mobileAccountPreferences => 'Kontoeinstellungen';

  @override
  String get mobileAccountPreferencesHelp => 'Diese Einstellungen werden auf dein Lichess-Konto angewendet und werden auf allen Geräten verwendet.';

  @override
  String get mobileAddToStudy => 'Zur Studie hinzufügen';

  @override
  String get mobileAllGames => 'Alle Partien';

  @override
  String get mobileAllowTakebacksAndHints => 'Zugrücknahmen und Hinweise erlauben';

  @override
  String get mobileAppLogs => 'App-Protokolle';

  @override
  String get mobileAmoledBlack => 'AMOLED-Schwarz';

  @override
  String get mobileAreYouSure => 'Bist du sicher?';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Bist du sicher, dass du die NNUE-Datei ($param) herunterladen möchtest?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Brettposition im Querformat';

  @override
  String get mobileBoardSettings => 'Bretteinstellungen';

  @override
  String get mobileBronsteinDelay => 'Bronstein-Verzögerung';

  @override
  String get mobileCancelTakebackOffer => 'Zugzurücknahme-Angebot abbrechen';

  @override
  String get mobileChallengeCreated => 'Herausforderung erstellt: Du wirst benachrichtigt, wenn die Partie beginnt.\n Du kannst über den Home-Tab darauf zugreifen.';

  @override
  String get mobileChallengeFromPosition => 'Aus aufgebauter Stellung herausfordern';

  @override
  String get mobileChapterName => 'Kapitelname';

  @override
  String get mobileChessEngine => 'Schach-Engine';

  @override
  String get mobileChooseCustomBackground => 'Wähle einen eigenen Hintergrund';

  @override
  String get mobileClearButton => 'Löschen';

  @override
  String get mobileClearMoves => 'Züge löschen';

  @override
  String get mobileCodeExpiresMessage => 'Der Code läuft nach 5 Minuten ab und kann nur einmal verwendet werden.';

  @override
  String get mobileCodeFieldLabel => 'Code';

  @override
  String mobileCodeLengthMessage(String param) {
    return 'Der Code ist $param Zeichen lang.';
  }

  @override
  String get mobileCopied => 'Kopiert.';

  @override
  String get mobileCorrespondenceClearSavedMove => 'Gespeicherten Zug löschen';

  @override
  String get mobileCustomizeButton => 'Anpassen';

  @override
  String get mobileCustomizeHomeTip => 'Tipp: Du kannst weitere Widgets zum Startbildschirm hinzufügen oder die entfernen, die du nicht benötigst!';

  @override
  String get mobileCustomizeHomeTipDismiss => 'Ausblenden';

  @override
  String get mobileDeleteAllLogsConfirmation => 'Möchtest du alle Protokolle löschen?';

  @override
  String get mobileDangerZone => 'Gefahrenbereich';

  @override
  String get mobileDeleteYourAccount => 'Dein Benutzerkonto löschen';

  @override
  String get mobileDisplayModeCompact => 'Kompakt';

  @override
  String get mobileDisplayModeDetailed => 'Detailliert';

  @override
  String get mobileDoYouAcceptChallenge => 'Nimmst du die Herausforderung an?';

  @override
  String get mobileDownloadMyGames => 'Meine Partien herunterladen';

  @override
  String get mobileFeedbackButton => 'Feedback';

  @override
  String get mobileFilters => 'Filter';

  @override
  String get mobileFlipClock => 'Uhr drehen';

  @override
  String get mobileFlipPiecesAfterMove => 'Figuren und Gegnerinfo nach dem Zug drehen';

  @override
  String get mobileGetFeedbackOnMoves => 'Feedback zu deinen Zügen erhalten';

  @override
  String mobileGoodDay(String param) {
    return 'Guten Tag, $param';
  }

  @override
  String get mobileGoodDayWithoutName => 'Guten Tag';

  @override
  String mobileGoodEvening(String param) {
    return 'Guten Abend, $param';
  }

  @override
  String get mobileGoodEveningWithoutName => 'Guten Abend';

  @override
  String get mobileGoodMoveButThereIsBetter => 'Guter Zug, aber es gibt einen besseren';

  @override
  String get mobileHello => 'Hallo';

  @override
  String get mobileHomeTab => 'Start';

  @override
  String get mobileHttpLogs => 'Netzwerkprotokolle';

  @override
  String mobileIfAccountMatchesCodeSent(String param1, String param2) {
    return 'Falls ein Benutzerkonto mit $param1 übereinstimmt, wurde ein $param2 Zeichencode dahin gesendet. Überprüfe deinen Posteingang und gib den Code unten ein.';
  }

  @override
  String get mobileInvalidOrExpiredLoginCode => 'Dieser Code ist ungültig oder abgelaufen.';

  @override
  String get mobileLocalDatabaseSize => 'Lokale Datenbankgröße';

  @override
  String get mobileMoveOnRelease => 'Zug bei Loslassen';

  @override
  String get mobileMoveOnReleaseSubtitle => 'Beim Ziehen einer Figur durch Loslassen der Figur wird der Zug ausgeführt, wenn du den Finger hebst, während du durch Ziehen das Zielfeld ändern kannst.';

  @override
  String get mobileMustBeLoggedIn => 'Du musst eingeloggt sein, um diese Seite anzuzeigen.';

  @override
  String get mobileNbOfflinePuzzles => 'Offline-Aufgaben';

  @override
  String get mobileNewGame => 'Neue Partie';

  @override
  String get mobileNextMistake => 'Nächster Fehler';

  @override
  String get mobileNoSearchResults => 'Keine Ergebnisse';

  @override
  String get mobileNotFollowingAnyUser => 'Du folgst keinem Nutzer.';

  @override
  String get mobileOkButton => 'OK';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'Der Eröffnungs-Explorer ist offline nicht verfügbar.';

  @override
  String get mobileOrImportPgnFile => 'Oder importiere eine PGN-Datei';

  @override
  String get mobileOverTheBoard => 'Spiele offline gegen Mensch';

  @override
  String get mobilePasteFromClipboard => 'Aus Zwischenablage einfügen';

  @override
  String get mobilePerfShortAntichess => 'Anti';

  @override
  String get mobilePerfShortAtomic => 'Atom';

  @override
  String get mobilePerfShortBlitz => 'Blitz';

  @override
  String get mobilePerfShortBullet => 'Bullet';

  @override
  String get mobilePerfShortChess960 => '960';

  @override
  String get mobilePerfShortClassical => 'Klassisch';

  @override
  String get mobilePerfShortCorrespondence => 'Korresp.';

  @override
  String get mobilePerfShortCrazyhouse => 'Crazy';

  @override
  String get mobilePerfShortFromPosition => 'Stellung';

  @override
  String get mobilePerfShortHorde => 'Horde';

  @override
  String get mobilePerfShortKingOfTheHill => 'KotH';

  @override
  String get mobilePerfShortPuzzle => 'Aufgabe';

  @override
  String get mobilePerfShortRacingKings => 'Rennen';

  @override
  String get mobilePerfShortRapid => 'Rapid';

  @override
  String get mobilePerfShortThreeCheck => '3Schach';

  @override
  String get mobilePerfShortUltraBullet => 'Ultra';

  @override
  String get mobilePgnCopied => 'PGN kopiert.';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return 'Spieler mit \"$param\"';
  }

  @override
  String get mobilePositionLeft => 'Links';

  @override
  String get mobilePositionRight => 'Rechts';

  @override
  String get mobilePracticeMode => 'Übungsmodus';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Vergrößern der gezogenen Figur';

  @override
  String get mobilePreviousPage => 'Zurück';

  @override
  String get mobilePuzzleHistoryDescription => 'Überprüfe deine letzten Puzzle-Versuche.';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'Möchtest du diesen Durchlauf beenden?';

  @override
  String get mobilePuzzleStormFilterNothingToShow => 'Nichts anzuzeigen, bitte passe deine Filter an';

  @override
  String get mobilePuzzleStormNothingToShow => 'Nichts anzuzeigen. Spiele ein paar Runden Puzzle Storm.';

  @override
  String get mobilePuzzleStormSubtitle => 'Löse so viele Aufgaben wie möglich in 3 Minuten.';

  @override
  String get mobilePuzzleThemesSubtitle => 'Spiele Aufgaben aus deinen Lieblings-Öffnungen oder wähle ein Theme.';

  @override
  String get mobilePuzzlesTab => 'Aufgaben';

  @override
  String get mobileRateThisApp => 'Diese App bewerten';

  @override
  String get mobileRecentSearches => 'Letzte Suchen';

  @override
  String get mobileRemoveBookmark => 'Lesezeichen löschen';

  @override
  String get mobileSelectAStudy => 'Eine Studie auswählen';

  @override
  String get mobileSendMeACode => 'Schicke mir einen Code';

  @override
  String get mobileServerAnalysis => 'Serveranalyse';

  @override
  String get mobileSettingsClockPosition => 'Uhrposition';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Voreinstellungen';

  @override
  String get mobileSettingsDraggedPieceTarget => 'Ziel der gezogenen Figur';

  @override
  String get mobileSettingsDraggedTargetCircle => 'Kreis';

  @override
  String get mobileSettingsDraggedTargetSquare => 'Quadrat';

  @override
  String get mobileSettingsDrawnShapeColor => 'Farbe für gezeichnete Formen';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'Diese Farbe wird für Formen benutzt, welche per Hand mit zwei Finger gezeichnet wurden.';

  @override
  String get mobileSettingsHomeWidgets => 'Startbildschirm Widgets';

  @override
  String get mobileSettingsImmersiveMode => 'Immersiver Modus';

  @override
  String get mobileSettingsImmersiveModeSubtitle => 'System-Benutzeroberfläche während der Partie ausblenden. Nutze diese Option, wenn dich das Navigationsverhalten des Systems an den Bildschirmrändern stören. Gilt für Partie- und Aufgaben-Bildschirme.';

  @override
  String get mobileSettingsMaterialDifferenceCapturedPieces => 'Geschlagene Figuren';

  @override
  String get mobileSettingsPickAnImage => 'Wähle ein Bild aus';

  @override
  String get mobileSettingsPickAnImageBlur => 'Bild unschärfer machen';

  @override
  String get mobileSettingsPickAnImageHelp => 'Benutzerdefinierte Hintergründe funktionieren nur im Dunkelmodus. Ein dunkles Bild wird empfohlen.';

  @override
  String get mobileSettingsPickAnImageHideBoard => 'Board verstecken';

  @override
  String get mobileSettingsPickAnImageShowBoard => 'Board anzeigen';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Wische, um andere Hintergründe anzuzeigen';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Tippe oder Ziehe';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Tippe auf zwei Felder';

  @override
  String get mobileSettingsPreferencesSaved => 'Deine Einstellungen wurden in deinem Lichess-Konto gespeichert. Sie werden auf all deinen Geräten synchronisiert.';

  @override
  String get mobileSettingsShapeDrawing => 'Formen zeichnen';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Zeichne Formen mit zwei Fingern: Halte einen Finger auf einem leeren Feld und ziehe den anderen Finger um eine Form zu zeichnen.';

  @override
  String get mobileSettingsShowBorder => 'Rahmen anzeigen';

  @override
  String get mobileSettingsTouchFeedback => 'Haptisches Feedback';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Wenn aktiviert, vibriert dein Gerät kurz, wenn du eine Figur bewegst oder schlägst.';

  @override
  String get mobileShare => 'Teilen';

  @override
  String get mobileShareChallengeUrl => 'Herausforderungs-URL teilen';

  @override
  String get mobileShareGamePGN => 'PGN teilen';

  @override
  String get mobileShareGameURL => 'Link der Partie teilen';

  @override
  String get mobileShareLocalAnalysisPgn => 'Lokale PGN-Analyse teilen';

  @override
  String get mobileSharePositionAsFEN => 'Stellung als FEN teilen';

  @override
  String get mobileSharePuzzle => 'Teile diese Aufgabe';

  @override
  String get mobileShowComments => 'Kommentare anzeigen';

  @override
  String get mobileShowEngineLines => 'Engine-Varianten anzeigen';

  @override
  String get mobileShowEvaluationGauge => 'Stellungsbewertungs-Balken anzeigen';

  @override
  String get mobileShowResult => 'Ergebnis anzeigen';

  @override
  String get mobileSignInWithBrowser => 'Mit dem Browser anmelden';

  @override
  String get mobileSignInWithEmail => 'Anmeldung per E-Mail';

  @override
  String get mobileSimpleDelay => 'Einfache Verzögerung';

  @override
  String get mobileSmallBoard => 'Kleines Brett';

  @override
  String get mobileSomethingWentWrong => 'Etwas ist schiefgelaufen.';

  @override
  String get mobileSortFriends => 'Freunde sortieren';

  @override
  String get mobileStopShowingThreat => 'Drohung nicht mehr anzeigen';

  @override
  String get mobileSystemColors => 'Systemfarben';

  @override
  String get mobileTablebaseOffline => 'Die Endspieldatenbank ist offline nicht verfügbar.';

  @override
  String get mobileTheme => 'Erscheinungsbild';

  @override
  String get mobileToBeAnnounced => 'Wird noch angekündigt';

  @override
  String get mobileTooManyLoginAttempts => 'Zu viele Versuche. Bitte versuche es später erneut.';

  @override
  String get mobileTournamentCompleted => 'Beendet';

  @override
  String get mobileTournamentJumpToMyPage => 'Zu meiner Platzierung springen';

  @override
  String mobileUnsupportedVariant(String param) {
    return 'Variante $param wird in dieser Version nicht unterstützt.';
  }

  @override
  String get mobileUseSymmetricPieces => 'Verwende symmetrische Figuren';

  @override
  String get mobileViewGame => 'Partie anzeigen';

  @override
  String get mobileViewLicenses => 'Lizenzen anzeigen';

  @override
  String get mobileWaitingForOpponentToJoin => 'Warte auf Beitritt eines Gegners...';

  @override
  String get mobileWatchTab => 'Zuschauen';

  @override
  String get mobileWeWillEmailYouCode => 'Wir werden dir einen Code schicken, mit dem du dich anmelden kannst.';

  @override
  String get mobileYouCannotChallengeYourself => 'Du kannst dich nicht selbst herausfordern';

  @override
  String get activityActivity => 'Verlauf';

  @override
  String get activityHostedALiveStream => 'Hat live gestreamt';

  @override
  String activityRankedInSwissTournament(String param1, String param2) {
    return 'Hat Platz #$param1 im Turnier $param2 belegt';
  }

  @override
  String get activitySignedUp => 'Hat sich bei Lichess angemeldet';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unterstützt lichess.org seit $count Monaten als $param2',
      one: 'Unterstützt lichess.org seit $count Monat als $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPracticedNbPositions(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Stellungen bei $param2 geübt',
      one: 'Hat $count Stellung bei $param2 geübt',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Taktikaufgaben gelöst',
      one: 'Hat $count Taktikaufgabe gelöst',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Partien $param2 gespielt',
      one: 'Hat $count Partie $param2 gespielt',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Nachrichten in $param2 geschrieben',
      one: 'Hat $count Nachricht in $param2 geschrieben',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spielte $count Züge',
      one: 'Spielte $count Zug',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Fernschachpartien',
      one: 'in $count Fernschachpartie',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Fernschachpartien gespielt',
      one: 'Hat $count Fernschachpartie gespielt',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbVariantGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count $param2-Fernschachpartien gespielt',
      one: 'Hat $count $param2-Fernschachpartie gespielt',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Folgt $count Spielern',
      one: 'Folgt $count Spieler',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count neue Follower',
      one: 'Hat $count neuen Follower',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Simultanvorstellungen gegeben',
      one: 'Hat $count Simultanvorstellung gegeben',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat an $count Simultanvorstellungen teilgenommen',
      one: 'Hat an $count Simultanvorstellung teilgenommen',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count neue Studien erstellt',
      one: 'Hat $count neue Studie erstellt',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat an $count Turnieren teilgenommen',
      one: 'Hat an $count Turnier teilgenommen',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param2, String param3, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat Platz #$count (obere $param2%) mit $param3 Spielen in $param4 erreicht',
      one: 'Hat Platz #$count (obere $param2%) mit $param3 Spiel in $param4 erreicht',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbSwissTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat an $count Turnieren nach Schweizer System teilgenommen',
      one: 'Hat an $count Turnier nach Schweizer System teilgenommen',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ist $count Teams beigetreten',
      one: 'Ist $count Team beigetreten',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaArenaTournaments => 'Arena-Turniere';

  @override
  String get arenaIsItRated => 'Sind die Partien gewertet?';

  @override
  String get arenaWillBeNotified => 'Du wirst benachrichtigt, wenn das Turnier beginnt. Es ist somit möglich, während der Wartezeit in einem anderen Tab zu spielen.';

  @override
  String get arenaIsRated => 'Dieses Turnier ist gewertet und wird deine Wertungszahl beeinflussen.';

  @override
  String get arenaIsNotRated => 'Dieses Turnier ist *nicht* gewertet und wird deine Wertungszahl *nicht* beeinflussen.';

  @override
  String get arenaSomeRated => 'Manche Turniere sind gewertet und werden deine Wertungszahl beeinflussen.';

  @override
  String get arenaHowAreScoresCalculated => 'Wie werden die Punkte berechnet?';

  @override
  String get arenaHowAreScoresCalculatedAnswer => 'Grundsätzlich gibt es für einen Sieg 2 Punkte, 1 Punkt für Remis und 0 Punkte für eine Niederlage.\nGewinnst du zwei Partien in Folge, beginnst du eine Serie mit verdoppelter Punktzahl (dargestellt durch ein Flammensymbol). Für die nachfolgenden Partien erhältst du solange die doppelte Punktzahl, bis du eine Partie nicht gewinnst.\nDas bedeutet, dass du für einen Sieg vier, für ein Remis zwei und für eine Niederlage keine Punkte bekommst.\n\nBeispiel: Zwei Siege, gefolgt von einem Remis sind 6 Punkte wert: 2 + 2 + (2 * 1)';

  @override
  String get arenaBerserk => 'Arena Berserk';

  @override
  String get arenaBerserkAnswer => 'Wenn ein Spieler den \"Berserk\"-Knopf zu Beginn der Partie drückt, verliert er die Hälfte seiner Zeit auf der Uhr, aber ein Sieg wird mit einem zusätzlichen Turnierpunkt honoriert.\n\nIn einem Zeitmodus mit Inkrement entfernt \"Berserk\" das Inkrement. (1+2 ist eine Ausnahme, es wird zu 1+0.)\n\nFür Partien ohne Grundbedenkzeit (0+1, 0+2) ist \"Berserk\" nicht verfügbar.\n\nDer zusätzliche Punkt für \"Berserk\" wird nur vergeben, wenn du mindestens sieben Züge in der Partie gemacht hast.';

  @override
  String get arenaHowIsTheWinnerDecided => 'Wie wird der Gewinner ermittelt?';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'Der oder die Spieler mit den meisten Punkten am Turnierende werden als Gewinner bekanntgegeben.\n\nWenn zwei oder mehr Spieler die gleiche Punktzahl besitzen, entscheidet die Turnierleistung als Feinwertung.';

  @override
  String get arenaHowArePlayersPaired => 'Wie werden die Spieler einander zugelost?';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'Zu Beginn des Turniers werden die Spieler auf Grundlage der Wertungszahl zugeteilt.\nSobald du ein Spiel beendet hast, kannst du zur Turnierübersicht zurückkehren. Dir wird dann ein Spieler mit ähnlichem Rang zugeteilt. Dadurch wird eine kurze Wartezeit erreicht, allerdings kann es sein, dass du nicht gegen alle anderen Spieler in diesem Turnier spielen wirst.\nSpiele schnell und kehre zur Turnierübersicht zurück, um mehr Spiele zu spielen und eine höhere Punktzahl zu erzielen.';

  @override
  String get arenaHowDoesItEnd => 'Wann endet das Turnier?';

  @override
  String get arenaHowDoesItEndAnswer => 'Während des Turniers wird die Zeit heruntergezählt. Wenn sie null erreicht, wird die Rangliste eingefroren und der Gewinner bekannt gegeben. Laufende Partien müssen beendet werden, zählen aber nicht mehr für das Turnier.';

  @override
  String get arenaOtherRules => 'Andere wichtige Regeln';

  @override
  String get arenaThereIsACountdown => 'Es gibt einen Countdown für deinen ersten Zug. Ziehst du nicht innerhalb dieser Zeit, wird der Sieg deinem Gegner zugesprochen.';

  @override
  String get arenaThisIsPrivate => 'Dies ist ein privates Turnier';

  @override
  String arenaShareUrl(String param) {
    return 'Teile diese URL, um andere einzuladen: $param';
  }

  @override
  String arenaDrawStreakStandard(String param) {
    return 'Remis-Serien: Wenn ein Spieler in mehreren aufeinanderfolgenden Arena-Partien Remis erzielt, wird nur für das erste Remis und in Standard-Partien für Remis, in denen mehr als $param Züge gespielt wurden, ein Punkt vergeben. Eine Remis-Serie kann nur durch einen Sieg gebrochen werden, nicht durch eine verlorene Partie oder ein Unentschieden.';
  }

  @override
  String get arenaDrawStreakVariants => 'Die minimale Partie-Länge, um für remisierte Partien Punkte zu erhalten, unterscheidet sich je nach gespielter Variante. Die Tabelle unten listet die Grenzen für jede Variante auf.';

  @override
  String get arenaVariant => 'Variante';

  @override
  String get arenaMinimumGameLength => 'Minimale Partie-Länge';

  @override
  String get arenaHistory => 'Arena-Historie';

  @override
  String get arenaNewTeamBattle => 'Neuer Teamkampf';

  @override
  String get arenaStartDate => 'Startdatum';

  @override
  String get arenaEntryConditions => 'Teilnahmebedingungen';

  @override
  String get arenaCustomStartDate => 'Benutzerdefiniertes Startdatum';

  @override
  String get arenaCustomStartDateHelp => 'In deiner eigenen, lokalen Zeitzone. Dies wird die Einstellung \"Zeit bevor das Turnier beginnt\" überschreiben';

  @override
  String get arenaAllowBerserk => 'Berserk erlauben';

  @override
  String get arenaAllowBerserkHelp => 'Lasse Spieler ihre Bedenkzeit halbieren, um einen zusätzlichen Punkt zu erzielen';

  @override
  String get arenaAllowChatHelp => 'Lasse Spieler in einem Chatraum diskutieren';

  @override
  String get arenaArenaStreaks => 'Arena-Siegesserien';

  @override
  String get arenaArenaStreaksHelp => 'Nach 2 Siegen gewähren aufeinander folgende Siege 4 Punkte anstelle von 2.';

  @override
  String get arenaNoBerserkAllowed => 'Kein Berserken erlaubt';

  @override
  String get arenaNoArenaStreaks => 'Keine Arena-Siegesserien';

  @override
  String get arenaAveragePerformance => 'Durchschnittliche Leistung';

  @override
  String get arenaAverageScore => 'Durchschnittliche Punktzahl';

  @override
  String get arenaMyTournaments => 'Meine Turniere';

  @override
  String get arenaEditTournament => 'Turnier bearbeiten';

  @override
  String get arenaEditTeamBattle => 'Teamkampf bearbeiten';

  @override
  String get arenaDefenderLabel => 'Verteidiger:';

  @override
  String get arenaPickYourTeam => 'Wähle dein Team';

  @override
  String get arenaWhichTeamWillYouRepresentInThisBattle => 'Welches Team wirst du in diesem Kampf repräsentieren?';

  @override
  String get arenaYouMustJoinOneOfTheseTeamsToParticipate => 'Du musst dich einem dieser Teams anschließen, um teilnehmen zu können!';

  @override
  String get arenaCreated => 'Erstellt';

  @override
  String get arenaRecentlyPlayed => 'Kürzlich gespielt';

  @override
  String get arenaBestResults => 'Beste Ergebnisse';

  @override
  String get arenaTournamentStats => 'Turnierstatistiken';

  @override
  String get arenaRankAverageHelp => 'Dein Tabellenplatz-Durchschnitt repräsentiert deine typische Tabellenplazierung im Verhältnis zur Gesamtzahl der Spieler in jedem Turnier.\nDas ist ein Maß für deine Turnierleistung, nicht deiner allgemeine Spielstärke.\n\nZum Beispiel bedeutet ein Tabellenplatz-Durchschnitt von 3% typischerweise das Erreichen der Top 3% (also 30. Platz von 1.000 Spielern).';

  @override
  String get arenaMedians => 'Medianwerte';

  @override
  String arenaAllAveragesAreX(String param) {
    return 'Alle Durchschnittswerte auf dieser Seite sind $param.';
  }

  @override
  String get arenaTotal => 'Gesamt';

  @override
  String get arenaPointsAvg => 'Punkte im Schnitt';

  @override
  String get arenaPointsSum => 'Punkte insgesamt';

  @override
  String get arenaRankAvg => 'Platzierungs-Durchschnitt';

  @override
  String get arenaTournamentWinners => 'Turniersieger';

  @override
  String get arenaTournamentShields => 'Turnier-Schilde';

  @override
  String get arenaOnlyTitled => 'Nur Spieler mit Titel';

  @override
  String get arenaOnlyTitledHelp => 'Für die Teilnahme am Turnier ist ein offizieller Titel erforderlich';

  @override
  String get arenaTournamentPairingsAreNowClosed => 'Die Turnierpaarungen sind jetzt geschlossen.';

  @override
  String get arenaBerserkRate => 'Berserker-Rate';

  @override
  String get arenaLeaguesAndStreamerBattles => 'Ligen & Streamer-Kämpfe';

  @override
  String get arenaAllowBotAccounts => 'Bot-Konten erlauben';

  @override
  String arenaAllowBotAccountsDescription(String param) {
    return 'Lass <a href=\'$param\' target=\'_blank\'>Bots</a> am Turnier teilnehmen und mit ihren Engines spielen. Dies schreckt oft menschliche Spieler ab.';
  }

  @override
  String arenaDrawingWithinNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bei Remis innerhalb der ersten $count Züge werden keinem Spieler Punkte gut geschrieben.',
      one: 'Remis innerhalb des ersten Zugs wird keinem Spieler Punkte einbringen.',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Teams ansehen',
      one: 'Das Team ansehen',
    );
    return '$_temp0';
  }

  @override
  String get broadcastBroadcasts => 'Übertragungen';

  @override
  String get broadcastMyBroadcasts => 'Meine Übertragungen';

  @override
  String get broadcastLiveBroadcasts => 'Live-Turnierübertragungen';

  @override
  String get broadcastBroadcastCalendar => 'Übertragungskalender';

  @override
  String get broadcastNewBroadcast => 'Neue Liveübertragung';

  @override
  String get broadcastSubscribedBroadcasts => 'Abonnierte Übertragungen';

  @override
  String get broadcastAboutBroadcasts => 'Über Übertragungen';

  @override
  String get broadcastHowToUseLichessBroadcasts => 'Wie man Lichess -Übertragungen benutzt.';

  @override
  String get broadcastTheNewRoundHelp => 'Die nächste Runde wird die gleichen Mitspieler und Mitwirkende haben wie die vorhergehende.';

  @override
  String get broadcastAddRound => 'Eine Runde hinzufügen';

  @override
  String get broadcastOngoing => 'Laufend';

  @override
  String get broadcastUpcoming => 'Demnächst';

  @override
  String get broadcastRoundName => 'Rundenname';

  @override
  String get broadcastTournamentName => 'Turniername';

  @override
  String get broadcastTournamentDescription => 'Kurze Turnierbeschreibung';

  @override
  String get broadcastFullDescription => 'Vollständige Ereignisbeschreibung';

  @override
  String broadcastFullDescriptionHelp(String param1, String param2) {
    return 'Optionale, ausführliche Beschreibung der Übertragung. $param1 ist verfügbar. Die Beschreibung muss kürzer als $param2 Zeichen sein.';
  }

  @override
  String get broadcastSourceSingleUrl => 'PGN Quell-URL';

  @override
  String get broadcastSourceUrlHelp => 'URL die Lichess abfragt um PGN Aktualisierungen zu erhalten. Sie muss öffentlich aus dem Internet zugänglich sein.';

  @override
  String get broadcastSourceGameIds => 'Bis zu 64 Lichess Partie-IDs, getrennt durch Leerzeichen.';

  @override
  String broadcastStartDateTimeZone(String param) {
    return 'Startdatum in der Zeitzone des Turnierstandortes: $param';
  }

  @override
  String get broadcastStartDateHelp => 'Optional, falls du weißt wann das Ereignis beginnt';

  @override
  String get broadcastCurrentGameUrl => 'URL der aktuellen Partie';

  @override
  String get broadcastDownloadAllRounds => 'Alle Runden herunterladen';

  @override
  String get broadcastShareThisBroadcastByUrl => 'Teile diese Übertragung per URL';

  @override
  String get broadcastDownloadPgn => 'PGN herunterladen';

  @override
  String get broadcastResetRound => 'Diese Runde zurücksetzen';

  @override
  String get broadcastDeleteRound => 'Diese Runde löschen';

  @override
  String get broadcastPermanentlyDeleteRound => 'Diese Runde und alle ihre Partien daraus dauerhaft löschen?';

  @override
  String get broadcastDeleteAllGamesOfThisRound => 'Lösche alle Partien dieser Runde. Die Quelle muss aktiv sein, um sie neu zu erstellen.';

  @override
  String get broadcastEditRoundStudy => 'Rundenstudie bearbeiten';

  @override
  String get broadcastDeleteTournament => 'Dieses Turnier löschen';

  @override
  String get broadcastPermanentlyDeleteTournament => 'Dieses Turnier dauerhaft löschen, einschließlich aller Runden und Partien?';

  @override
  String get broadcastShowScores => 'Punktestand der Spieler basierend auf Spielergebnissen anzeigen';

  @override
  String get broadcastReplacePlayerTags => 'Optional: Spielernamen, Wertungen und Titel ersetzen';

  @override
  String get broadcastFideFederations => 'FIDE-Verbände';

  @override
  String get broadcastTop10Rating => 'Top-10-Wertung';

  @override
  String get broadcastFidePlayers => 'FIDE-Spieler';

  @override
  String get broadcastFidePlayerNotFound => 'FIDE-Spieler nicht gefunden';

  @override
  String get broadcastFideProfile => 'FIDE-Profil';

  @override
  String get broadcastFederation => 'Verband';

  @override
  String get broadcastAge => 'Alter';

  @override
  String get broadcastUnrated => 'Ungewertet';

  @override
  String get broadcastRecentTournaments => 'Letzte Turniere';

  @override
  String get broadcastOpenLichess => 'In Lichess öffnen';

  @override
  String get broadcastTeams => 'Teams';

  @override
  String get broadcastBoards => 'Bretter';

  @override
  String get broadcastOverview => 'Überblick';

  @override
  String get broadcastSubscribeTitle => 'Abonnieren, um bei Rundenbeginn benachrichtigt zu werden. Du kannst in deinen Benutzereinstellungen für Übertragungen zwischen einer Benachrichtigung per Glocke oder per Push-Benachrichtigung wählen.';

  @override
  String get broadcastUploadImage => 'Turnierbild hochladen';

  @override
  String get broadcastNoBoardsYet => 'Noch keine Bretter vorhanden. Diese werden angezeigt, sobald die Partien hochgeladen werden.';

  @override
  String get broadcastNoPlayersYet => 'Noch keine Spieler vorhanden. Sie werden angezeigt, sobald die Partien hochgeladen wurden.';

  @override
  String broadcastBoardsCanBeLoaded(String param) {
    return 'Die Bretter können per Quelle oder via $param geladen werden';
  }

  @override
  String broadcastStartsAfter(String param) {
    return 'Beginnt nach $param';
  }

  @override
  String get broadcastStartVerySoon => 'Diese Übertragung wird in Kürze beginnen.';

  @override
  String get broadcastNotYetStarted => 'Die Übertragung hat noch nicht begonnen.';

  @override
  String get broadcastOfficialWebsite => 'Offizielle Webseite';

  @override
  String get broadcastOfficialStandings => 'Offizielle Rangliste';

  @override
  String get broadcastRegulations => 'Regeln';

  @override
  String broadcastIframeHelp(String param) {
    return 'Weitere Optionen auf der $param';
  }

  @override
  String get broadcastWebmastersPage => 'Webmaster-Seite';

  @override
  String get broadcastEmbedThisBroadcast => 'Bette diese Übertragung in deine Webseite ein';

  @override
  String get broadcastRatingDiff => 'Wertungsdifferenz';

  @override
  String get broadcastGamesThisTournament => 'Partien in diesem Turnier';

  @override
  String get broadcastScore => 'Punktestand';

  @override
  String get broadcastStandingsDisclaimer => 'Die Platzierungen werden anhand der übertragenen Partien berechnet und können sich von den offiziellen Ergebnissen unterscheiden.';

  @override
  String get broadcastAllTeams => 'Alle Teams';

  @override
  String get broadcastTournamentFormat => 'Turnierformat';

  @override
  String get broadcastTournamentLocation => 'Turnierort';

  @override
  String get broadcastTopPlayers => 'Spitzenspieler';

  @override
  String get broadcastTimezone => 'Zeitzone';

  @override
  String get broadcastFideRatingCategory => 'FIDE-Wertungskategorie';

  @override
  String get broadcastOptionalDetails => 'Optionale Details';

  @override
  String get broadcastPastBroadcasts => 'Vergangene Übertragungen';

  @override
  String get broadcastAllBroadcastsByMonth => 'Alle Übertragungen nach Monat anzeigen';

  @override
  String get broadcastBackToLiveMove => 'Zurück zum aktuellen Zug';

  @override
  String get broadcastSinceHideResults => 'Da du dich entschieden hast, die Ergebnisse nicht anzuzeigen, sind alle Vorschau-Bretter leer, um Spoiler zu vermeiden.';

  @override
  String get broadcastLiveboard => 'Live-Brett';

  @override
  String get broadcastCommunityBroadcast => 'Gemeinschafts-Übertragung';

  @override
  String broadcastCreatedAndManagedBy(String param) {
    return 'Erstellt und verwaltet von $param.';
  }

  @override
  String get broadcastMatchPoints => 'Match-Punkte';

  @override
  String get broadcastGamePoints => 'Partie-Punkte';

  @override
  String get broadcastMatches => 'Paarungen';

  @override
  String get broadcastMatchHistory => 'Spielverlauf';

  @override
  String get broadcastTeamResults => 'Teamergebnisse';

  @override
  String broadcastTermsAutomaticallyTranslated(String param) {
    return 'Die folgenden Begriffe werden automatisch übersetzt: $param.';
  }

  @override
  String broadcastRoundX(String param) {
    return 'Runde $param';
  }

  @override
  String get broadcastDefaultRoundNameHelp => 'Wenn der Standardname beibehalten wird, wird er automatisch in alle anderen Sprachen übersetzt.';

  @override
  String get broadcastOpenTournament => 'Open';

  @override
  String get broadcastWomenTournament => 'Frauen';

  @override
  String get broadcastMenTournament => 'Männer';

  @override
  String get broadcastGirlsTournament => 'Mädchen';

  @override
  String get broadcastBoysTournament => 'Jungen';

  @override
  String broadcastOpenUnderXAgeTournament(String param) {
    return 'Open U$param';
  }

  @override
  String broadcastGirlsUnderXAgeTournament(String param) {
    return 'Mädchen U$param';
  }

  @override
  String broadcastBoysUnderXAgeTournament(String param) {
    return 'Jungen U$param';
  }

  @override
  String get broadcastQuarterfinals => 'Viertelfinale';

  @override
  String get broadcastSemifinals => 'Halbfinale';

  @override
  String get broadcastFinals => 'Finale';

  @override
  String get broadcastTiebreaks => 'Tiebreak';

  @override
  String broadcastGameX(String param) {
    return 'Partie $param';
  }

  @override
  String get broadcastKnockouts => 'K.O.-Runde';

  @override
  String get broadcastPinPlayer => 'Spieler anheften';

  @override
  String broadcastUnderXAgeTournament(String param) {
    return 'U$param';
  }

  @override
  String broadcastUnderXEloTournament(String param) {
    return 'U$param';
  }

  @override
  String get broadcastMentionPositionInChat => 'Diese Stellung im Chat erwähnen';

  @override
  String broadcastNbBroadcasts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übertragungen',
      one: '$count Übertragung',
    );
    return '$_temp0';
  }

  @override
  String broadcastNbViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zuschauer',
      one: '$count Zuschauer',
    );
    return '$_temp0';
  }

  @override
  String challengeChallengesX(String param1) {
    return 'Herausforderungen: $param1';
  }

  @override
  String get challengeChallengeToPlay => 'Zu einer Partie herausfordern';

  @override
  String get challengeChallengeDeclined => 'Herausforderung abgelehnt';

  @override
  String get challengeChallengeAccepted => 'Herausforderung angenommen!';

  @override
  String get challengeChallengeCanceled => 'Herausforderung abgebrochen.';

  @override
  String get challengeRegisterToSendChallenges => 'Bitte registriere dich, um Herausforderungen an diesen Benutzer zu senden.';

  @override
  String challengeYouCannotChallengeX(String param) {
    return 'Du kannst $param nicht herausfordern.';
  }

  @override
  String challengeXDoesNotAcceptChallenges(String param) {
    return '$param nimmt keine Herausforderungen an.';
  }

  @override
  String challengeYourXRatingIsTooFarFromY(String param1, String param2) {
    return 'Deine $param1 Wertung ist zu weit von $param2 entfernt.';
  }

  @override
  String challengeCannotChallengeDueToProvisionalXRating(String param) {
    return 'Herausforderung wegen provisorischer $param Wertung nicht möglich.';
  }

  @override
  String challengeXOnlyAcceptsChallengesFromFriends(String param) {
    return '$param nimmt Herausforderungen nur von Freunden an.';
  }

  @override
  String get challengeDeclineGeneric => 'Ich nehme derzeit keine Herausforderungen an.';

  @override
  String get challengeDeclineLater => 'Ich nehme momentan keine Herausforderungen an, bitte frage später noch einmal.';

  @override
  String get challengeDeclineTooFast => 'Diese Bedenkzeit ist zu gering für mich, bitte fordere mich erneut mit einer höheren Bedenkzeit heraus.';

  @override
  String get challengeDeclineTooSlow => 'Diese Bedenkzeit ist zu lang für mich, bitte fordere mich mit weniger Bedenkzeit heraus.';

  @override
  String get challengeDeclineTimeControl => 'Ich nehme keine Herausforderungen mit dieser Bedenkzeit an.';

  @override
  String get challengeDeclineRated => 'Bitte fordere mich stattdessen zu einer gewerteten Partie heraus.';

  @override
  String get challengeDeclineCasual => 'Bitte fordere mich stattdessen zu einer ungewerteten Partie heraus.';

  @override
  String get challengeDeclineStandard => 'Ich nehme derzeit keine Herausforderungen für andere Spielvarianten an.';

  @override
  String get challengeDeclineVariant => 'Ich bin derzeit nicht bereit, diese Variante zu spielen.';

  @override
  String get challengeDeclineNoBot => 'Ich nehme keine Herausforderungen von Bots an.';

  @override
  String get challengeDeclineOnlyBot => 'Ich nehme nur Herausforderungen von Bots an.';

  @override
  String get challengeInviteLichessUser => 'Oder lade einen Lichess-Benutzer ein:';

  @override
  String get coachLichessCoaches => 'Lichess Trainer';

  @override
  String get coachLocation => 'Ort';

  @override
  String get coachLanguages => 'Sprachen';

  @override
  String get coachRating => 'Wertungszahl';

  @override
  String get coachHourlyRate => 'Stundensatz';

  @override
  String get coachAvailability => 'Verfügbarkeit';

  @override
  String get coachAccepting => 'Nimmt neue Schüler an';

  @override
  String get coachNotAccepting => 'Nimmt im Moment keine neuen Schüler an';

  @override
  String get coachSendPM => 'Sende eine private Nachricht';

  @override
  String get coachAboutMe => 'Über mich';

  @override
  String get coachPlayingExperience => 'Spielerfahrung';

  @override
  String get coachTeachingExperience => 'Lehrerfahrung';

  @override
  String get coachOtherExperiences => 'Andere Erfahrungen';

  @override
  String get coachBestSkills => 'Größte Talente';

  @override
  String get coachTeachingMethod => 'Lehrmethode';

  @override
  String get coachPublicStudies => 'Öffentliche Studien';

  @override
  String get coachYoutubeVideos => 'Youtube-Videos';

  @override
  String get coachAllCountries => 'Alle Länder';

  @override
  String get coachLastLogin => 'Letzter Login';

  @override
  String get coachLichessRating => 'Lichess-Wertung';

  @override
  String get contactContact => 'Kontakt';

  @override
  String get contactContactLichess => 'Lichess kontaktieren';

  @override
  String get coordinatesCoordinates => 'Koordinaten';

  @override
  String get coordinatesCoordinateTraining => 'Koordinatentraining';

  @override
  String coordinatesAverageScoreAsWhiteX(String param) {
    return 'Durchschnittliche Punktzahl als Weiß: $param';
  }

  @override
  String coordinatesAverageScoreAsBlackX(String param) {
    return 'Durchschnittliche Punktzahl als Schwarz: $param';
  }

  @override
  String get coordinatesKnowingTheChessBoard => 'Die Koordinaten des Schachbretts zu kennen ist eine wichtige Fähigkeit:';

  @override
  String get coordinatesMostChessCourses => 'Die meisten Schach-Kurse und Übungen verwenden die algebraische Notation.';

  @override
  String get coordinatesTalkToYourChessFriends => 'Es macht es einfacher dich mit deinen Schachfreunden zu unterhalten, da ihr beide die \"Schachsprache\" versteht.';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => 'Du kannst ein Spiel effektiver analysieren, wenn du nicht immer nach den Feldbezeichnungen suchen musst.';

  @override
  String get coordinatesACoordinateAppears => 'Es erscheint eine Koordinate auf dem Brett und du musst auf das entsprechende Feld klicken.';

  @override
  String get coordinatesASquareIsHighlightedExplanation => 'Ein Feld wird auf dem Brett hervorgehoben und du musst dessen Koordinate eingeben (z. B. „e4“).';

  @override
  String get coordinatesYouHaveThirtySeconds => 'Du hast 30 Sekunden, um so viele Felder wie möglich korrekt zu benennen!';

  @override
  String get coordinatesGoAsLongAsYouWant => 'Spiele so lange du willst, es gibt keine Zeitbegrenzung!';

  @override
  String get coordinatesShowCoordinates => 'Koordinaten anzeigen';

  @override
  String get coordinatesShowCoordsOnAllSquares => 'Koordinaten auf jedem Feld';

  @override
  String get coordinatesShowPieces => 'Figuren anzeigen';

  @override
  String get coordinatesStartTraining => 'Training beginnen';

  @override
  String get coordinatesFindSquare => 'Feld finden';

  @override
  String get coordinatesNameSquare => 'Feld benennen';

  @override
  String get coordinatesPracticeOnlySomeFilesAndRanks => 'Übe nur einige Linien & Reihen';

  @override
  String get coordinatesEnterTheCoordinate => 'Gib die Koordinate ein';

  @override
  String coordinatesPressEnterToStart(String param) {
    return 'Drücke $param um zu starten';
  }

  @override
  String get learnLearnChess => 'Lerne Schach';

  @override
  String get learnByPlaying => 'indem du spielst!';

  @override
  String learnProgressX(String param) {
    return 'Fortschritt: $param';
  }

  @override
  String get learnResetMyProgress => 'Fortschritt zurücksetzen';

  @override
  String get learnYouWillLoseAllYourProgress => 'Du verlierst all deinen Fortschritt!';

  @override
  String get learnPlay => 'Spielen!';

  @override
  String get learnChessPieces => 'Schachfiguren';

  @override
  String get learnTheRook => 'Der Turm';

  @override
  String get learnItMovesInStraightLines => 'Er bewegt sich in geraden Linien';

  @override
  String get learnRookIntro => 'Der Turm ist eine mächtige Figur. Bist du bereit, ihn zu befehligen?';

  @override
  String get learnRookGoal => 'Klicke auf den Turm, um den Stern zu bekommen!';

  @override
  String get learnGrabAllTheStars => 'Schnappe dir alle Sterne!';

  @override
  String get learnTheFewerMoves => 'Je weniger Züge du machst, desto mehr Punkte gewinnst du!';

  @override
  String get learnUseTwoRooks => 'Benutze zwei Türme, um die Sache zu beschleunigen!';

  @override
  String get learnRookComplete => 'Herzlichen Glückwunsch! Du beherrschst jetzt den Turm.';

  @override
  String get learnTheBishop => 'Der Läufer';

  @override
  String get learnItMovesDiagonally => 'Er bewegt sich diagonal';

  @override
  String get learnBishopIntro => 'Als Nächstes lernen wir, einen Läufer zu manövrieren!';

  @override
  String get learnYouNeedBothBishops => 'Ein weißfeldriger Läufer, ein schwarzfeldriger Läufer. Du brauchst beide!';

  @override
  String get learnBishopComplete => 'Herzlichen Glückwunsch! Du kannst jetzt einen Läufer befehligen.';

  @override
  String get learnTheQueen => 'Die Dame';

  @override
  String get learnQueenCombinesRookAndBishop => 'Dame = Turm + Läufer';

  @override
  String get learnQueenIntro => 'Die mächtigste Schachfigur betritt das Spielfeld. Ihre Majestät, die Dame!';

  @override
  String get learnQueenComplete => 'Herzlichen Glückwunsch! Damen haben keine Geheimnisse mehr vor dir.';

  @override
  String get learnTheKing => 'Der König';

  @override
  String get learnTheMostImportantPiece => 'Die wichtigste Figur';

  @override
  String get learnKingIntro => 'Du bist der König. Wenn du in der Schlacht fällst ist das Spiel verloren.';

  @override
  String get learnTheKingIsSlow => 'Der König ist langsam.';

  @override
  String get learnLastOne => 'Noch ein letztes Mal!';

  @override
  String get learnKingComplete => 'Du kannst jetzt den Befehlshaber befehligen!';

  @override
  String get learnTheKnight => 'Der Springer';

  @override
  String get learnItMovesInAnLShape => 'Er bewegt sich in einer L-Form';

  @override
  String get learnKnightIntro => 'Hier ist eine Herausforderung für dich. Der Springer ist... eine knifflige Figur.';

  @override
  String get learnKnightsHaveAFancyWay => 'Springer haben eine raffinierte Art herumzuhüpfen!';

  @override
  String get learnKnightsCanJumpOverObstacles => 'Springer können über Hindernisse springen! Entkomme und sammle die Sterne!';

  @override
  String get learnKnightComplete => 'Herzlichen Glückwunsch! Du beherrschst jetzt den Springer.';

  @override
  String get learnThePawn => 'Der Bauer';

  @override
  String get learnItMovesForwardOnly => 'Er kann sich nur vorwärts bewegen';

  @override
  String get learnPawnIntro => 'Bauern sind schwach, aber sie besitzen einiges an Potential.';

  @override
  String get learnPawnsMoveOneSquareOnly => 'Bauern bewegen sich nur um ein Feld. Aber wenn sie die andere Seite des Bretts erreichen werden sie zu einer stärkeren Figur!';

  @override
  String get learnMostOfTheTimePromotingToAQueenIsBest => 'Meistens ist eine Umwandlung zur Dame am besten. Doch manchmal kann ein Springer nützlich sein!';

  @override
  String get learnPawnsMoveForward => 'Bauern bewegen sich vorwärts, aber schlagen diagonal!';

  @override
  String get learnCaptureThenPromote => 'Schlage und wandle um!';

  @override
  String get learnUseAllThePawns => 'Nutze alle Bauern! Kein Zwang zur Umwandlung.';

  @override
  String get learnAPawnOnTheSecondRank => 'Ein Bauer auf der zweiten Reihe kann zwei Felder auf einmal ziehen!';

  @override
  String get learnGrabAllTheStarsNoNeedToPromote => 'Sammle alle Sterne! Kein Zwang zur Umwandlung.';

  @override
  String get learnPawnComplete => 'Herzlichen Glückwunsch! Bauern haben keine Geheimnisse mehr vor dir.';

  @override
  String get learnPawnPromotion => 'Bauernumwandlung';

  @override
  String get learnYourPawnReachedTheEndOfTheBoard => 'Dein Bauer hat das Ende des Bretts erreicht!';

  @override
  String get learnItNowPromotesToAStrongerPiece => 'Er wird jetzt in eine stärkere Figur umgewandelt.';

  @override
  String get learnSelectThePieceYouWant => 'Wähle die gewünschte Figur aus!';

  @override
  String get learnFundamentals => 'Grundlagen';

  @override
  String get learnCapture => 'Schlagen';

  @override
  String get learnTakeTheEnemyPieces => 'Schlage die gegnerischen Figuren';

  @override
  String get learnCaptureIntro => 'Finde die ungedeckten Figuren deines Gegners und schlage sie!';

  @override
  String get learnTakeTheBlackPieces => 'Schlage die schwarzen Figuren!';

  @override
  String get learnTakeTheBlackPiecesAndDontLoseYours => 'Schlage die schwarzen Figuren! Und verliere deine nicht.';

  @override
  String get learnCaptureComplete => 'Herzlichen Glückwunsch! Du weißt jetzt, wie man mit Schachfiguren kämpft!';

  @override
  String get learnProtection => 'Beschützen';

  @override
  String get learnKeepYourPiecesSafe => 'Beschütze deine Figuren';

  @override
  String get learnProtectionIntro => 'Finde die Figuren, die dein Gegner angreift und beschütze sie!';

  @override
  String get learnProtectionComplete => 'Herzlichen Glückwunsch! Eine nicht verlorene Figur ist eine gewonnene Figur!';

  @override
  String get learnEscape => 'Du wirst angegriffen! Entkomme der Bedrohung!';

  @override
  String get learnNoEscape => 'Es gibt kein Entrinnen, aber du kannst dich verteidigen!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'Lasse nicht zu, dass eine ungedeckte Figur geschlagen wird!';

  @override
  String get learnCombat => 'Kampf';

  @override
  String get learnCaptureAndDefendPieces => 'Schlage und verteidige die Figuren';

  @override
  String get learnCombatIntro => 'Ein guter Krieger beherrscht Angriff und Verteidigung gleichermaßen!';

  @override
  String get learnCombatComplete => 'Herzlichen Glückwunsch! Du weißt jetzt, wie man mit Schachfiguren kämpft!';

  @override
  String get learnCheckInOne => 'Schach in 1';

  @override
  String get learnAttackTheOpponentsKing => 'Greife den gegnerischen König an';

  @override
  String get learnCheckInOneIntro => 'Um deinen Gegner Schach zu setzen, greife seinen König an. Er muss ihn verteidigen!';

  @override
  String get learnCheckInOneGoal => 'Ziele in einem Zug auf den König!';

  @override
  String get learnCheckInOneComplete => 'Herzlichen Glückwunsch! Du hast deinen Gegner Schach gesetzt und ihn gezwungen, seinen König zu verteidigen!';

  @override
  String get learnOutOfCheck => 'Aus dem Schach heraus';

  @override
  String get learnDefendYourKing => 'Verteidige deinen König';

  @override
  String get learnOutOfCheckIntro => 'Du befindest dich im Schach! Du musst fliehen oder den Angriff blocken.';

  @override
  String get learnEscapeWithTheKing => 'Entkomme mit dem König!';

  @override
  String get learnTheKingCannotEscapeButBlock => 'Der König kann nicht entkommen, aber du kannst den Angriff blocken!';

  @override
  String get learnYouCanGetOutOfCheckByTaking => 'Du kannst dem Schach entkommen, indem du die angreifende Figur schlägst.';

  @override
  String get learnThisKnightIsCheckingThroughYourDefenses => 'Dieser Springer bietet durch deine Verteidigung hindurch Schach!';

  @override
  String get learnEscapeOrBlock => 'Entkomme mit dem König oder blocke den Angriff!';

  @override
  String get learnOutOfCheckComplete => 'Herzlichen Glückwunsch! Dein König kann nie geschlagen werden, stelle deshalb sicher, dass du dich gegen ein Schach verteidigen kannst!';

  @override
  String get learnMateInOne => 'Matt in einem Zug';

  @override
  String get learnDefeatTheOpponentsKing => 'Besiege den gegnerischen König';

  @override
  String get learnMateInOneIntro => 'Du gewinnst, wenn sich dein Gegner nicht gegen ein Schach verteidigen kann.';

  @override
  String get learnAttackYourOpponentsKing => 'Greife den gegnerischen König so an, dass er sich nicht verteidigen kann!';

  @override
  String get learnMateInOneComplete => 'Herzlichen Glückwunsch! So gewinnt man im Schach!';

  @override
  String get learnIntermediate => 'Mittleres Niveau';

  @override
  String get learnBoardSetup => 'Aufstellung';

  @override
  String get learnHowTheGameStarts => 'Wie das Spiel beginnt';

  @override
  String get learnBoardSetupIntro => 'Die beiden Armeen stehen einander gegenüber, bereit für die Schlacht.';

  @override
  String get learnThisIsTheInitialPosition => 'Dies ist die Ausgangsposition jeder Schachpartie. Mache einen beliebigen Zug, um fortzufahren.';

  @override
  String get learnFirstPlaceTheRooks => 'Setze zuerst die Türme! Sie stehen in den Ecken.';

  @override
  String get learnThenPlaceTheKnights => 'Platziere jetzt die Springer! Sie stehen neben den Türmen.';

  @override
  String get learnPlaceTheBishops => 'Platziere die Läufer! Sie stehen neben den Springern.';

  @override
  String get learnPlaceTheQueen => 'Platziere die Dame. Sie steht auf ihrer eigenen Farbe.';

  @override
  String get learnPlaceTheKing => 'Platziere den König! Direkt neben der Dame.';

  @override
  String get learnPawnsFormTheFrontLine => 'Bauern bilden die Front. Ziehe einen beliebigen Zug, um fortzufahren.';

  @override
  String get learnBoardSetupComplete => 'Herzlichen Glückwunsch! Du weißt jetzt, wie man die Schachfiguren aufstellt.';

  @override
  String get learnCastling => 'Rochade';

  @override
  String get learnEnPassant => 'En passant';

  @override
  String get learnTheSpecialKingMove => 'Der besondere Königszug';

  @override
  String get learnCastlingIntro => 'Bringe deinen König in Sicherheit und den Turm in Angriffsposition!';

  @override
  String get learnCastleKingSide => 'Bewege deinen König zwei Felder, um kurz zu rochieren!';

  @override
  String get learnCastleQueenSide => 'Bewege deinen König zwei Felder, um lang zu rochieren!';

  @override
  String get learnTheKnightIsInTheWay => 'Der Springer ist im Weg! Bewege ihn weg und rochiere dann kurz.';

  @override
  String get learnCastleKingSideMovePiecesFirst => 'Rochiere kurz! Du musst zuerst Figuren wegbewegen.';

  @override
  String get learnCastleQueenSideMovePiecesFirst => 'Rochiere lang! Du musst zuerst Figuren wegbewegen.';

  @override
  String get learnYouCannotCastleIfMoved => 'Du kannst nicht rochieren, wenn der König oder der Turm bereits bewegt wurden.';

  @override
  String get learnYouCannotCastleIfAttacked => 'Du kannst nicht rochieren, wenn der König auf seinem Weg bedroht wird. Blocke das Schach und rochiere dann!';

  @override
  String get learnFindAWayToCastleKingSide => 'Finde eine Möglichkeit,\nkurz zu rochieren!';

  @override
  String get learnFindAWayToCastleQueenSide => 'Finde eine Möglichkeit,\nlang zu rochieren!';

  @override
  String get learnCastlingComplete => 'Herzlichen Glückwunsch! Die Rochade ist in fast jedem Spiel empfehlenswert.';

  @override
  String get learnTheSpecialPawnMove => 'Der besondere Bauernzug';

  @override
  String get learnEnPassantIntro => 'Wenn der gegnerische Bauer zwei Felder gezogen ist, kannst du ihn schlagen als wenn er nur ein Feld gezogen wäre.';

  @override
  String get learnBlackJustMovedThePawnByTwoSquares => 'Schwarz hat seinen Bauern um zwei Felder bewegt!\nSchlage ihn en passant.';

  @override
  String get learnEnPassantOnlyWorksImmediately => 'En passant funktioniert nur \nunmittelbar nachdem der Gegner \nden Bauern bewegt hat.';

  @override
  String get learnEnPassantOnlyWorksOnFifthRank => 'En passant funktioniert nur, \nwenn sich dein Bauer auf der 5. Reihe befindet.';

  @override
  String get learnTakeAllThePawnsEnPassant => 'Schlage alle Bauern en passant!';

  @override
  String get learnEnPassantComplete => 'Herzlichen Glückwunsch! Du kannst jetzt en passant schlagen.';

  @override
  String get learnStalemate => 'Patt';

  @override
  String get learnTheGameIsADraw => 'Das Spiel ist Remis';

  @override
  String get learnStalemateIntro => 'Wenn ein Spieler nicht im Schach steht und über keinen zulässigen Zug verfügt, ist es ein Patt. Das Spiel endet Remis: Niemand gewinnt, niemand verliert.';

  @override
  String get learnStalemateGoal => 'Um Schwarz Patt zu setzen:\n- Schwarz kann sich nicht bewegen\n- Es wird kein Schach geboten.';

  @override
  String get learnStalemateComplete => 'Herzlichen Glückwunsch! Lieber Patt als Matt!';

  @override
  String get learnAdvanced => 'Fortgeschritten';

  @override
  String get learnPieceValue => 'Figurenwerte';

  @override
  String get learnEvaluatePieceStrength => 'Bewerte die Stärke der Figuren';

  @override
  String get learnPieceValueIntro => 'Figuren mit mehr Zugmöglichkeiten besitzen einen höheren Wert!\nDame = 9\nTurm = 5\nLäufer = 3\nSpringer = 3\nBauer = 1\nDer König ist unbezahlbar! Ihn zu verlieren bedeutet das Spiel zu verlieren.';

  @override
  String get learnQueenOverBishop => 'Schlage die Figur\nmit dem höchsten Wert!\nDame > Läufer';

  @override
  String get learnPieceValueExchange => 'Schlag die Figur mit dem höchsten Wert!\n Tausch keine höherwertige Figur gegen eine weniger wertvolle ab.';

  @override
  String get learnPieceValueLegal => 'Schlage die Figur mit dem höchsten Wert!\nStelle sicher, dass dein Zug erlaubt ist!';

  @override
  String get learnTakeThePieceWithTheHighestValue => 'Schlage die Figur \nmit dem höchsten Wert!';

  @override
  String get learnPieceValueComplete => 'Herzlichen Glückwunsch! Du kennst jetzt den Wert des Materials!\nDame = 9\nTurm = 5\nLäufer = 3\nSpringer = 3\nBauer = 1';

  @override
  String get learnCheckInTwo => 'Schach in zwei Zügen';

  @override
  String get learnTwoMovesToGiveCheck => 'Zwei Züge um Schach zu bieten';

  @override
  String get learnCheckInTwoIntro => 'Finde die richtige Kombination von zwei Zügen, die den gegnerischen König Schach setzt!';

  @override
  String get learnCheckInTwoGoal => 'Bedrohe den gegnerischen König in zwei Zügen!';

  @override
  String get learnCheckInTwoComplete => 'Herzlichen Glückwunsch! Du hast deinen Gegner Schach gesetzt und ihn zur Verteidigung seines Königs gezwungen!';

  @override
  String get learnWhatNext => 'Wie geht es weiter?';

  @override
  String get learnYouKnowHowToPlayChess => 'Glückwunsch, du weißt jetzt wie man Schach spielt! Möchtest du ein stärkerer Spieler werden?';

  @override
  String get learnRegister => 'Registrieren';

  @override
  String get learnGetAFreeLichessAccount => 'Erhalte ein kostenloses Benutzerkonto bei Lichess';

  @override
  String get learnPractice => 'Üben';

  @override
  String get learnLearnCommonChessPositions => 'Häufige Motive lernen';

  @override
  String get learnPuzzles => 'Taktikaufgaben';

  @override
  String get learnExerciseYourTacticalSkills => 'Trainiere deine taktischen Fähigkeiten';

  @override
  String get learnVideos => 'Videos';

  @override
  String get learnWatchInstructiveChessVideos => 'Sieh dir lehrreiche Schachvideos an';

  @override
  String get learnPlayPeople => 'Online spielen';

  @override
  String get learnOpponentsFromAroundTheWorld => 'Gegner aus der ganzen Welt';

  @override
  String get learnPlayMachine => 'Computerschach';

  @override
  String get learnTestYourSkillsWithTheComputer => 'Fordere den Computer heraus';

  @override
  String get learnLetsGo => 'Los geht\'s!';

  @override
  String learnStageX(String param) {
    return 'Level $param';
  }

  @override
  String get learnAwesome => 'Super!';

  @override
  String get learnExcellent => 'Ausgezeichnet!';

  @override
  String get learnGreatJob => 'Gute Arbeit!';

  @override
  String get learnPerfect => 'Perfekt!';

  @override
  String get learnOutstanding => 'Hervorragend!';

  @override
  String get learnWayToGo => 'Weiter so!';

  @override
  String get learnYesYesYes => 'Ja, ja, ja!';

  @override
  String get learnYoureGoodAtThis => 'Du bist gut!';

  @override
  String get learnNailedIt => 'Du hast den Nagel auf den Kopf getroffen.';

  @override
  String get learnRightOn => 'Auf den Punkt!';

  @override
  String learnStageXComplete(String param) {
    return 'Level $param beendet';
  }

  @override
  String get learnNext => 'Weiter';

  @override
  String learnNextX(String param) {
    return 'Als Nächstes: $param';
  }

  @override
  String get learnBackToMenu => 'Zurück zum Menü';

  @override
  String get learnPuzzleFailed => 'Aufgabe misslungen!';

  @override
  String get learnRetry => 'Erneut versuchen';

  @override
  String get patronDonate => 'Spenden';

  @override
  String get patronLichessPatron => 'Lichess Patron';

  @override
  String get patronBecomePatron => 'Werde Lichess Patron';

  @override
  String perfStatPerfStats(String param) {
    return '$param-Statistiken';
  }

  @override
  String get perfStatViewTheGames => 'Spiele anzeigen';

  @override
  String get perfStatProvisional => 'provisorisch';

  @override
  String get perfStatNotEnoughRatedGames => 'Nicht genügend gewertete Partien gespielt, um eine verlässliche Wertung zu erzielen.';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'Fortschritt über die letzten $param Spiele:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'Wertungsabweichung: $param.';
  }

  @override
  String perfStatRatingDeviationTooltip(String param1, String param2, String param3) {
    return 'Ein niedriger Wert bedeutet, dass die Wertungszahl stabiler ist. Über $param1 wird die Wertung als vorläufig betrachtet. Um in die Rangliste aufgenommen zu werden, sollte dieser Wert unter $param2 (Standardschach) oder $param3 (Varianten) liegen.';
  }

  @override
  String get perfStatTotalGames => 'Insgesamte Spiele';

  @override
  String get perfStatRatedGames => 'Gewertete Spiele';

  @override
  String get perfStatTournamentGames => 'Turnierspiele';

  @override
  String get perfStatBerserkedGames => 'Berserker-Partien';

  @override
  String get perfStatTimeSpentPlaying => 'Gesamtspielzeit';

  @override
  String get perfStatAverageOpponent => 'Durchschnittliche Gegnerwertung';

  @override
  String get perfStatVictories => 'Siege';

  @override
  String get perfStatDefeats => 'Niederlagen';

  @override
  String get perfStatDisconnections => 'Verbindungsabbrüche';

  @override
  String get perfStatNotEnoughGames => 'Nicht genügend Spiele gespielt';

  @override
  String perfStatHighestRating(String param) {
    return 'Höchste Wertungszahl: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'Niedrigste Wertungszahl: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return 'von $param1 zu $param2';
  }

  @override
  String get perfStatWinningStreak => 'Siegesserie';

  @override
  String get perfStatLosingStreak => 'Niederlagenserie';

  @override
  String perfStatLongestStreak(String param) {
    return 'Längste Serie: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'Aktuelle Serie: $param';
  }

  @override
  String get perfStatBestRated => 'Beste gewertete Siege';

  @override
  String get perfStatGamesInARow => 'In Folge gespielte Spiele';

  @override
  String get perfStatLessThanOneHour => 'Weniger als eine Stunde zwischen den Spielen';

  @override
  String get perfStatMaxTimePlaying => 'Maximale Spielzeit';

  @override
  String get perfStatNow => 'jetzt';

  @override
  String get practiceMakesPerfect => 'macht dein Schach perfekt';

  @override
  String get practiceSignUpToSaveYourProgress => 'Melde dich an, um deinen Fortschritt zu speichern';

  @override
  String get practiceSecHeadCheckmates => 'Mattvarianten';

  @override
  String get practiceSecHeadFundamentalTactics => 'Grundlegende Taktiken';

  @override
  String get practiceSecHeadAdvancedTactics => 'Fortgeschrittene Taktiken';

  @override
  String get practiceSecHeadPawnEndgames => 'Bauernendspiele';

  @override
  String get practiceSecHeadRookEndgames => 'Turmendspiele';

  @override
  String get practiceStNamPieceCheckmatesI => 'Figuren-Mattvarianten I';

  @override
  String get practiceStNamCheckmatePatternsI => 'Schachmatt-Muster I';

  @override
  String get practiceStNamCheckmatePatternsII => 'Schachmatt-Muster II';

  @override
  String get practiceStNamCheckmatePatternsIII => 'Schachmatt-Muster III';

  @override
  String get practiceStNamCheckmatePatternsIV => 'Schachmatt-Muster IV';

  @override
  String get practiceStNamPieceCheckmatesII => 'Figuren-Mattvarianten II';

  @override
  String get practiceStNamKnightAndBishopMate => 'Springer & Läufer Matt';

  @override
  String get practiceStNamThePin => 'Die Fesselung';

  @override
  String get practiceStNamTheSkewer => 'Der Spieß';

  @override
  String get practiceStNamTheFork => 'Die Gabel';

  @override
  String get practiceStNamDiscoveredAttacks => 'Abzugsangriffe';

  @override
  String get practiceStNamDoubleCheck => 'Doppelschach';

  @override
  String get practiceStNamOverloadedPieces => 'Überladene Figuren';

  @override
  String get practiceStNamZwischenzug => 'Zwischenzug';

  @override
  String get practiceStNamXRay => 'X-Ray';

  @override
  String get practiceStNamZugzwang => 'Zugzwang';

  @override
  String get practiceStNamInterference => 'Unterbrechung';

  @override
  String get practiceStNamGreekGift => 'Griechisches Geschenk';

  @override
  String get practiceStNamDeflection => 'Ablenkung';

  @override
  String get practiceStNamAttraction => 'Hinlenkung';

  @override
  String get practiceStNamUnderpromotion => 'Umwandlung ohne Dame';

  @override
  String get practiceStNamDesperado => 'Desperado';

  @override
  String get practiceStNamCounterCheck => 'Gegenschach';

  @override
  String get practiceStNamUndermining => 'Untergrabung';

  @override
  String get practiceStNamClearance => 'Räumung';

  @override
  String get practiceStNamKeySquares => 'Schlüsselfelder';

  @override
  String get practiceStNamOpposition => 'Opposition';

  @override
  String get practiceStNam7thRankRookPawn => 'Turm-Bauer auf der 7. Reihe';

  @override
  String get practiceStNamBasicRookEndgames => 'Grundlegende Turmendspiele';

  @override
  String get practiceStNamIntermediateRookEndings => 'Fortgeschrittene Turmendspiele';

  @override
  String get practiceStNamPracticalRookEndings => 'Praktische Turmendspiele';

  @override
  String get practiceStDesBasicCheckmates => 'Grundlegende Schachmatts';

  @override
  String get practiceStDesRecognizeThePatterns => 'Die Muster erkennen';

  @override
  String get practiceStDesChallengingCheckmates => 'Herausfordernde Schachmatts';

  @override
  String get practiceStDesInteractiveLesson => 'Interaktive Übung';

  @override
  String get practiceStDesPinItToWinIt => 'Fesseln, um zu gewinnen';

  @override
  String get practiceStDesYumSkewers => 'Lecker - Spieße!';

  @override
  String get practiceStDesUseTheForkLuke => 'Use the fork, Luke';

  @override
  String get practiceStDesIncludingDiscoveredChecks => 'Inklusive Abzugsschachs';

  @override
  String get practiceStDesAVeryPowerfulTactic => 'Eine sehr starke Taktik';

  @override
  String get practiceStDesTheyHaveTooMuchWork => 'Sie haben zu viele Aufgaben';

  @override
  String get practiceStDesInBetweenMoves => 'Zwischenzüge';

  @override
  String get practiceStDesAttackingThroughAnEnemyPiece => 'Durch eine gegnerische Figur hindurch angreifen';

  @override
  String get practiceStDesBeingForcedToMove => 'Zum Zug gezwungen werden';

  @override
  String get practiceStDesInterposeAPieceToGreatEffect => 'Eine Figur mit großer Wirkung dazwischenziehen';

  @override
  String get practiceStDesStudyTheGreekGiftSacrifice => 'Studiere das \"griechische Geschenk\"';

  @override
  String get practiceStDesDistractingADefender => 'Ablenkung eines Verteidigers';

  @override
  String get practiceStDesLureAPieceToABadSquare => 'Eine Figur auf ein schlechtes Feld locken';

  @override
  String get practiceStDesPromoteButNotToAQueen => 'Wandle um - Aber nicht zur Dame!';

  @override
  String get practiceStDesAPieceIsLostButItCanStillHelp => 'Eine Figur ist verloren, aber sie kann immer noch helfen';

  @override
  String get practiceStDesRespondToACheckWithACheck => 'Reagiere mit einem Schach auf ein Schach';

  @override
  String get practiceStDesRemoveTheDefendingPiece => 'Entferne die verteidigende Figur';

  @override
  String get practiceStDesGetOutOfTheWay => 'Aus dem Weg!';

  @override
  String get practiceStDesReachAKeySquare => 'Erreiche ein Schlüsselfeld';

  @override
  String get practiceStDesTakeTheOpposition => 'Nimm die Opposition';

  @override
  String get practiceStDesVersusAQueen => 'Gegen eine Dame';

  @override
  String get practiceStDesAndPassiveRookVsRook => 'Und passiver Turm gegen Turm';

  @override
  String get practiceStDesLucenaAndPhilidor => 'Lucena und Philidor-Stellung';

  @override
  String get practiceStDesBroadenYourKnowledge => 'Erweitere dein Wissen';

  @override
  String get practiceStDesRookEndingsWithSeveralPawns => 'Turmendspiele mit mehreren Bauern';

  @override
  String get preferencesPreferences => 'Einstellungen';

  @override
  String get preferencesDisplay => 'Anzeige';

  @override
  String get preferencesPrivacy => 'Privatsphäre';

  @override
  String get preferencesNotifications => 'Benachrichtigungen';

  @override
  String get preferencesPieceAnimation => 'Figurenanimation';

  @override
  String get preferencesMaterialDifference => 'Materialunterschied';

  @override
  String get preferencesBoardHighlights => 'Markierungen auf dem Brett (letzter Zug und Schach)';

  @override
  String get preferencesPieceDestinations => 'Zielfelder markieren (gültige Züge und Vorauszüge)';

  @override
  String get preferencesBoardCoordinates => 'Brettkoordinaten (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => 'Notation während des Spiels anzeigen';

  @override
  String get preferencesPgnPieceNotation => 'Zugnotation';

  @override
  String get preferencesChessPieceSymbol => 'Schachfigurensymbol';

  @override
  String get preferencesPgnLetter => 'Buchstaben (K, Q, R, B, N)';

  @override
  String get preferencesZenMode => 'Zen-Modus';

  @override
  String get preferencesShowPlayerRatings => 'Wertungszahl von Spielern anzeigen';

  @override
  String get preferencesShowFlairs => 'Spieler-Flairs anzeigen';

  @override
  String get preferencesExplainShowPlayerRatings => 'Versteckt alle Wertungen auf der Website, damit du dich voll auf das Schach zu konzentrieren kannst. Partien können immer noch gewertet sein, es geht nur darum, was du zu sehen bekommst.';

  @override
  String get preferencesDisplayBoardResizeHandle => 'Regler zum Ändern der Brettgröße anzeigen';

  @override
  String get preferencesOnlyOnInitialPosition => 'Nur in der Anfangsstellung';

  @override
  String get preferencesInGameOnly => 'Nur während einer Partie';

  @override
  String get preferencesExceptInGame => 'Außer in der Partie';

  @override
  String get preferencesChessClock => 'Schachuhr';

  @override
  String get preferencesTenthsOfSeconds => 'Zehntelsekunden';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => 'Wenn Restzeit < 10 Sekunden';

  @override
  String get preferencesHorizontalGreenProgressBars => 'Horizontale grüne Fortschrittsbalken';

  @override
  String get preferencesSoundWhenTimeGetsCritical => 'Ton, wenn die Zeit knapp wird';

  @override
  String get preferencesGiveMoreTime => 'Mehr Zeit geben';

  @override
  String get preferencesGameBehavior => 'Spielverhalten';

  @override
  String get preferencesHowDoYouMovePieces => 'Wie möchtest du die Figuren bewegen?';

  @override
  String get preferencesClickTwoSquares => 'Zwei Felder anklicken';

  @override
  String get preferencesDragPiece => 'Die Figur ziehen';

  @override
  String get preferencesBothClicksAndDrag => 'Klicken oder ziehen';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'Vorauszüge (Premoves), während der Gegner am Zug ist';

  @override
  String get preferencesTakebacksWithOpponentApproval => 'Zugrücknahme (mit Erlaubnis des Gegners)';

  @override
  String get preferencesInCasualGamesOnly => 'Nur in ungewerteten Partien';

  @override
  String get preferencesPromoteToQueenAutomatically => 'Automatische Umwandlung zur Dame';

  @override
  String get preferencesExplainPromoteToQueenAutomatically => 'Halte die STRG-Taste während der Umwandlung, um vorübergehend die automatische Umwandlung zu deaktivieren';

  @override
  String get preferencesWhenPremoving => 'Bei Vorauszug';

  @override
  String get preferencesClaimDrawOnThreefoldRepetitionAutomatically => 'Reklamiere automatisch Remis bei dreifacher Stellungswiederholung';

  @override
  String get preferencesWhenTimeRemainingLessThanThirtySeconds => 'Wenn Restzeit < 30 Sekunden';

  @override
  String get preferencesMoveConfirmation => 'Zugbestätigung';

  @override
  String get preferencesExplainCanThenBeTemporarilyDisabled => 'Kann während einer Partie mittels Brettmenü deaktiviert werden';

  @override
  String get preferencesInCorrespondenceGames => 'Im Fernschach';

  @override
  String get preferencesCorrespondenceAndUnlimited => 'Fernschach und unbegrenzt';

  @override
  String get preferencesConfirmResignationAndDrawOffers => 'Aufgabe und Remis-Angebote bestätigen';

  @override
  String get preferencesCastleByMovingTheKingTwoSquaresOrOntoTheRook => 'Rochade-Methode';

  @override
  String get preferencesCastleByMovingTwoSquares => 'Ziehe den König zwei Felder weit';

  @override
  String get preferencesCastleByMovingOntoTheRook => 'Ziehe den König auf den Turm';

  @override
  String get preferencesInputMovesWithTheKeyboard => 'Züge mit der Tastatur eingeben';

  @override
  String get preferencesInputMovesWithVoice => 'Züge per Spracheingabe eingeben';

  @override
  String get preferencesSnapArrowsToValidMoves => 'Pfeile markieren immer mögliche Züge';

  @override
  String get preferencesSayGgWpAfterLosingOrDrawing => 'Sage  \"Good game, well played\" (Gute Partie, gut gespielt) nach einer Niederlage oder einem Remis';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => 'Deine Einstellungen wurden gespeichert.';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => 'Auf dem Brett scrollen, um Züge durchzugehen';

  @override
  String get preferencesCorrespondenceEmailNotification => 'Tägliche E-Mail-Benachrichtigung, die deine Fernschachpartien auflistet';

  @override
  String get preferencesNotifyStreamStart => 'Streamer ist live';

  @override
  String get preferencesNotifyDirectMessage => 'Neue Direktnachricht';

  @override
  String get preferencesNotifyForumMentions => 'Forumserwähnungen';

  @override
  String get preferencesNotifyStudyInvites => 'Einladungen zu Studien';

  @override
  String get preferencesNotifyGameEvent => 'Neuigkeiten in Fernschachpartie';

  @override
  String get preferencesNotifyChallenge => 'Herausforderungen';

  @override
  String get preferencesNotifyTournamentStartReminders => 'Turnierstart-Erinnerungen';

  @override
  String get preferencesNotifyBroadcasts => 'Übertragungen';

  @override
  String get preferencesNotifyTimeAlarm => 'Zeit in Fernschachpartie neigt sich dem Ende zu';

  @override
  String get preferencesNotifyBell => 'Benachrichtigungs-Glocke auf Lichess';

  @override
  String get preferencesNotifyPush => 'Geräte-Benachrichtigung wenn du nicht auf Lichess bist';

  @override
  String get preferencesNotifyWeb => 'Browser';

  @override
  String get preferencesNotifyDevice => 'Gerät';

  @override
  String get preferencesBellNotificationSound => 'Glocken-Benachrichtigungston';

  @override
  String get preferencesBlindfold => 'Blindschach';

  @override
  String get preferencesShowClockOnTheLeft => 'Auf der linken Seite auf mobilen Geräten anzeigen';

  @override
  String get preferencesInlineNotation => 'Inline-Notation';

  @override
  String get preferencesShowMainlineAnalysis => 'Hauptvarianten-Analyse anzeigen';

  @override
  String get preferencesShowBestMoveArrows => 'Pfeile für die besten Züge anzeigen';

  @override
  String get preferencesShowManeuverArrows => 'Manöver-Pfeile anzeigen';

  @override
  String get preferencesShowGauge => 'Stellungsbewertungs-Balken anzeigen';

  @override
  String get preferencesShowMoveAnnotationsOnBoard => 'Zugnotation anzeigen';

  @override
  String get preferencesShowVariationArrows => 'Varianten-Pfeile anzeigen';

  @override
  String get preferencesShowLiveGlyphs => 'Live-Computeranalysen';

  @override
  String get preferencesShowUndefendedPieces => 'Nicht verteidigte Figuren anzeigen';

  @override
  String get preferencesShowPinnedPieces => 'Gefesselte Figuren anzeigen';

  @override
  String get preferencesShowCheckableKing => 'Mögliche Schachs anzeigen';

  @override
  String get preferencesShowTrappedPieces => 'Eingesperrte Figuren anzeigen';

  @override
  String get preferencesDisclosureMode => 'Varianten ausblenden aktivieren';

  @override
  String get preferencesGeneralSettings => 'Allgemein';

  @override
  String get preferencesMoveListSettings => 'Zugliste';

  @override
  String get preferencesBoardSettings => 'Brett';

  @override
  String get preferencesAnalysisSettings => 'Analyse-Einstellungen';

  @override
  String get preferencesManeuverArrowsHelp => 'Reihenfolge der Computerzüge für eine Figur';

  @override
  String get preferencesHoverOverSettingLabelsForHelp => 'Fahre mit deinem Mauszeiger über die Einstellungs-Label, um Hilfe zu erhalten';

  @override
  String get preferencesNetwork => 'Netzwerk';

  @override
  String get preferencesYouAreCurrentlyUsingDirectRouting => 'Du verwendest zurzeit direktes Routing.';

  @override
  String get preferencesYouAreCurrentlyUsingCdnRouting => 'Du verwendest zurzeit Routing durch das Content Delivery Network (CDN).';

  @override
  String get preferencesFrequentDisconnectsAdvice => 'Falls du häufig Verbindungsabbrüche hast, versuche das Routing zu ändern.';

  @override
  String get preferencesUseDirectRouting => 'Direktes Routing verwenden';

  @override
  String get preferencesUseCdnRouting => 'CDN-Routing verwenden';

  @override
  String get puzzlePuzzles => 'Taktikaufgaben';

  @override
  String get puzzlePuzzleThemes => 'Aufgabenthemen';

  @override
  String get puzzleRecommended => 'Empfohlen';

  @override
  String get puzzlePhases => 'Phasen';

  @override
  String get puzzleMotifs => 'Motive';

  @override
  String get puzzleAdvanced => 'Fortgeschritten';

  @override
  String get puzzleLengths => 'Längen';

  @override
  String get puzzleMates => 'Matts';

  @override
  String get puzzleMateThemes => 'Matt-Themen';

  @override
  String get puzzleGoals => 'Ziele';

  @override
  String get puzzleOrigin => 'Herkunft';

  @override
  String get puzzleSpecialMoves => 'Besondere Züge';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'Hat dir diese Aufgabe gefallen?';

  @override
  String get puzzleUpVote => 'Die Aufgabe gut bewerten';

  @override
  String get puzzleDownVote => 'Die Aufgabe schlecht bewerten';

  @override
  String get puzzleYourPuzzleRatingWillNotChange => 'Deine Aufgabenwertung wird sich nicht ändern. Beachte, dass Aufgaben kein Wettbewerb sind. Deine Wertung hilft, die geeignetsten Aufgaben für deine aktuelle Spielstärke auszuwählen.';

  @override
  String get puzzleFindTheBestMoveForWhite => 'Finde den besten Zug für Weiß.';

  @override
  String get puzzleFindTheBestMoveForBlack => 'Finde den besten Zug für Schwarz.';

  @override
  String get puzzleToGetPersonalizedPuzzles => 'Um personalisierte Aufgaben zu erhalten:';

  @override
  String puzzlePuzzleId(String param) {
    return 'Aufgabe $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => 'Aufgabe des Tages';

  @override
  String get puzzleDailyPuzzle => 'Taktikaufgabe des Tages';

  @override
  String get puzzleClickToSolve => 'Zum Lösen klicken';

  @override
  String get puzzleGoodMove => 'Guter Zug';

  @override
  String get puzzleBestMove => 'Bester Zug!';

  @override
  String get puzzleKeepGoing => 'Mach weiter…';

  @override
  String get puzzlePuzzleSuccess => 'Korrekt!';

  @override
  String get puzzlePuzzleComplete => 'Aufgabe abgeschlossen!';

  @override
  String get puzzleByOpenings => 'Nach Eröffnungen';

  @override
  String get puzzlePuzzlesByOpenings => 'Aufgaben nach Eröffnungen';

  @override
  String get puzzleOpeningsYouPlayedTheMost => 'Eröffnungen, die du am meisten in gewerteten Spielen gespielt hast';

  @override
  String get puzzleUseFindInPage => 'Benutze \"Suche in Seite\" im Browser-Menü, um deine Lieblingseröffnung zu finden!';

  @override
  String get puzzleUseCtrlF => 'Mit <Strg>+<f> findest du deine Lieblingseröffnung!';

  @override
  String get puzzleNotTheMove => 'Das ist nicht der Zug!';

  @override
  String get puzzleTrySomethingElse => 'Versuche etwas anderes.';

  @override
  String puzzleRatingX(String param) {
    return 'Wertung: $param';
  }

  @override
  String get puzzleHidden => 'versteckt';

  @override
  String puzzleFromGameLink(String param) {
    return 'Aus der Partie $param';
  }

  @override
  String get puzzleContinueTraining => 'Training fortsetzen';

  @override
  String get puzzleDifficultyLevel => 'Schwierigkeitsgrad';

  @override
  String get puzzleNormal => 'Normal';

  @override
  String get puzzleEasier => 'Einfacher';

  @override
  String get puzzleEasiest => 'Am einfachsten';

  @override
  String get puzzleHarder => 'Schwieriger';

  @override
  String get puzzleHardest => 'Am schwierigsten';

  @override
  String get puzzleExample => 'Beispiel';

  @override
  String get puzzleAddAnotherTheme => 'Ein weiteres Motiv hinzufügen';

  @override
  String get puzzleNextPuzzle => 'Nächste Aufgabe';

  @override
  String get puzzleJumpToNextPuzzleImmediately => 'Sofort zur nächsten Aufgabe springen';

  @override
  String get puzzlePuzzleDashboard => 'Aufgabenübersicht';

  @override
  String get puzzleImprovementAreas => 'Verbesserungsbereiche';

  @override
  String get puzzleStrengths => 'Stärken';

  @override
  String get puzzleHistory => 'Aufgabenverlauf';

  @override
  String get puzzleSolved => 'gelöst';

  @override
  String get puzzleFailed => 'falsch';

  @override
  String get puzzleStreakDescription => 'Löse schwieriger werdende Aufgaben und baue eine Erfolgsserie auf. Es gibt keine Uhr, also nimm dir Zeit. Ein falscher Zug und es ist vorbei! Du kannst jedoch einen Zug pro Sitzung überspringen.';

  @override
  String puzzleYourStreakX(String param) {
    return 'Deine Erfolgsserie: $param';
  }

  @override
  String get puzzleStreakSkipExplanation => 'Überspringe diesen Zug, um deine Antwortserie zu bewahren! Dies funktioniert nur einmal pro Durchlauf.';

  @override
  String get puzzleContinueTheStreak => 'Erfolgsserie fortsetzen';

  @override
  String get puzzleNewStreak => 'Neue Erfolgsserie';

  @override
  String get puzzleFromMyGames => 'Aus meinen Partien';

  @override
  String get puzzleLookupOfPlayer => 'Suche Aufgaben aus den Partien eines Spielers';

  @override
  String get puzzleSearchPuzzles => 'Aufgaben suchen';

  @override
  String get puzzleFromMyGamesNone => 'Es befinden sich keine Aufgaben aus deinen Partien in der Datenbank, aber Lichess schätzt dich immer noch sehr.\n\nSpiele Schnellschach und klassische Partien, um deine Chancen zu erhöhen, dass eine Aufgabe aus deinen Partien hinzugefügt wird!';

  @override
  String get puzzlePuzzleDashboardDescription => 'Trainiere, analysiere, verbessere';

  @override
  String puzzlePercentSolved(String param) {
    return '$param gelöst';
  }

  @override
  String get puzzleNoPuzzlesToShow => 'Es gibt nichts zu zeigen, löse zuerst ein paar Aufgaben!';

  @override
  String get puzzleImprovementAreasDescription => 'Übe das, um deinen Fortschritt zu optimieren!';

  @override
  String get puzzleStrengthDescription => 'Bei diesen Themen schneidest du am besten ab';

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mal gespielt',
      one: '$count mal gespielt',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsBelowYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punkte unter deiner Aufgabenwertung',
      one: 'Ein Punkt unter deiner Aufgaben-Wertung',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPointsAboveYourPuzzleRating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punkte über deiner Aufgabenwertung',
      one: 'Ein Punkt über deiner Aufgabenwertung',
    );
    return '$_temp0';
  }

  @override
  String puzzlePuzzlesFoundInUserGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben in den Partien von $param2 gefunden',
      one: 'Eine Aufgabe in den Partien von $param2 gefunden',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gespielt',
      one: '$count gespielt',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zu wiederholen',
      one: '$count zu wiederholen',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvancedPawn => 'Vorgerückter Bauer';

  @override
  String get puzzleThemeAdvancedPawnDescription => 'Einer deiner Bauern ist tief in die gegnerische Stellung vorgerückt und droht möglicherweise umzuwandeln.';

  @override
  String get puzzleThemeAdvantage => 'Vorteil';

  @override
  String get puzzleThemeAdvantageDescription => 'Nutze deine Chance, um einen entscheidenden Vorteil zu erlangen. (200 Hundertstel-Bauern ≤ Bewertung ≤ 600 Hundertstel-Bauern)';

  @override
  String get puzzleThemeAnastasiaMate => 'Anastasia-Matt';

  @override
  String get puzzleThemeAnastasiaMateDescription => 'Ein Springer und ein Turm bzw. eine Dame arbeiten zusammen, um den gegnerischen König zwischen dem Brettrand und einer seiner eigenen Figuren einzuschließen.';

  @override
  String get puzzleThemeArabianMate => 'Arabisches Matt';

  @override
  String get puzzleThemeArabianMateDescription => 'Ein Springer und ein Turm arbeiten zusammen, um den gegnerischen König in einer Ecke des Bretts matt zu setzen.';

  @override
  String get puzzleThemeAttackingF2F7 => 'Angriff auf f2 oder f7';

  @override
  String get puzzleThemeAttackingF2F7Description => 'Ein Angriff, der sich auf den Bauern auf f2 oder f7 konzentriert, wie z. B. bei der Fegatello-Variante.';

  @override
  String get puzzleThemeAttraction => 'Hinlenkung oder \"Magnet\"';

  @override
  String get puzzleThemeAttractionDescription => 'Ein Abtausch oder Opfer, der eine gegnerische Figur auf ein Feld einlädt oder zwingt, was eine Folgetaktik erlaubt.';

  @override
  String get puzzleThemeBackRankMate => 'Grundreihenmatt';

  @override
  String get puzzleThemeBackRankMateDescription => 'Setze den König auf der Grundreihe matt, wenn er dort durch seine eigenen Figuren blockiert wird.';

  @override
  String get puzzleThemeBalestraMate => 'Balestra-Matt';

  @override
  String get puzzleThemeBalestraMateDescription => 'Ein Läufer setzt Matt während die Dame die verbleibenden Fluchtfelder blockiert';

  @override
  String get puzzleThemeBlindSwineMate => 'Blinder-Säue-Matt';

  @override
  String get puzzleThemeBlindSwineMateDescription => 'Zwei Türme arbeiten zusammen, um den König auf einer Fläche von 2x2 Feldern Matt zu setzen.';

  @override
  String get puzzleThemeBishopEndgame => 'Läuferendspiel';

  @override
  String get puzzleThemeBishopEndgameDescription => 'Ein Endspiel nur mit Läufern und Bauern.';

  @override
  String get puzzleThemeBodenMate => 'Boden-Matt';

  @override
  String get puzzleThemeBodenMateDescription => 'Zwei angreifende Läufer auf sich kreuzenden Diagonalen setzen den König matt, der durch eigene Figuren behindert wird.';

  @override
  String get puzzleThemeCastling => 'Rochade';

  @override
  String get puzzleThemeCastlingDescription => 'Bringe deinen König in Sicherheit und den Turm in Angriffsposition.';

  @override
  String get puzzleThemeCapturingDefender => 'Schlage den Verteidiger';

  @override
  String get puzzleThemeCapturingDefenderDescription => 'Ein Verteidiger einer Figur (oder eines Feldes) wird geschlagen, wodurch das eigentliche Ziel die Deckung verliert.';

  @override
  String get puzzleThemeCollinearMove => 'Kollinearer Zug';

  @override
  String get puzzleThemeCollinearMoveDescription => 'Zwei gegnerische Figuren stehen sich gegenüber und eine zieht vorbei auf der Angriffslinie vorbei, ohne die gegnerische Figur zu schlagen.';

  @override
  String get puzzleThemeCornerMate => 'Eck-Matt';

  @override
  String get puzzleThemeCornerMateKnightDeliversDescription => 'Sperre den König in einer Ecke des Bretts mittels Turm oder Dame ein, um dann mit einem Springer Matt zu setzen.';

  @override
  String get puzzleThemeCrushing => 'Vernichtend';

  @override
  String get puzzleThemeCrushingDescription => 'Finde den gegnerischen Patzer, um einen vernichtenden Vorteil zu erhalten. (Bewertung ≥ 600 Hundertstel-Bauern)';

  @override
  String get puzzleThemeDiscoveredCheck => 'Abzugsschach';

  @override
  String get puzzleThemeDiscoveredCheckDescription => 'Bewege eine Figur, um mit einer anderen versteckten Figur ein Schach zu gebe, was oft zu entscheidendem Vorteil führt.';

  @override
  String get puzzleThemeDoubleBishopMate => 'Läuferpaarmatt';

  @override
  String get puzzleThemeDoubleBishopMateDescription => 'Zwei angreifende Läufer auf nebeneinander liegenden Diagonalen setzen den König matt, der durch eigene Figuren behindert wird.';

  @override
  String get puzzleThemeDovetailMate => 'Sternmatt';

  @override
  String get puzzleThemeDovetailMateDescription => 'Eine Dame setzt den nebenstehenden König matt, dessen einzigen zwei Fluchtfelder durch eigene Figuren verstellt sind.';

  @override
  String get puzzleThemeEquality => 'Ausgleich';

  @override
  String get puzzleThemeEqualityDescription => 'Komme aus einer verlorenen Stellung zurück und sichere dir ein Remis oder eine ausgeglichene Stellung. (Bewertung ≤ 200 Hundertstel-Bauern)';

  @override
  String get puzzleThemeKingsideAttack => 'Angriff auf den Königsflügel';

  @override
  String get puzzleThemeKingsideAttackDescription => 'Ein Angriff auf den gegnerischen König, nachdem dieser auf den Königsflügel rochiert hat.';

  @override
  String get puzzleThemeClearance => 'Räumung';

  @override
  String get puzzleThemeClearanceDescription => 'Ein Zug, oft mit Tempo, der ein Feld, eine Linie oder Diagonale für ein nachfolgendes taktisches Motiv öffnet.';

  @override
  String get puzzleThemeDefensiveMove => 'Verteidigungszug';

  @override
  String get puzzleThemeDefensiveMoveDescription => 'Ein präziser Zug oder eine Zugfolge, die benötigt wird, um kein Material oder einen anderen Vorteil zu verlieren.';

  @override
  String get puzzleThemeDeflection => 'Ablenkung';

  @override
  String get puzzleThemeDeflectionDescription => 'Ein Zug, der eine gegnerische Figur von einer anderen Aufgabe ablenkt, wie zum Beispiel dem Schutz eines wichtigen Felds. Manchmal auch \"Überlastung\" genannt.';

  @override
  String get puzzleThemeDiscoveredAttack => 'Abzugsangriff';

  @override
  String get puzzleThemeDiscoveredAttackDescription => 'Ziehe eine Figur, die zuvor einen Angriff durch eine andere langschrittige Figur blockierte, wie einen Springer aus dem Weg eines Turms.';

  @override
  String get puzzleThemeDoubleCheck => 'Doppelschach';

  @override
  String get puzzleThemeDoubleCheckDescription => 'Schachgebot mit zwei Figuren gleichzeitig als Ergebnis eines Abzugsangriffs, bei dem sowohl die abziehende als auch die zuvor blockierte Figur den gegnerischen König angreifen.';

  @override
  String get puzzleThemeEndgame => 'Endspiel';

  @override
  String get puzzleThemeEndgameDescription => 'Eine Taktik in der letzten Phase der Partie.';

  @override
  String get puzzleThemeEnPassant => 'En passant';

  @override
  String get puzzleThemeEnPassantAdjacentCaptureDescription => 'Eine Taktik, die die Schachregel \"en passant\" einbezieht, bei der ein Bauer einen gegnerischen Bauer schlagen kann, der an ihm mit seinem Doppelschritt aus der Ausgangsstellung vorbeigegangen ist.';

  @override
  String get puzzleThemeEpauletteMate => 'Epaulette-Matt';

  @override
  String get puzzleThemeEpauletteMateDescription => 'Zwei benachbarte Fluchtfelder für einen im Schach stehenden König werden von anderen Figuren besetzt.';

  @override
  String get puzzleThemeExposedKing => 'Exponierter König';

  @override
  String get puzzleThemeExposedKingDescription => 'Eine Taktik, bei der der König nur von wenigen Figuren verteidigt wird, was oft zum Matt führt.';

  @override
  String get puzzleThemeFork => 'Gabel';

  @override
  String get puzzleThemeForkOpposingPiecesDescription => 'Ein Zug, bei dem eine Figur zwei oder mehr gegnerische Figuren gleichzeitig angreift.';

  @override
  String get puzzleThemeHangingPiece => 'Hängende Figur';

  @override
  String get puzzleThemeHangingPieceDescription => 'Eine Taktik, bei der eine gegnerische Figur nicht oder nur unzureichend gedeckt ist und deshalb mit Vorteil geschlagen werden kann.';

  @override
  String get puzzleThemeHookMate => 'Hakenmatt';

  @override
  String get puzzleThemeHookMateOpposingPawnDescription => 'Schachmatt mit einem Turm, Springer und Bauern, bei dem ein gegnerischer Bauer den Fluchtweg des Königs blockiert.';

  @override
  String get puzzleThemeInterference => 'Unterbrechung';

  @override
  String get puzzleThemeInterferenceDescription => 'Eine Figur zwischen zwei gegnerischen Figuren ziehen, um eine oder beide gegnerische Figuren ungedeckt zu lassen, wie etwa einen Springer auf einem gedeckten Feld zwischen zwei Türmen.';

  @override
  String get puzzleThemeIntermezzo => 'Zwischenzug';

  @override
  String get puzzleThemeIntermezzoDescription => 'Anstatt den erwarteten Zug zu spielen, schiebe einen anderen Zug dazwischen, der eine sofortige Drohung aufstellt, welche der Gegner beantworten muss.';

  @override
  String get puzzleThemeKillBoxMate => 'Killbox Matt';

  @override
  String get puzzleThemeKillBoxMateDescription => 'Ein Turm befindet sich neben dem gegnerischen König und wird durch die Dame unterstützt, welche ebenfalls die Fluchtfelder des Königs blockiert. Der Turm und die Dame halten den gegnerischen König in einer 3x3 \"Killbox\".';

  @override
  String get puzzleThemePillsburysMate => 'Pillsbury-Matt';

  @override
  String get puzzleThemePillsburyMateRookAndBishopDescription => 'Der Turm setzt den König Matt, während der Läufer hilft, ihn zu beschränken.';

  @override
  String get puzzleThemeMorphysMate => 'Morphys Matt';

  @override
  String get puzzleThemeMorphyMateBishopAndRookDescription => 'Der Läufer setzt den König Matt, während der Turm hilft, ihn zu beschränken.';

  @override
  String get puzzleThemeSwallowstailMate => 'Schwalbenschwanz-Matt';

  @override
  String get puzzleThemeSwallowstailMateDescription => 'Ein Mattmuster, das dem Erscheinungsbild eines Schwalbenschwanzes ähnelt, ähnlich einer V-Form.';

  @override
  String get puzzleThemeTriangleMate => 'Dreiecks-Matt';

  @override
  String get puzzleThemeTriangleMateDescription => 'Die Dame und der Turm bilden auf derselben Reihe oder Linie und im Abstand von einem Feld mit dem gegnerischen König ein Dreieck.';

  @override
  String get puzzleThemeVukovicMate => 'Vukovic-Matt';

  @override
  String get puzzleThemeVukovicMateDescription => 'Ein Turm und ein Springer arbeiten zusammen, den König matt zu setzen. Der Turm setzt matt zusammen mit einer dritten Figur, und der Springer nimmt dem König die Fluchtfelder.';

  @override
  String get puzzleThemeKnightEndgame => 'Springerendspiel';

  @override
  String get puzzleThemeKnightEndgameDescription => 'Ein Endspiel nur mit Springern und Bauern.';

  @override
  String get puzzleThemeLong => 'Mehrzügige Aufgabe';

  @override
  String get puzzleThemeLongDescription => 'Drei Züge zum Sieg.';

  @override
  String get puzzleThemeMaster => 'Meisterpartien';

  @override
  String get puzzleThemeMasterDescription => 'Aufgaben aus Partien von Spielern mit Titel.';

  @override
  String get puzzleThemeMasterVsMaster => 'Partien von Meistern gegen Meister';

  @override
  String get puzzleThemeMasterVsMasterDescription => 'Aufgaben aus Partien zwischen zwei Spielern mit Titel.';

  @override
  String get puzzleThemeMate => 'Matt';

  @override
  String get puzzleThemeMateDescription => 'Gewinne die Partie mit Stil.';

  @override
  String get puzzleThemeMateIn1 => 'Matt in 1';

  @override
  String get puzzleThemeMateIn1Description => 'Mattsetzen in einem Zug.';

  @override
  String get puzzleThemeMateIn2 => 'Matt in 2';

  @override
  String get puzzleThemeMateIn2Description => 'Mattsetzen in zwei Zügen.';

  @override
  String get puzzleThemeMateIn3 => 'Matt in 3';

  @override
  String get puzzleThemeMateIn3Description => 'Mattsetzen in drei Zügen.';

  @override
  String get puzzleThemeMateIn4 => 'Matt in 4';

  @override
  String get puzzleThemeMateIn4Description => 'Mattsetzen in vier Zügen.';

  @override
  String get puzzleThemeMateIn5 => 'Matt in 5 oder mehr';

  @override
  String get puzzleThemeMateIn5Description => 'Finde eine lange, mattsetzende Zugfolge.';

  @override
  String get puzzleThemeMiddlegame => 'Mittelspiel';

  @override
  String get puzzleThemeMiddlegameDescription => 'Eine Taktik in der zweiten Phase des Spiels.';

  @override
  String get puzzleThemeOneMove => 'Einzügige Aufgabe';

  @override
  String get puzzleThemeOneMoveDescription => 'Eine Aufgabe, die nur einen Zug erfordert.';

  @override
  String get puzzleThemeOpening => 'Eröffnung';

  @override
  String get puzzleThemeOpeningDescription => 'Eine Taktik in der ersten Phase der Partie.';

  @override
  String get puzzleThemeOperaMate => 'Opern Matt';

  @override
  String get puzzleThemeOperaMateDescription => 'Stelle den König mithilfe deines Turms ins Schach und benutze einen Läufer, um den Turm zu verteidigen.';

  @override
  String get puzzleThemePawnEndgame => 'Bauernendspiel';

  @override
  String get puzzleThemePawnEndgameDescription => 'Ein Endspiel nur mit Bauern.';

  @override
  String get puzzleThemePin => 'Fesselung';

  @override
  String get puzzleThemePinDescription => 'Eine Taktik mit Fesselung, bei der eine Figur sich nicht bewegen kann, ohne einen Angriff auf eine höherwertige Figur zuzulassen.';

  @override
  String get puzzleThemePromotion => 'Bauernumwandlung';

  @override
  String get puzzleThemePromotePawnToQueenRookOrMinor => 'Wandle einen deiner Bauern zu einer Dame, zu einem Turm oder zu einer Leichtfigur um.';

  @override
  String get puzzleThemeQueenEndgame => 'Damenendspiel';

  @override
  String get puzzleThemeQueenEndgameDescription => 'Ein Endspiel nur mit Damen und Bauern.';

  @override
  String get puzzleThemeQueenRookEndgame => 'Damen- und Turmendspiel';

  @override
  String get puzzleThemeQueenRookEndgameDescription => 'Ein Endspiel nur mit Damen, Türmen und Bauern.';

  @override
  String get puzzleThemeQueensideAttack => 'Angriff auf den Damenflügel';

  @override
  String get puzzleThemeQueensideAttackDescription => 'Ein Angriff auf den gegnerischen König, nachdem dieser auf den Damenflügel rochiert hat.';

  @override
  String get puzzleThemeQuietMove => 'Stiller Zug';

  @override
  String get puzzleThemeQuietMoveDescription => 'Ein Zug, der weder Schach gibt noch schlägt noch unmittelbar zu schlagen droht, aber eine versteckte unvermeidliche Bedrohung durch einen späteren Zug vorbereitet.';

  @override
  String get puzzleThemeRookEndgame => 'Turmendspiel';

  @override
  String get puzzleThemeRookEndgameDescription => 'Ein Endspiel nur mit Türmen und Bauern.';

  @override
  String get puzzleThemeSacrifice => 'Opfer';

  @override
  String get puzzleThemeSacrificeDescription => 'Eine Taktik mit kurzfristigem Materialverlust, um nach einer erzwungenen Zugfolge wieder einen Vorteil zu erlangen.';

  @override
  String get puzzleThemeShort => 'Kurze Aufgabe';

  @override
  String get puzzleThemeShortDescription => 'Zwei Züge zum Sieg.';

  @override
  String get puzzleThemeSkewer => 'Spieß (Hinterstellung)';

  @override
  String get puzzleThemeSkewerDescription => 'Ein Motiv mit einer angegriffenen, hochwertigen Figur, deren Wegziehen erlaubt, dass eine niederwertige Figur hinter ihr geschlagen oder angegriffen werden kann, das Gegenteil einer Fesselung.';

  @override
  String get puzzleThemeSmotheredMate => 'Ersticktes Matt';

  @override
  String get puzzleThemeSmotheredMateDescription => 'Ein Matt durch einen Springer, in dem der mattgesetzte König sich nicht bewegen kann, weil er von seinen eigenen Figuren umgeben (also erstickt) wird.';

  @override
  String get puzzleThemeSuperGM => 'Super-Großmeister-Partien';

  @override
  String get puzzleThemeSuperGMDescription => 'Aufgaben aus Partien, die von den besten Spielern der Welt bestritten wurden.';

  @override
  String get puzzleThemeTrappedPiece => 'Gefangene Figur';

  @override
  String get puzzleThemeTrappedPieceDescription => 'Eine Figur kann dem Schlagen nicht entgehen, weil ihre Zugmöglichkeiten begrenzt wurden.';

  @override
  String get puzzleThemeUnderPromotion => 'Unterverwandlung';

  @override
  String get puzzleThemeUnderPromotionDescription => 'Umwandlung in einen Springer, Läufer oder Turm.';

  @override
  String get puzzleThemeVeryLong => 'Sehr lange Aufgabe';

  @override
  String get puzzleThemeVeryLongDescription => 'Vier oder mehr Züge zum Gewinn.';

  @override
  String get puzzleThemeXRayAttack => 'Röntgen-Angriff';

  @override
  String get puzzleThemeXRayAttackDescription => 'Eine Figur attackiert oder verteidigt ein Feld durch eine gegnerische Figur hindurch.';

  @override
  String get puzzleThemeZugzwang => 'Zugzwang';

  @override
  String get puzzleThemeZugzwangDescription => 'Der Gegner ist in der Anzahl seiner Züge limitiert und jeder seiner Züge verschlechtert seine Stellung.';

  @override
  String get puzzleThemeMix => 'Gesunder Mix';

  @override
  String get puzzleThemeMixDescription => 'Ein bisschen von allem. Du weißt nicht, was dich erwartet, deshalb bleibst du bereit für alles! Genau wie in echten Partien.';

  @override
  String get puzzleThemePlayerGames => 'Partien von Spielern';

  @override
  String get puzzleThemePlayerGamesDescription => 'Suche Aufgaben, die aus deinen Partien, oder den Partien eines anderen Spielers generiert wurden.';

  @override
  String puzzleThemePuzzleDownloadInformation(String param) {
    return 'Diese Aufgaben sind öffentlich zugänglich und können unter $param heruntergeladen werden.';
  }

  @override
  String get recapAwaitQuestion => 'Was hast du dieses Jahr alles gemacht?';

  @override
  String recapRecapReady(String param) {
    return 'Deine $param Zusammenfassung ist da!';
  }

  @override
  String get searchSearch => 'Suche';

  @override
  String get searchSortBy => 'Sortieren nach';

  @override
  String get settingsSettings => 'Einstellungen';

  @override
  String get settingsCloseAccount => 'Benutzerkonto schließen';

  @override
  String get settingsManagedAccountCannotBeClosed => 'Dein Konto wird verwaltet und kann nicht geschlossen werden.';

  @override
  String get settingsCantOpenSimilarAccount => 'Du darfst kein neues Benutzerkonto mit dem gleichen Namen eröffnen, selbst wenn die Groß-/Kleinschreibung unterschiedlich ist.';

  @override
  String get settingsCancelKeepAccount => 'Abbrechen und meinen Account behalten';

  @override
  String get settingsCloseAccountAreYouSure => 'Bist du sicher, dass du deinen Account schließen möchtest?';

  @override
  String get settingsThisAccountIsClosed => 'Dieses Benutzerkonto ist geschlossen.';

  @override
  String get settingsWereSorryToSeeYouGo => 'Schade, dass du uns verlässt.';

  @override
  String get settingsCloseAccountForeverLabel => 'Für immer schließen: Wiederöffnen unmöglich machen';

  @override
  String get settingsCloseAccountForeverWarning => 'Die spätere Wiedereröffnung des Kontos verhindern. Wenn du dieses Häkchen anklickst, werden selbst Administratoren nicht in der Lage sein, dein Konto auf Anfrage wiederzueröffnen.';

  @override
  String get settingsDeleteYourAccount => 'Dein Benutzerkonto löschen';

  @override
  String get settingsDeleteAccountWarning => 'Sobald du dein Konto gelöscht hast, wird es von Lichess entfernt und unsere Administratoren werden nicht in der Lage sein, es für dich wiederherzustellen.';

  @override
  String settingsWouldYouLikeToXInstead(String param) {
    return 'Möchtest du stattdessen $param?';
  }

  @override
  String get settingsCloseYourAccount => 'dein Benutzerkonto schließen';

  @override
  String get settingsDeleteAccountConfirmText => 'Ich verstehe, dass gelöschte Benutzerkonten nicht wiederhergestellt werden können';

  @override
  String get challengeAFriend => 'Einen Freund herausfordern';

  @override
  String get playAgainstComputer => 'Gegen den Computer spielen';

  @override
  String get gameMode => 'Spielmodus';

  @override
  String get createLobbyGame => 'Neue Partie erstellen';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => 'Versende diese URL, um jemanden zum Spiel einzuladen';

  @override
  String get gameOver => 'Partie beendet';

  @override
  String get waitingForOpponent => 'Auf den Gegner warten';

  @override
  String get orLetYourOpponentScanQrCode => 'Oder lass deinen Gegner diesen QR-Code scannen';

  @override
  String get reusableChallengeUrl => 'Wiederverwendbare Herausforderungs-URL';

  @override
  String get permanentLinkForAnyoneToChallengeYou => 'Ein permanenter Link für jeden, der dich mit genau diesen Einstellungen herausfordert.';

  @override
  String get waiting => 'Warten';

  @override
  String get yourTurn => 'Du bist am Zug';

  @override
  String aiNameLevelAiLevel(String param1, String param2) {
    return '$param1 Stufe $param2';
  }

  @override
  String get level => 'Stufe';

  @override
  String get strength => 'Spielstärke';

  @override
  String get toggleTheChat => 'Chat ein-/ausblenden';

  @override
  String get chat => 'Chat';

  @override
  String get resign => 'Aufgeben';

  @override
  String get checkmate => 'Schachmatt';

  @override
  String get stalemate => 'Patt';

  @override
  String get white => 'Weiß';

  @override
  String get black => 'Schwarz';

  @override
  String get asWhite => 'mit Weiß';

  @override
  String get asBlack => 'mit Schwarz';

  @override
  String get randomColor => 'Zufällige Farbe';

  @override
  String get createAGame => 'Neue Partie';

  @override
  String get createTheGame => 'Neue Partie erstellen';

  @override
  String get whiteIsVictorious => 'Weiß gewinnt';

  @override
  String get blackIsVictorious => 'Schwarz gewinnt';

  @override
  String get youPlayTheWhitePieces => 'Du spielst mit den weißen Figuren';

  @override
  String get youPlayTheBlackPieces => 'Du spielst mit den schwarzen Figuren';

  @override
  String get itsYourTurn => 'Du bist am Zug!';

  @override
  String get cheatDetected => 'Betrug erkannt';

  @override
  String get kingInTheCenter => 'König im Zentrum';

  @override
  String get threeChecks => 'Dreimal Schach gegeben';

  @override
  String get raceFinished => 'Rennen beendet';

  @override
  String get variantEnding => 'Ende der Variante';

  @override
  String get newOpponent => 'Neuer Gegner';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => 'Dein Gegner möchte eine neue Partie mit dir spielen';

  @override
  String get joinTheGame => 'Der Partie beitreten';

  @override
  String get whitePlays => 'Weiß am Zug';

  @override
  String get blackPlays => 'Schwarz am Zug';

  @override
  String get opponentLeftChoices => 'Dein Gegner hat die Partie verlassen. Du kannst den Sieg beanspruchen, das Spiel Remis erklären oder warten.';

  @override
  String get forceResignation => 'Sieg beanspruchen';

  @override
  String get forceDraw => 'Remis erklären';

  @override
  String get talkInChat => 'Bitte sei freundlich im Chat!';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'Die erste Person, die diese URL aufruft, wird dein Gegner.';

  @override
  String get whiteResigned => 'Weiß hat aufgegeben';

  @override
  String get blackResigned => 'Schwarz hat aufgegeben';

  @override
  String get whiteLeftTheGame => 'Weiß hat die Partie verlassen';

  @override
  String get blackLeftTheGame => 'Schwarz hat die Partie verlassen';

  @override
  String get whiteDidntMove => 'Weiß hat nicht gezogen';

  @override
  String get blackDidntMove => 'Schwarz hat nicht gezogen';

  @override
  String get whiteAborted => 'Weiß hat die Partie verlassen';

  @override
  String get blackAborted => 'Schwarz hat die Partie verlassen';

  @override
  String get requestAComputerAnalysis => 'Computer-Analyse anfordern';

  @override
  String get computerAnalysis => 'Computer-Analyse';

  @override
  String get computerAnalysisAvailable => 'Computeranalyse verfügbar';

  @override
  String get computerAnalysisDisabled => 'Computeranalyse deaktiviert';

  @override
  String get analysis => 'Analysebrett';

  @override
  String depthX(String param) {
    return 'Tiefe: $param';
  }

  @override
  String get usingServerAnalysis => 'Serveranalyse wird verwendet';

  @override
  String get loadingEngine => 'Engine wird geladen ...';

  @override
  String get calculatingMoves => 'Berechne Züge...';

  @override
  String get engineFailed => 'Fehler beim Laden der Engine';

  @override
  String get cloudAnalysis => 'Cloud-Analyse';

  @override
  String get goDeeper => 'Tiefe erhöhen';

  @override
  String get showThreat => 'Bedrohungen anzeigen';

  @override
  String get inLocalBrowser => 'im lokalen Browser';

  @override
  String get toggleLocalEvaluation => 'Lokale Auswertung an-/ausschalten';

  @override
  String get promoteVariation => 'Variante aufwerten';

  @override
  String get makeMainLine => 'Zur Hauptvariante machen';

  @override
  String get deleteFromHere => 'Ab hier löschen';

  @override
  String get collapseVariations => 'Varianten einklappen';

  @override
  String get expandVariations => 'Varianten ausklappen';

  @override
  String get forceVariation => 'Variante erzwingen';

  @override
  String get copyVariationPgn => 'PGN-Variante kopieren';

  @override
  String get copyMainLinePgn => 'Kopiere PGN der Hauptvariante';

  @override
  String get move => 'Zug';

  @override
  String get variantLoss => 'Variante verloren';

  @override
  String get variantWin => 'Variante gewonnen';

  @override
  String get insufficientMaterial => 'Ungenügendes Material';

  @override
  String get pawnMove => 'Bauernzug';

  @override
  String get capture => 'Schlagzug';

  @override
  String get close => 'Schließen';

  @override
  String get winning => 'Gewinnt';

  @override
  String get losing => 'Verliert';

  @override
  String get drawn => 'Remis';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get database => 'Datenbank';

  @override
  String get whiteDrawBlack => 'Weiß / Remis / Schwarz';

  @override
  String averageRatingX(String param) {
    return 'Durchschnittliche Wertungszahl: $param';
  }

  @override
  String minRatingX(String param) {
    return 'Minimale Wertungszahl von $param';
  }

  @override
  String maxRatingX(String param) {
    return 'Maximale Wertungszahl von $param';
  }

  @override
  String get recentGames => 'Neueste Partien';

  @override
  String get topGames => 'Spitzenpartien';

  @override
  String masterDbExplanation(String param1, String param2, String param3) {
    return 'Zwei Millionen OTB-Partien von Spielern mit einer Wertungszahl über $param1 FIDE aus den Jahren $param2 bis $param3';
  }

  @override
  String get dtzWithRounding => 'DTZ50\'\' mit Rundung, basierend auf der Anzahl der Halbzüge bis zum nächsten Schlag- oder Bauernzug';

  @override
  String get noGameFound => 'Kein Spiel gefunden';

  @override
  String get maxDepthReached => 'Maximale Tiefe erreicht!';

  @override
  String get maybeIncludeMoreGamesFromThePreferencesMenu => 'Vielleicht sollten mehr Partien über das \"Einstellungen\"-Menü einbezogen werden?';

  @override
  String get openings => 'Eröffnungen';

  @override
  String get openingExplorer => 'Eröffnungsdatenbank';

  @override
  String get openingEndgameExplorer => 'Eröffnungs-/Endspiel Explorer';

  @override
  String xOpeningExplorer(String param) {
    return '$param Eröffnungsbuch';
  }

  @override
  String get playFirstOpeningEndgameExplorerMove => 'Spiele den ersten Eröffnungs/Endspiel-Explorer Zug';

  @override
  String get winPreventedBy50MoveRule => 'Sieg durch 50-Züge-Regel verhindert';

  @override
  String get lossSavedBy50MoveRule => 'Verlust durch 50-Züge-Regel verhindert';

  @override
  String get winOr50MovesByPriorMistake => 'Sieg oder 50 Züge durch vorherigen Fehler';

  @override
  String get lossOr50MovesByPriorMistake => 'Verlust oder 50 Züge durch vorherigen Fehler';

  @override
  String get unknownDueToRounding => 'Gewinn/Verlust ist nur garantiert, falls die empfohlene Datenbank-Zugfolge seit dem letzten Schlag- oder Bauernzug befolgt wurde, da möglicherweise DTZ-Werte in den Syzygy-Datenbanken gerundet sind.';

  @override
  String get allSet => 'Fertig!';

  @override
  String get importPgn => 'PGN importieren';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteThisImportedGame => 'Dieses importierte Spiel löschen?';

  @override
  String get replayMode => 'Wiedergabemodus';

  @override
  String get realtimeReplay => 'Echtzeit';

  @override
  String get byCPL => 'Nach CPL';

  @override
  String get enable => 'Einschalten';

  @override
  String get bestMoveArrow => 'Pfeil für besten Zug';

  @override
  String get showVariationArrows => 'Varianten-Pfeile anzeigen';

  @override
  String get visualMotifs => 'Visuelle Motive';

  @override
  String get undefendedPieces => 'Nicht verteidigte Figuren';

  @override
  String get pinnedPieces => 'Gefesselte Figuren';

  @override
  String get checkableKing => 'König, dem Schach geboten werden kann';

  @override
  String get multipleLines => 'Mehrere Varianten';

  @override
  String get multipleLinesDescription => 'Anzahl der besten Züge und Zug-Pfeile auf dem Brett festlegen';

  @override
  String get searchTime => 'Suchzeit';

  @override
  String get searchTimeDescription => 'Zeit für die Bewertung neuer Positionen';

  @override
  String get threads => 'Threads';

  @override
  String get threadsDescription => 'Setze sie unterhalb deiner CPU-Kernanzahl fest, die Ticks markieren eine gute und sichere Wahl';

  @override
  String get threadsDescriptionMobile => 'Mehr Threads verbrauchen mehr Akku für eine bessere Analyse';

  @override
  String get cpus => 'CPUs';

  @override
  String get memory => 'Arbeitsspeicher';

  @override
  String get memoryDescription => 'Höhere Werte können die Leistung verbessern';

  @override
  String get infiniteAnalysis => 'Endlose Analyse';

  @override
  String get removesTheDepthLimit => 'Entfernt die Tiefenbegrenzung und hält deinen Computer warm';

  @override
  String get blunder => 'Grober Patzer';

  @override
  String get mistake => 'Fehler';

  @override
  String get inaccuracy => 'Ungenauigkeit';

  @override
  String get moveTimes => 'Zugzeiten';

  @override
  String get flipBoard => 'Brett drehen';

  @override
  String get toggleLocalEngine => 'Lokale Engine umschalten';

  @override
  String get engineSettings => 'Engine-Einstellungen';

  @override
  String get engine => 'Engine';

  @override
  String get enginesFromStrongestToWeakest => 'Engines von stärkster bis schwächster';

  @override
  String get illegalPosition => 'Ungültige Stellung';

  @override
  String get threefoldRepetition => 'Dreifache Stellungswiederholung';

  @override
  String get claimADraw => 'Remis beanspruchen';

  @override
  String get drawClaimed => 'Remis reklamiert';

  @override
  String get offerDraw => 'Remis anbieten';

  @override
  String get draw => 'Remis';

  @override
  String get drawByMutualAgreement => 'Remis durch Einigung';

  @override
  String get fiftyMovesWithoutProgress => '50 Züge ohne Spielfortschritt';

  @override
  String get currentGames => 'Laufende Partien';

  @override
  String joinedX(String param) {
    return 'Ist $param beigetreten';
  }

  @override
  String get viewInFullSize => 'In voller Größe anzeigen';

  @override
  String get logOut => 'Abmelden';

  @override
  String get signIn => 'Anmelden';

  @override
  String get rememberMe => 'Angemeldet bleiben';

  @override
  String get youNeedAnAccountToDoThat => 'Dazu brauchst du ein Benutzerkonto';

  @override
  String get signUp => 'Registrieren';

  @override
  String get computersAreNotAllowedToPlay => 'Unterstützung von Schachprogrammen, Datenbanken oder anderen Spielern ist während einer Partie nicht erlaubt. Bitte beachte auch, dass die Erstellung mehrerer Benutzerkonten ungern gesehen ist und die Missachtung dieser Regel, bis auf Kulanz von Seiten des Teams, zum Ausschluss aller betroffenen Konten führt.';

  @override
  String get games => 'Partien';

  @override
  String get forum => 'Forum';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 postete im Thread $param2';
  }

  @override
  String get latestForumPosts => 'Neueste Forenbeiträge';

  @override
  String get players => 'Spieler';

  @override
  String get friends => 'Freunde';

  @override
  String get otherPlayers => 'andere Spieler';

  @override
  String get discussions => 'Konversationen';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get minutesPerSide => 'Minuten pro Spieler';

  @override
  String get variant => 'Variante';

  @override
  String get variants => 'Varianten';

  @override
  String get variantsDescription => 'Weitere Spielarten';

  @override
  String get timeControl => 'Bedenkzeit';

  @override
  String get realTime => 'Normale Bedenkzeit';

  @override
  String get correspondence => 'Fernschach';

  @override
  String get daysPerTurn => 'Tage pro Zug';

  @override
  String get oneDay => 'Ein Tag';

  @override
  String get time => 'Zeit';

  @override
  String get rating => 'Wertungszahl';

  @override
  String get ratingStats => 'Wertungsstatistiken';

  @override
  String get username => 'Benutzername';

  @override
  String get usernameOrEmail => 'Benutzername oder E-Mail';

  @override
  String get changeUsername => 'Benutzernamen ändern';

  @override
  String get changeUsernameNotSame => 'Nur die Groß-/Kleinschreibung kann geändert werden, z.B. \"jondoe\" zu \"JonDoe\".';

  @override
  String get changeUsernameDescription => 'Ändere deinen Benutzernamen. Dies ist nur einmalig möglich und bezieht sich lediglich auf Anpassungen der Groß- und Kleinschreibung deines Benutzernamens.';

  @override
  String get signupUsernameHint => 'Bitte wähle einen familienfreundlichen Benutzernamen. Du kannst ihn später nicht mehr ändern und Konten mit unpassenden Benutzernamen werden geschlossen!';

  @override
  String get signupEmailPromise => 'Wir werden dir nur E-Mails bezüglich deines Kontos senden und niemals deine E-Mail-Adresse weitergeben.';

  @override
  String get password => 'Passwort';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get changeEmail => 'E-Mail-Adresse ändern';

  @override
  String get email => 'E-Mail';

  @override
  String get passwordReset => 'Passwort vergessen';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get error_weakPassword => 'Dieses Passwort wird extrem oft verwendet und ist zu einfach zu erraten.';

  @override
  String get error_namePassword => 'Verwende bitte nicht deinen Benutzernamen als Passwort.';

  @override
  String get blankedPassword => 'Du hast das gleiche Passwort auf einer anderen Seite verwendet und diese Seite wurde kompromittiert. Um die Sicherheit deines Lichess-Kontos zu gewährleisten, musst du ein neues Passwort setzen. Danke für dein Verständnis.';

  @override
  String get youAreLeavingLichess => 'Du verlässt Lichess';

  @override
  String get neverTypeYourPassword => 'Gib dein Lichess-Passwort niemals auf einer anderen Seite ein!';

  @override
  String proceedToX(String param) {
    return 'Weiter zu $param';
  }

  @override
  String get passwordSuggestion => 'Benutze kein Passwort, welches jemand anderes vorgeschlagen hat. Man wird versuchen dein Konto zu stehlen.';

  @override
  String get emailSuggestion => 'Benutze keine E-Mail Adresse, welche jemand anderes vorgeschlagen hat. Man wird versuchen dein Konto zu stehlen.';

  @override
  String get emailConfirmHelp => 'Hilfe bei der E-Mail-Bestätigung';

  @override
  String get emailConfirmNotReceived => 'Hast du die Bestätigungs-E-Mail nach der Anmeldung nicht erhalten?';

  @override
  String get whatSignupUsername => 'Mit welchem Benutzernamen hast du dich registriert?';

  @override
  String usernameNotFound(String param) {
    return 'Wir konnten keinen Benutzer mit folgendem Namen finden: $param.';
  }

  @override
  String get usernameCanBeUsedForNewAccount => 'Du kannst diesen Benutzernamen zur Erstellung eines neuen Kontos benutzen';

  @override
  String emailSent(String param) {
    return 'Wir haben eine E-Mail an $param gesendet.';
  }

  @override
  String get emailCanTakeSomeTime => 'Es kann etwas dauern, bis sie ankommt.';

  @override
  String get refreshInboxAfterFiveMinutes => 'Warte 5 Minuten und aktualisiere dein E-Mail-Postfach.';

  @override
  String get checkSpamOrJunkFolder => 'Überprüfe deinen Spam- oder Junk-Ordner, falls du keine Bestätigungs-E-Mail erhälst. Stelle sicher, dass Nachrichten von lichess als sicher angezeigt werden und nicht als \"Spam\", so dass du über wichtige Nachrichten informiert bleibst.';

  @override
  String sendEmailForAccountVerification(String param) {
    return 'Wenn du deine Bestätigungs-Mail nicht finden kannst, sende eine E-Mail an $param und wir bestätigen deinen Account.';
  }

  @override
  String accountConfirmed(String param) {
    return 'Der Benutzer $param ist erfolgreich bestätigt.';
  }

  @override
  String accountCanLogin(String param) {
    return 'Du kannst dich ab sofort als $param einloggen.';
  }

  @override
  String get accountConfirmationEmailNotNeeded => 'Du benötigst keine Bestätigungs-E-Mail.';

  @override
  String accountClosed(String param) {
    return 'Das Benutzerkonto $param ist geschlossen.';
  }

  @override
  String accountRegisteredWithoutEmail(String param) {
    return 'Das Benutzerkonto $param wurde ohne eine E-Mail-Adresse angelegt.';
  }

  @override
  String get rank => 'Rang';

  @override
  String rankX(String param) {
    return 'Platz: $param';
  }

  @override
  String get gamesPlayed => 'Gespielte Partien';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get whiteRanOutOfTime => 'Zeitüberschreitung von Weiß';

  @override
  String get blackRanOutOfTime => 'Zeitüberschreitung von Schwarz';

  @override
  String get drawOfferSent => 'Remisangebot gesendet';

  @override
  String get drawOfferAccepted => 'Remisangebot angenommen';

  @override
  String get whiteOffersDraw => 'Weiß bietet Remis';

  @override
  String get blackOffersDraw => 'Schwarz bietet Remis';

  @override
  String get whiteDeclinesDraw => 'Weiß lehnt Remis ab';

  @override
  String get blackDeclinesDraw => 'Schwarz lehnt Remis ab';

  @override
  String get yourOpponentOffersADraw => 'Dein Gegner bietet Remis an';

  @override
  String get accept => 'Annehmen';

  @override
  String get decline => 'Ablehnen';

  @override
  String get playingRightNow => 'Partie läuft';

  @override
  String get eventInProgress => 'Laufende Partien';

  @override
  String get finished => 'Beendet';

  @override
  String get abortGame => 'Partie abbrechen';

  @override
  String get gameAborted => 'Partie abgebrochen';

  @override
  String get standard => 'Standard';

  @override
  String get customPosition => 'Benutzerdefinierte Stellung';

  @override
  String get unlimited => 'Unbegrenzt';

  @override
  String get unlimitedDescription => 'Nimm dir so viel Zeit, wie du brauchst';

  @override
  String get mode => 'Modus';

  @override
  String get casual => 'Ungewertet';

  @override
  String get rated => 'Gewertet';

  @override
  String get casualTournament => 'Ungewertet';

  @override
  String get ratedTournament => 'Gewertet';

  @override
  String get thisGameIsRated => 'Dieses Spiel wird gewertet';

  @override
  String get rematch => 'Revanche';

  @override
  String get rematchOfferSent => 'Angebot zur Revanche gesendet';

  @override
  String get rematchOfferAccepted => 'Angebot zur Revanche angenommen';

  @override
  String get rematchOfferCanceled => 'Angebot zur Revanche zurückgezogen';

  @override
  String get rematchOfferDeclined => 'Angebot zur Revanche abgelehnt';

  @override
  String get cancelRematchOffer => 'Angebot zur Revanche zurückziehen';

  @override
  String get viewRematch => 'Revanche ansehen';

  @override
  String get confirmMove => 'Zug bestätigen';

  @override
  String get play => 'Spielen';

  @override
  String get inbox => 'Posteingang';

  @override
  String get chatRoom => 'Chatraum';

  @override
  String get loginToChat => 'Logge dich ein, um zu chatten';

  @override
  String get youHaveBeenTimedOut => 'Dir wurde eine Auszeit verordnet.';

  @override
  String get spectatorRoom => 'Zuschauerraum';

  @override
  String get composeMessage => 'Nachricht verfassen';

  @override
  String get subject => 'Betreff';

  @override
  String get send => 'Senden';

  @override
  String get incrementInSeconds => 'Inkrement in Sekunden';

  @override
  String get freeOnlineChess => 'Kostenloses Online-Schach';

  @override
  String get exportGames => 'Partien exportieren';

  @override
  String get ratingFilter => 'Bewertungsfilter';

  @override
  String get thisAccountViolatedTos => 'Dieses Konto hat gegen die Lichess-Nutzungsbedingungen verstoßen';

  @override
  String get openingExplorerAndTablebase => 'Eröffnungsbuch & Tablebase';

  @override
  String get takeback => 'Zugrücknahme';

  @override
  String get proposeATakeback => 'Zugrücknahme vorschlagen';

  @override
  String get whiteProposesTakeback => 'Schwarz schlägt eine Zurücknahme vor';

  @override
  String get blackProposesTakeback => 'Schwarz schlägt eine Zurücknahme vor';

  @override
  String get takebackPropositionSent => 'Zugrücknahme vorgeschlagen';

  @override
  String get whiteDeclinesTakeback => 'Weiß lehnt eine Zurücknahme ab';

  @override
  String get blackDeclinesTakeback => 'Schwarz lehnt eine Zurücknahme ab';

  @override
  String get whiteAcceptsTakeback => 'Weiß akzeptiert die Zurücknahme';

  @override
  String get blackAcceptsTakeback => 'Schwarz akzeptiert die Zurücknahme';

  @override
  String get whiteCancelsTakeback => 'Weiß nimmt die Zurücknahme-Anfrage zurück';

  @override
  String get blackCancelsTakeback => 'Schwarz nimmt die Zurücknahme-Anfrage zurück';

  @override
  String get yourOpponentProposesATakeback => 'Dein Gegner möchte den letzten Zug zurücknehmen';

  @override
  String get bookmarkThisGame => 'Als Lesezeichen speichern';

  @override
  String get tournament => 'Turnier';

  @override
  String get tournaments => 'Turniere';

  @override
  String get tournamentPoints => 'Turnierpunkte';

  @override
  String get viewTournament => 'Turnier anschauen';

  @override
  String get backToTournament => 'Zurück zum Turnier';

  @override
  String get noDrawBeforeSwissLimit => 'Du kannst in einem Turnier nach Schweizer System nicht vor dem Erreichen des 30. Zugs Remis anbieten.';

  @override
  String get thematic => 'Thematisch';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'Deine $param Wertung ist provisorisch';
  }

  @override
  String get cannotFilterByUnstableRating => 'Es ist nicht möglich nach Wertung zu filtern, da deine Wertungszahl nicht stabil genug ist.\nWenn du gewertete Partien spielst, wird die Stabilität erhöht.';

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return 'Deine $param1 Wertung ($param2) ist zu hoch';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return 'Deine beste wöchentliche $param1 Wertung ($param2) ist zu hoch';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return 'Deine $param1 Wertung ($param2) ist zu niedrig';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return 'Wertung ≥ $param1 in $param2';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return 'Wertung ≤ $param1 im $param2 diese Woche';
  }

  @override
  String mustBeInTeam(String param) {
    return 'Du musst zum Team $param gehören';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'Du gehörst nicht zum Team $param';
  }

  @override
  String get backToGame => 'Zurück zur Partie';

  @override
  String get siteDescription => 'Kostenloser Online-Schach-Server. Spiele jetzt auf einer übersichtlichen Benutzeroberfläche Schach! Keine Registrierung und keine Plugins erforderlich, komplett ohne Werbung. Spiele gegen den Computer, Freunde oder zufällige Gegner!';

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 trat dem Team $param2 bei';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 hat das Team $param2 gegründet';
  }

  @override
  String get startedStreaming => 'hat einen Stream gestartet';

  @override
  String xStartedStreaming(String param) {
    return '$param hat einen Stream gestartet';
  }

  @override
  String get averageElo => 'Durchschnittswertung';

  @override
  String get location => 'Ort';

  @override
  String get filterGames => 'Partien filtern';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get apply => 'Anwenden';

  @override
  String get save => 'Speichern';

  @override
  String get leaderboard => 'Rangliste';

  @override
  String get positionAsImage => 'Stellung als Bild';

  @override
  String get gameAsGIF => 'Partie als GIF';

  @override
  String get playerNames => 'Spielernamen';

  @override
  String get moveAnnotations => 'Zugnotation';

  @override
  String get pasteTheFenStringHere => 'Füge den FEN-Text hier ein';

  @override
  String get pasteThePgnStringHere => 'Füge den PGN-Text hier ein';

  @override
  String get orUploadPgnFile => 'Oder lade eine PGN-Datei hoch';

  @override
  String get selectImage => 'Bild auswählen';

  @override
  String get continueFromHere => 'Von hier aus weiterspielen';

  @override
  String get toStudy => 'Studie';

  @override
  String get importGame => 'Partie importieren';

  @override
  String get importGameExplanation => 'Wenn du ein PGN einfügst, hast du Zugriff auf eine Spielwiederholung, eine Computeranalyse, einen Spielchat und eine teilbare URL.';

  @override
  String get importGameDataPrivacyWarning => 'Diese PGN ist öffentlich zugänglich. Nutze eine Studie, um eine Partie nur für dich zu importieren.';

  @override
  String get thisIsAChessCaptcha => 'Dies ist ein Schach-CAPTCHA.';

  @override
  String get clickOnTheBoardToMakeYourMove => 'Mach einen Zug, um zu beweisen, dass du ein Mensch bist.';

  @override
  String get captcha_fail => 'Bitte löse die Schachaufgabe.';

  @override
  String get notACheckmate => 'Kein Matt';

  @override
  String get whiteCheckmatesInOneMove => 'Weiß setzt in einem Zug Matt';

  @override
  String get blackCheckmatesInOneMove => 'Schwarz setzt in einem Zug Matt';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get reconnecting => 'Wiederverbinden';

  @override
  String get noNetwork => 'Offline';

  @override
  String friendsOnlineAndPlaying(String param1, String param2) {
    return 'Freunde online: $param1\nFreunde am Spielen: $param2';
  }

  @override
  String get favoriteOpponents => 'Häufigste Gegner';

  @override
  String get follow => 'Folgen';

  @override
  String get following => 'Folge ich';

  @override
  String get unfollow => 'Nicht mehr folgen';

  @override
  String followX(String param) {
    return '$param folgen';
  }

  @override
  String unfollowX(String param) {
    return '$param nicht mehr folgen';
  }

  @override
  String get block => 'Blockieren';

  @override
  String get blocked => 'Blockiert';

  @override
  String get unblock => 'Nicht mehr blockieren';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1 folgt jetzt $param2';
  }

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get memberSince => 'Mitglied seit';

  @override
  String lastSeenActive(String param) {
    return 'Zuletzt aktiv $param';
  }

  @override
  String get player => 'Spieler';

  @override
  String get list => 'Liste';

  @override
  String get graph => 'Graph';

  @override
  String get required => 'Pflichtfeld.';

  @override
  String get openTournaments => 'Offene Turniere';

  @override
  String get duration => 'Dauer';

  @override
  String get winner => 'Gewinner';

  @override
  String get standings => 'Tabelle';

  @override
  String get createANewTournament => 'Neues Turnier erstellen';

  @override
  String get tournamentCalendar => 'Turnierkalender';

  @override
  String get conditionOfEntry => 'Teilnahmebedingung:';

  @override
  String get advancedSettings => 'Erweiterte Einstellungen';

  @override
  String get safeTournamentName => 'Wähle einen äußerst sicheren Namen für das Turnier.';

  @override
  String get inappropriateNameWarning => 'Sämtliche unangemessene Inhalte können zur Schließung deines Benutzerkontos führen.';

  @override
  String get emptyTournamentName => 'Frei lassen, um das Turnier nach einem zufälligen Großmeister zu benennen.';

  @override
  String get makePrivateTournament => 'Stelle das Turnier auf privat und beschränke den Zugang durch ein Passwort';

  @override
  String get join => 'Teilnehmen';

  @override
  String get withdraw => 'Verlassen';

  @override
  String get points => 'Punkte';

  @override
  String get wins => 'Siege';

  @override
  String get losses => 'Niederlagen';

  @override
  String get startingIn => 'Beginnt in';

  @override
  String standByX(String param) {
    return 'Die Turnier-Paarungen werden zugeteilt. Fertig machen zum Start, $param!';
  }

  @override
  String get pause => 'Pausieren';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get stop => 'Stopp';

  @override
  String get youArePlaying => 'Dein Spiel beginnt!';

  @override
  String get winRate => 'Gewinnrate';

  @override
  String get performance => 'Turnierleistung';

  @override
  String get tournamentComplete => 'Turnier beendet';

  @override
  String get movesPlayed => 'Gespielte Züge';

  @override
  String get whiteWins => 'Weiße Siege';

  @override
  String get blackWins => 'Schwarze Siege';

  @override
  String get drawRate => 'Remisquote';

  @override
  String get draws => 'Remisen';

  @override
  String get averageOpponent => 'Durchschnittlicher Gegner';

  @override
  String get boardEditor => 'Stellung aufbauen';

  @override
  String get setTheBoard => 'Brett aufbauen';

  @override
  String get popularOpenings => 'Beliebte Eröffnungen';

  @override
  String get endgamePositions => 'Endspielstellungen';

  @override
  String chess960StartPosition(String param) {
    return 'Chess960-Anfangsstellung: $param';
  }

  @override
  String get randomChess960Position => 'Zufällige Chess960-Stellung';

  @override
  String get startPosition => 'Anfangsposition';

  @override
  String get clearBoard => 'Brett räumen';

  @override
  String get loadPosition => 'Stellung laden';

  @override
  String get isPrivate => 'Privat';

  @override
  String reportXToModerators(String param) {
    return 'Melde $param den Moderatoren';
  }

  @override
  String profileCompletion(String param) {
    return 'Profil vollständig zu $param';
  }

  @override
  String xRating(String param) {
    return '$param Wertungszahl';
  }

  @override
  String get ifNoneLeaveEmpty => 'Nur falls vorhanden';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get realName => 'Echter Name';

  @override
  String get setFlair => 'Setze dein Flair';

  @override
  String get flair => 'Flair';

  @override
  String get youCanHideFlair => 'Es existiert eine Einstellungsmöglichkeit, um alle Benutzerflairs auf der gesamten Seite zu verbergen.';

  @override
  String get biography => 'Profiltext';

  @override
  String get countryRegion => 'Land oder Region';

  @override
  String get thankYou => 'Vielen Dank!';

  @override
  String get socialMediaLinks => 'Social-Media-Links';

  @override
  String get oneUrlPerLine => 'Eine URL pro Zeile.';

  @override
  String get inlineNotation => 'Inline-Notation';

  @override
  String get makeAStudy => 'Zur Sicherheit und zum Teilen, überlege, ob du eine Studie anlegen möchtest.';

  @override
  String get clearLocalData => 'Lokale Daten löschen';

  @override
  String get previouslyOnLichessTV => 'Zuletzt auf Lichess TV';

  @override
  String get onlinePlayers => 'Spieler online';

  @override
  String get activePlayers => 'Aktive Spieler';

  @override
  String get bewareTheGameIsRatedButHasNoClock => 'Achtung! Das Spiel wird gewertet, aber ohne Uhr gespielt!';

  @override
  String get success => 'Gespeichert';

  @override
  String get automaticallyProceedToNextGameAfterMoving => 'Nach dem Zug automatisch zur nächsten Partie gehen';

  @override
  String get autoSwitch => 'Automatischer Wechsel';

  @override
  String get puzzles => 'Aufgaben';

  @override
  String get onlineBots => 'Online-Bots';

  @override
  String get aboutBotsOnLichess => 'Über Bots auf Lichess';

  @override
  String get featuredBots => 'Vorgestellte Bots';

  @override
  String get tryPlayingTheseInnovativeChessEngines => 'Versuche gegen diese innovativen Schach-Engines zu spielen! Sie sind unsere Favoriten.';

  @override
  String get communityBots => 'Gemeinschafts-Bots';

  @override
  String get moreChessEnginesCreatedByTheLichessCommunity => 'Mehr Schach-Engines, die von der Lichess-Community erstellt wurden. Sie werden von ihren Programmierern gehostet und sind möglicherweise nicht immer online.';

  @override
  String get name => 'Name';

  @override
  String get description => 'Beschreibung';

  @override
  String get descPrivate => 'Interne Beschreibung';

  @override
  String get descPrivateHelp => 'Text, den nur Teammitglieder lesen können. Wenn ausgefüllt, ersetzt er für Teammitglieder die öffentliche Beschreibung.';

  @override
  String get no => 'Nein';

  @override
  String get yes => 'Ja';

  @override
  String get website => 'Webseite';

  @override
  String get mobile => 'Handy';

  @override
  String get help => 'Hilfe:';

  @override
  String get createANewTopic => 'Erstelle ein neues Thema';

  @override
  String get topics => 'Themen';

  @override
  String get posts => 'Beiträge';

  @override
  String get lastPost => 'Letzter Beitrag';

  @override
  String get views => 'Besuche';

  @override
  String get replies => 'Antworten';

  @override
  String get replyToThisTopic => 'Auf dieses Thema antworten';

  @override
  String get reply => 'Antworten';

  @override
  String get reopen => 'Wieder öffnen';

  @override
  String get quote => 'Zitat';

  @override
  String get postEdited => 'bearbeitet';

  @override
  String get message => 'Nachricht';

  @override
  String get createTheTopic => 'Thema erstellen';

  @override
  String get reportAUser => 'Benutzer melden';

  @override
  String get user => 'Benutzer';

  @override
  String get reason => 'Grund';

  @override
  String get cheat => 'Betrug';

  @override
  String get troll => 'Troll';

  @override
  String get other => 'Sonstiges';

  @override
  String get reportCheatBoostHelp => 'Füge den Link zu einer oder mehreren Partien ein und erkläre die Auffälligkeiten bezüglich des Verhaltens des Spielers. Bitte schreibe nicht einfach nur „Die schummeln (bzw. betrügen)“, sondern begründe auch, wie Du zu diesem Schluss kommst.';

  @override
  String get reportUsernameHelp => 'Erkläre, was an diesem Benutzernamen beleidigend oder unangemessen ist. Sage nicht einfach \"Der Name ist beleidigend/unangemessen\", sondern erkläre, wie du zu dieser Schlussfolgerung gekommen bist. Insbesondere wenn die Beleidigung verschleiert wird, nicht auf Englisch, Umgangssprache, oder ein historischer/kultureller Bezugspunkt ist.';

  @override
  String get processReportFasterInEnglish => 'Wir können deinen Bericht schneller bearbeiten, wenn du auf Englisch schreibst.';

  @override
  String by(String param) {
    return 'von $param';
  }

  @override
  String importedByX(String param) {
    return 'Importiert von $param';
  }

  @override
  String get thisTopicIsNowClosed => 'Dieses Thema wurde geschlossen.';

  @override
  String get blog => 'Blog';

  @override
  String get notes => 'Notizen';

  @override
  String get typePrivateNotesHere => 'Private Notizen hier eingeben';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Verfasse eine private Notiz über diesen Benutzer';

  @override
  String get noNoteYet => 'Noch keine Notiz';

  @override
  String get invalidUsernameOrPassword => 'Ungültiger Benutzername oder Passwort';

  @override
  String get incorrectPassword => 'Falsches Passwort';

  @override
  String get invalidAuthenticationCode => 'Ungültiger Authentifizierungscode';

  @override
  String get clearField => 'Feld leeren';

  @override
  String get orSeparator => 'Oder';

  @override
  String get logInByEmail => 'Per E-Mail anmelden';

  @override
  String get emailLoginInstructions => 'Wir senden dir eine E-Mail mit einem Link zum Einloggen zu.';

  @override
  String get emailMeALink => 'Schicke mir einen Link per E-Mail';

  @override
  String get currentPassword => 'Derzeitiges Passwort';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get newPasswordAgain => 'Neues Passwort (wiederholen)';

  @override
  String get newPasswordsDontMatch => 'Die neuen Passwörter stimmen nicht überein';

  @override
  String get newPasswordStrength => 'Passwortstärke';

  @override
  String get clockInitialTime => 'Grundbedenkzeit';

  @override
  String get clockIncrement => 'Zeit-Inkrement';

  @override
  String get privacy => 'Privatsphäre';

  @override
  String get privacyPolicy => 'Datenschutzbestimmungen';

  @override
  String get letOtherPlayersFollowYou => 'Anderen erlauben, mir zu folgen';

  @override
  String get letOtherPlayersChallengeYou => 'Anderen erlauben, mich herauszufordern';

  @override
  String get letOtherPlayersInviteYouToStudy => 'Erlaube anderen Spielern, dich zu einer Studie einzuladen';

  @override
  String get sound => 'Ton';

  @override
  String get none => 'Keine';

  @override
  String get fast => 'Schnell';

  @override
  String get normal => 'Mittel';

  @override
  String get slow => 'Langsam';

  @override
  String get insideTheBoard => 'Auf dem Brett';

  @override
  String get outsideTheBoard => 'Neben dem Brett';

  @override
  String get allSquaresOfTheBoard => 'Alle Felder auf dem Brett';

  @override
  String get onSlowGames => 'Bei langsamen Spielen';

  @override
  String get always => 'Immer';

  @override
  String get never => 'Nie';

  @override
  String get defeatOnly => 'Nur bei Niederlage';

  @override
  String get drawAndDefeat => 'Bei Remis und Niederlage';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 nimmt teil bei $param2';
  }

  @override
  String get victory => 'Sieg';

  @override
  String get defeat => 'Niederlage';

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1 gegen $param2 in $param3';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1 gegen $param2 in $param3';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1 gegen $param2 in $param3';
  }

  @override
  String get timeline => 'Verlauf';

  @override
  String get starting => 'Beginnt:';

  @override
  String get allInformationIsPublicAndOptional => 'Alle Informationen sind öffentlich und freiwillig.';

  @override
  String get biographyDescription => 'Erzähl über dich, was du an Schach magst, deine Lieblingseröffnungen, Partien, Spieler, …';

  @override
  String get listBlockedPlayers => 'Liste der gesperrten Spieler';

  @override
  String get human => 'Mensch';

  @override
  String get computer => 'Computer';

  @override
  String get side => 'Farbe';

  @override
  String get clock => 'Uhr';

  @override
  String get opponent => 'Gegner';

  @override
  String get learnMenu => 'Lernen';

  @override
  String get studyMenu => 'Studien';

  @override
  String get practice => 'Trainieren';

  @override
  String get community => 'Gemeinschaft';

  @override
  String get tools => 'Werkzeuge';

  @override
  String get increment => 'Inkrement';

  @override
  String get error_unknown => 'Ungültiger Wert';

  @override
  String get error_required => 'Dieses Feld muss ausgefüllt werden';

  @override
  String get error_email => 'Diese E-Mail-Adresse ist ungültig';

  @override
  String get error_email_acceptable => 'Diese E-Mail-Adresse wird nicht akzeptiert. Bitte überprüfe sie und versuche es erneut.';

  @override
  String get error_email_unique => 'E-Mail-Adresse ungültig oder bereits vergeben';

  @override
  String get error_email_different => 'Dies ist bereits deine E-Mail Adresse';

  @override
  String error_minLength(String param) {
    return 'Mindestlänge beträgt $param Zeichen';
  }

  @override
  String error_maxLength(String param) {
    return 'Maximallänge beträgt $param Zeichen';
  }

  @override
  String error_min(String param) {
    return 'Muss mindestens $param sein';
  }

  @override
  String error_max(String param) {
    return 'Darf höchstens $param sein';
  }

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'Nur, wenn die Wertungszahl ± $param ist';
  }

  @override
  String get ifRegistered => 'Wenn registriert';

  @override
  String get onlyExistingConversations => 'Nur bestehende Konversationen';

  @override
  String get onlyFriends => 'Nur Freunde';

  @override
  String get menu => 'Menü';

  @override
  String get castling => 'Rochade';

  @override
  String get whiteCastlingKingside => 'Weiß O-O';

  @override
  String get blackCastlingKingside => 'Schwarz O-O';

  @override
  String tpTimeSpentPlaying(String param) {
    return 'Gesamte Spielzeit: $param';
  }

  @override
  String get watchGames => 'Partien ansehen';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'Gesamtzeit TV: $param';
  }

  @override
  String get watch => 'Zuschauen';

  @override
  String get videoLibrary => 'Video-Bibliothek';

  @override
  String get streamersMenu => 'Streamer';

  @override
  String get mobileApp => 'Mobile App';

  @override
  String get webmasters => 'Webmaster';

  @override
  String get about => 'Über';

  @override
  String aboutX(String param) {
    return 'Über $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceChessServer(String param1, String param2) {
    return '$param1 ist ein freier, quelloffener Schachserver. Kostenlos ($param2) und ohne Werbung.';
  }

  @override
  String get really => 'wirklich';

  @override
  String get lichessUpdates => 'Lichess-Feed';

  @override
  String get contribute => 'Mitmachen';

  @override
  String get changelog => 'Änderungsverlauf';

  @override
  String get termsOfService => 'AGB';

  @override
  String get titleVerification => 'Titel-Verifizierung';

  @override
  String get sourceCode => 'Quellcode';

  @override
  String get blockAds => 'Werbung blockieren';

  @override
  String get simultaneousExhibitions => 'Simultanschach';

  @override
  String get host => 'Veranstalter';

  @override
  String hostColorX(String param) {
    return 'Farbe des Ausrichters: $param';
  }

  @override
  String get yourPendingSimuls => 'Deine ausstehenden Simultanpartien';

  @override
  String get createdSimuls => 'Neue Simultanspiele';

  @override
  String get hostANewSimul => 'Ein Simultan veranstalten';

  @override
  String get signUpToHostOrJoinASimul => 'Melde dich an, um eine Simultanpartie auszutragen oder sich einer anzuschließen';

  @override
  String get noSimulFound => 'Simultan nicht gefunden';

  @override
  String get noSimulExplanation => 'Dieses Simultan existiert nicht.';

  @override
  String get returnToSimulHomepage => 'Zurück zur Simultan Homepage';

  @override
  String get aboutSimul => 'Beim Simultan spielt ein Spieler gleichzeitig gegen mehrere Gegner.';

  @override
  String get aboutSimulImage => 'Gegen 50 Gegner gewann Fischer 47 Partien, remisierte zwei und verlor eine.';

  @override
  String get aboutSimulRealLife => 'Das Konzept ähnelt dem bei echten Simultanveranstaltungen, wo sich der Alleinspieler von Brett zu Brett bewegt.';

  @override
  String get aboutSimulRules => 'Beim Start des Simultan beginnt der Alleinspieler mit Weiß und spielt so lange mit wechselnden Gegnern, bis alle Partien beendet sind.';

  @override
  String get aboutSimulSettings => 'Simultanturniere sind immer ungewertet. Revanchen, Zurücknahmen und zusätzliche Zeitgutschriften sind deaktiviert.';

  @override
  String get create => 'Erstellen';

  @override
  String get creatingASimul => 'Durch das Erstellen eines Simultans kannst du gleichzeitig gegen mehrere Gegner spielen.';

  @override
  String get simulVariantsHint => 'Wurden mehrere Varianten gewählt, kann jeder Spieler sich eine Variante aussuchen.';

  @override
  String get simulClockHint => 'Fischer Bedenkzeit. Je mehr Gegner du hast, desto mehr Zeit wirst du benötigen.';

  @override
  String get simulAddExtraTime => 'Du kannst dir selbst zusätzliche Zeit hinzufügen, um mit dem Simultan zurechtzukommen.';

  @override
  String get extraClockTimeForHost => 'Zusätzliche Bedenkzeit für den Ausrichter:';

  @override
  String get simulAddExtraTimePerPlayer => 'Füge deiner Uhr für jeden Spieler, der deinem Simultan beitritt, zu Beginn zusätzliche Bedenkzeit hinzu.';

  @override
  String get simulHostExtraTimePerPlayer => 'Teile jedem Spieler zusätzliche Bedenkzeit zu';

  @override
  String get lichessTournaments => 'Lichess Turniere';

  @override
  String get tournamentFAQ => 'Arena FAQ';

  @override
  String get timeBeforeTournamentStarts => 'Zeit bis zum Start des Turniers';

  @override
  String get averageCentipawnLoss => 'Durchschnittlicher Zentibauer-Verlust';

  @override
  String get accuracy => 'Genauigkeit';

  @override
  String get keyboardShortcuts => 'Tastenkürzel';

  @override
  String get keyMoveBackwardOrForward => 'Zug zurück/vor';

  @override
  String get keyGoToStartOrEnd => 'zum Anfang/Ende';

  @override
  String get keyGoToPreviousOrNextLine => 'Zur vorherigen/nächsten Variante springen';

  @override
  String get keyCycleSelectedVariation => 'Durch die ausgewählte Variante schalten';

  @override
  String get keyShowOrHideComments => 'zeige/verberge Kommentare';

  @override
  String get keyShowOrHideCurrentVariation => 'Aktuelle Variante ein-/ausblenden';

  @override
  String get keyEnterOrExitVariation => 'Variante wählen/verlassen';

  @override
  String get keyPreviousBranch => 'Vorherige Verzweigung';

  @override
  String get keyNextBranch => 'Nächste Verzweigung';

  @override
  String get toggleVariationArrows => 'Varianten-Pfeile ein-/auschalten';

  @override
  String get cyclePreviousOrNextVariation => 'Durch vorherige/nächste Variante schalten';

  @override
  String get toggleGlyphAnnotations => 'Schalten der Zeichen-Anmerkungen';

  @override
  String get togglePositionAnnotations => 'Positionsanmerkungen umschalten';

  @override
  String get toggleObservationAnnotations => 'Stellungsanmerkungen umschalten';

  @override
  String get variationArrowsInfo => 'Mit Varianten-Pfeilen navigierst du durch die Zugliste.';

  @override
  String get playSelectedMove => 'den ausgewählten Zug ausführen';

  @override
  String get newTournament => 'Neues Turnier';

  @override
  String get tournamentHomeTitle => 'Schachturnier mit verschiedenen Zeitkontrollen und Schachvarianten';

  @override
  String get tournamentHomeDescription => 'Spiele rasante Turniere! Trete einem geplanten Turnier bei oder erstelle ein neues. Bullet, Blitz, Klassisch, Chess960, King of the Hill, Threecheck und weitere Schachvarianten für grenzenlosen Spaß.';

  @override
  String get tournamentNotFound => 'Turnier nicht gefunden';

  @override
  String get tournamentDoesNotExist => 'Dieses Turnier existiert nicht.';

  @override
  String get tournamentMayHaveBeenCanceled => 'Womöglich wurde es abgesagt, weil zu Turnierbeginn kein Spieler (mehr) registriert war.';

  @override
  String get returnToTournamentsHomepage => 'Zurück zur Turnier-Homepage';

  @override
  String weeklyPerfTypeRatingDistribution(String param) {
    return 'Wöchentliche $param-Wertungsverteilung';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'Deine $param1-Wertungszahl ist $param2.';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'Du bist besser als $param1 aller $param2-Spieler.';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 ist besser als $param2 der $param3-Spieler.';
  }

  @override
  String betterThanPercentPlayers(String param1, String param2) {
    return 'Besser als $param1 aller $param2-Spieler';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'Du hast keine feststehende $param-Wertung.';
  }

  @override
  String get yourRating => 'Deine Wertungszahl';

  @override
  String get cumulative => 'Summiert';

  @override
  String get glicko2Rating => 'Glicko-2 Wertung';

  @override
  String get checkYourEmail => 'Prüfe deine E-Mails';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'Wir haben dir eine E-Mail gesendet. Klicke den Link in der Email, um deinen Account zu aktivieren.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'Wenn du die E-Mail nicht findest, prüfe in deinem E-Mail-Konto, ob sie in einem anderen Ordner wie z.B. dem Spamordner oder dem Papierkorb ist.';

  @override
  String get ifYouDoNotGetTheEmail => 'Falls du keine E-Mail innerhalb der nächsten 5 Minuten erhältst:';

  @override
  String get checkAllEmailFolders => 'Überprüfe alle Müll-, Spam- und anderen Ordner';

  @override
  String verifyYourAddress(String param) {
    return 'Überprüfen, ob $param deine E-Mail-Adresse ist';
  }

  @override
  String weHaveSentYouAnEmailTo(String param) {
    return 'Wir haben dir eine Email an $param gesendet. Klicke auf den Link in der E-Mail, um dein Passwort zurück zu setzen.';
  }

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return 'Durch die Anmeldung wird den $param zugestimmt.';
  }

  @override
  String readAboutOur(String param) {
    return 'Lies unsere $param.';
  }

  @override
  String get networkLagBetweenYouAndLichess => 'Netzwerkverzögerung zwischen dir und Lichess';

  @override
  String get timeToProcessAMoveOnLichessServer => 'Zeit, um einen Zug auf dem Lichess-Server zu verarbeiten';

  @override
  String get downloadAnnotated => 'Download kommentiert';

  @override
  String get downloadRaw => 'Download unkommentiert';

  @override
  String get downloadImported => 'Importiertes Spiel herunterladen';

  @override
  String get downloadMyGames => 'Meine Partien herunterladen';

  @override
  String get downloadAllGames => 'Lade alle Partien herunter';

  @override
  String get downloadResults => 'Ergebnisse herunterladen';

  @override
  String get crosstable => 'Matchverlauf';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => 'Du kannst auch auf dem Brett scrollen, um die Partie durchzugehen.';

  @override
  String get scrollOverComputerVariationsToPreviewThem => 'Bewege den Mauszeiger über Computervarianten, um eine Vorschau zu erhalten.';

  @override
  String get analysisShapesHowTo => 'Drücke Shift+Mausklick oder Rechtsklick, um Kreise und Pfeile auf dem Brett zu zeichnen.';

  @override
  String get primaryColorArrowsHowTo => 'Strg oder Shift = rot; Befehl, Alt oder Meta = Blau; von beiden eine Taste = Gelb.';

  @override
  String get letOtherPlayersMessageYou => 'Erlaube anderen Spielern dich zu kontaktieren';

  @override
  String get receiveForumNotifications => 'Benachrichtigungen erhalten, wenn du im Forum erwähnt wirst';

  @override
  String get shareYourInsightsData => 'Deine persönlichen Spielerstatistiken teilen';

  @override
  String get withNobody => 'Mit niemandem';

  @override
  String get withFriends => 'Mit deinen Freunden';

  @override
  String get withEverybody => 'Mit jedem';

  @override
  String get kidMode => 'Kindermodus';

  @override
  String get kidModeIsEnabled => 'Kindermodus ist aktiviert.';

  @override
  String get kidModeExplanation => 'Dies ist eine Sicherheitseinstellung. Im Kindermodus sind alle Kommunikationsmöglichkeiten deaktiviert. Aktiviere diese Option, um Kinder und Schüler vor anderen Internetbenutzern zu schützen.';

  @override
  String inKidModeTheLichessLogoGetsIconX(String param) {
    return 'Im Kindermodus erhält das Lichess-Logo ein $param-Icon, an dem erkennen kannst, dass deine Kinder geschützt sind.';
  }

  @override
  String get askYourChessTeacherAboutLiftingKidMode => 'Dein Konto wird verwaltet. Bitte deinen Schachlehrer den Kindermodus aufzuheben.';

  @override
  String get enableKidMode => 'Kindermodus aktivieren';

  @override
  String get disableKidMode => 'Kindermodus deaktivieren';

  @override
  String get security => 'Sicherheit';

  @override
  String activeSessionsDescription(String param1, String param2) {
    return 'Dies ist eine Liste and Geräten und Applikationen, welche mit deinem Benutzerkonto angemeldet sind. Falls du irgedwelche verdächtigen Aktivitäten erkennst, stelle sicher <a href=\'$param1\'>, überprüfe deine Wiederherstellungs-Mailadresse </a>und <a href=\'$param2\'>ändere dein Passwort</a>.';
  }

  @override
  String get sessions => 'Sitzungen';

  @override
  String get revokeAllSessions => 'alle Sitzungen beenden';

  @override
  String get playChessEverywhere => 'Spiele Schach überall';

  @override
  String get everybodyGetsAllFeaturesForFree => 'Jeder erhält alle Funktionen völlig kostenlos';

  @override
  String get viewTheSolution => 'Lösung ansehen';

  @override
  String get noChallenges => 'Keine Herausforderungen.';

  @override
  String get browserNotificationsDenied => 'Benachrichtigungs-Popups durch Browsereinstellungen deaktiviert';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 hat $param2 erstellt';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 ist $param2 beigetreten';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1 gefällt $param2';
  }

  @override
  String get like => 'Gefällt mir';

  @override
  String get liked => 'Gefällt mir';

  @override
  String get quickPairing => 'Schnelles Spiel';

  @override
  String get lobby => 'Lobby';

  @override
  String get anonymous => 'Anonym';

  @override
  String yourScore(String param) {
    return 'Punktestand: $param';
  }

  @override
  String get language => 'Sprache';

  @override
  String get allLanguages => 'Alle Sprachen';

  @override
  String get background => 'Hintergrund';

  @override
  String get theme => 'Thema';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get picture => 'Bild';

  @override
  String get deviceTheme => 'Mit Gerät synchronisieren';

  @override
  String get roundness => 'Rundheit';

  @override
  String get backgroundImage => 'Hintergrundbild';

  @override
  String get backgroundImageUrl => 'Hintergrundbild-URL:';

  @override
  String get imageOpacity => 'Deckkraft des Bildes';

  @override
  String get board => 'Brett';

  @override
  String get size => 'Größe';

  @override
  String get opacity => 'Transparenz';

  @override
  String get brightness => 'Helligkeit';

  @override
  String get contrast => 'Kontrast';

  @override
  String get hue => 'Farbton';

  @override
  String get boardReset => 'Farben auf Standardwerte zurücksetzen';

  @override
  String get pieceSet => 'Figurenstil';

  @override
  String get showLess => 'Weniger anzeigen';

  @override
  String get showMore => 'Mehr anzeigen';

  @override
  String get embedInYourWebsite => 'In Webseite einbetten';

  @override
  String get usernameAlreadyUsed => 'Dieser Benutzername ist bereits vergeben. Bitte versuche es mit einem anderen.';

  @override
  String get usernamePrefixInvalid => 'Der Benutzername muss mit einem Buchstaben beginnen.';

  @override
  String get usernameSuffixInvalid => 'Der Benutzername muss mit einem Buchstaben oder einer Zahl enden.';

  @override
  String get usernameCharsInvalid => 'Der Benutzername darf nur Buchstaben, Zahlen, Unterstriche und Bindestriche beinhalten. Aufeinanderfolgende Unterstriche und Bindestriche sind nicht erlaubt.';

  @override
  String get usernameUnacceptable => 'Dieser Benutzername ist nicht akzeptabel.';

  @override
  String get playChessInStyle => 'Schachspielen mit Style';

  @override
  String get chessBasics => 'Grundlagen';

  @override
  String get coaches => 'Trainer';

  @override
  String get invalidPgn => 'Fehlerhaftes PGN';

  @override
  String get invalidFen => 'FEN ungültig';

  @override
  String get custom => 'Andere Spielzeit';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String notificationsX(String param1) {
    return 'Benachrichtigungen: $param1';
  }

  @override
  String perfRatingLabel(String param) {
    return 'Wertung: $param.';
  }

  @override
  String yourRatingIsX(String param) {
    return 'Deine Wertungszahl beträgt $param';
  }

  @override
  String get practiceWithComputer => 'Übe mit dem Computer';

  @override
  String anotherWasX(String param) {
    return 'Auch möglich war $param';
  }

  @override
  String bestWasX(String param) {
    return 'Am besten war $param';
  }

  @override
  String get youBrowsedAway => 'Du hast weg geblättert';

  @override
  String get resumePractice => 'Übung fortsetzen';

  @override
  String get drawByFiftyMoves => 'Die Partie wurde aufgrund der 50-Züge-Regel Remis erklärt.';

  @override
  String get theGameIsADraw => 'Das Spiel ist Remis.';

  @override
  String get computerThinking => 'Computer überlegt ...';

  @override
  String get seeBestMove => 'Zeige den besten Zug';

  @override
  String get hideBestMove => 'Den besten Zug ausblenden';

  @override
  String get getAHint => 'Hinweis anzeigen';

  @override
  String get evaluatingYourMove => 'Zug wird bewertet ...';

  @override
  String get whiteWinsGame => 'Weiß gewinnt';

  @override
  String get blackWinsGame => 'Schwarz gewinnt';

  @override
  String get learnFromYourMistakes => 'Lerne aus deinen Fehlern';

  @override
  String get learnFromThisMistake => 'Lerne aus diesem Fehler';

  @override
  String get skipThisMove => 'Überspringe diesen Zug';

  @override
  String get next => 'Nächster';

  @override
  String xWasPlayed(String param) {
    return '$param wurde gespielt';
  }

  @override
  String get findBetterMoveForWhite => 'Finde einen besseren Zug für Weiß';

  @override
  String get findBetterMoveForBlack => 'Finde einen besseren Zug für Schwarz';

  @override
  String get resumeLearning => 'Mit dem Lernen fortfahren';

  @override
  String get youCanDoBetter => 'Finde eine bessere Variante';

  @override
  String get tryAnotherMoveForWhite => 'Versuche einen anderen Zug für Weiß';

  @override
  String get tryAnotherMoveForBlack => 'Versuche einen anderen Zug für Schwarz';

  @override
  String get solution => 'Lösung';

  @override
  String get waitingForAnalysis => 'Warte auf Analyse';

  @override
  String get noMistakesFoundForWhite => 'Keine Fehler bei Weiß gefunden';

  @override
  String get noMistakesFoundForBlack => 'Keine Fehler bei Schwarz gefunden';

  @override
  String get doneReviewingWhiteMistakes => 'Überprüfen der Fehler von Weiß abgeschlossen';

  @override
  String get doneReviewingBlackMistakes => 'Überprüfen der Fehler von Schwarz abgeschlossen';

  @override
  String get doItAgain => 'Wiederholen';

  @override
  String get reviewWhiteMistakes => 'Fehler von Weiß überprüfen';

  @override
  String get reviewBlackMistakes => 'Fehler von Schwarz überprüfen';

  @override
  String get advantage => 'Vorteil';

  @override
  String get opening => 'Eröffnung';

  @override
  String get middlegame => 'Mittelspiel';

  @override
  String get endgame => 'Endspiel';

  @override
  String get conditionalPremoves => 'Bedingte Vorauszüge';

  @override
  String get addCurrentVariation => 'Aktuelle Variante hinzufügen';

  @override
  String get playVariationToCreateConditionalPremoves => 'Spiele eine Variante, um bedingte Vorauszüge hinzuzufügen';

  @override
  String get noConditionalPremoves => 'Keine bedingten Vorauszüge';

  @override
  String playX(String param) {
    return 'Spiele $param';
  }

  @override
  String challengeX(String param) {
    return 'Fordere $param heraus';
  }

  @override
  String get showUnreadLichessMessage => 'Du hast eine private Nachricht von Lichess erhalten.';

  @override
  String get readTheMessage => 'Nachricht lesen';

  @override
  String get sorry => 'Entschuldigung :(';

  @override
  String get weHadToTimeYouOutForAWhile => 'Wir haben dich mit einer vorübergehenden Spielsperre belegt.';

  @override
  String get why => 'Warum?';

  @override
  String get pleasantChessExperience => 'Wir möchten allen eine möglichst gute Schach-Erfahrung bieten.';

  @override
  String get goodPractice => 'Um dies zu erreichen, müssen wir sicherstellen, dass sich alle Spieler korrekt verhalten.';

  @override
  String get potentialProblem => 'Wir zeigen diese Nachricht an, wenn ein mögliches Problem erkannt wurde.';

  @override
  String get howToAvoidThis => 'Wie kann das verhindert werden?';

  @override
  String get playEveryGame => 'Spiele jedes Spiel, das du beginnst.';

  @override
  String get tryToWin => 'Versuche, jedes Spiel zu gewinnen (oder zumindest ein Remis zu erreichen).';

  @override
  String get resignLostGames => 'Gib verlorene Spiele auf (lasse die Uhr nicht herunterlaufen).';

  @override
  String get temporaryInconvenience => 'Wir entschuldigen uns für die vorübergehenden Unannehmlichkeiten,';

  @override
  String get wishYouGreatGames => 'und wünschen Dir tolle Spiele auf lichess.org.';

  @override
  String get thankYouForReading => 'Vielen Dank für’s Lesen!';

  @override
  String get lifetimeScore => 'Ewiger Spielstand';

  @override
  String get currentMatchScore => 'Aktueller Spielstand';

  @override
  String get agreementAssistance => 'Ich stimme zu, dass ich zu keiner Zeit während meiner Partien Hilfe in Anspruch nehmen werde (durch einen Schachcomputer, Buch, Datenbank oder eine andere Person).';

  @override
  String get agreementNice => 'Ich stimme zu, dass ich anderen Spielern immer respektvoll gegenübertreten werde.';

  @override
  String agreementMultipleAccounts(String param) {
    return 'Ich stimme zu, dass ich nicht mehrere Konten erstellen werde (außer aus den in den $param angegebenen Gründen).';
  }

  @override
  String get searchOrStartNewDiscussion => 'Suche oder beginne eine neue Konversation';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get ultraBullet => 'UltraBullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Blitz';

  @override
  String get rapid => 'Schnellschach';

  @override
  String get classical => 'Klassisch';

  @override
  String get ultraBulletDesc => 'Wahnsinnig schnelle Spiele: Weniger als 30 Sekunden';

  @override
  String get bulletDesc => 'Sehr schnelle Partien: Weniger als 3 Minuten';

  @override
  String get blitzDesc => 'Schnelle Spiele: 3 bis 8 Minuten';

  @override
  String get rapidDesc => 'Schnellschachpartien: 8 bis 25 Minuten';

  @override
  String get classicalDesc => 'Klassische Partien: 25 Minuten und mehr';

  @override
  String get correspondenceDesc => 'Fernschachspiele: Ein oder mehrere Tage pro Zug';

  @override
  String get puzzleDesc => 'Schachtaktik-Trainer';

  @override
  String get important => 'Wichtig';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'Deine Frage könnte bereits $param1 beantwortet worden sein';
  }

  @override
  String get inTheFAQ => 'in den F.A.Q.';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return 'Um einen Nutzer wegen Betrugs oder schlechten Verhaltens zu melden, $param1';
  }

  @override
  String get useTheReportForm => 'nutze das Meldeformular';

  @override
  String toRequestSupport(String param1) {
    return 'Um Hilfe zu erhalten, $param1';
  }

  @override
  String get tryTheContactPage => 'probiere die Kontaktseite aus';

  @override
  String makeSureToRead(String param1) {
    return 'Bitte lies unbedingt: $param1';
  }

  @override
  String get theForumEtiquette => 'Die Forums-Etikette';

  @override
  String get pleaseBeNiceInTheForum => 'Bitte sei freundlich im Forum.';

  @override
  String get thisTopicIsArchived => 'Dieses Thema wurde archiviert und kann nicht mehr beantwortet werden.';

  @override
  String joinTheTeamXToPost(String param1) {
    return 'Tritt $param1 bei, um in diesem Forum schreiben zu können';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 Team';
  }

  @override
  String get youCannotPostYetPlaySomeGames => 'Du kannst noch nichts in den Foren schreiben. Spiel ein paar Partien!';

  @override
  String get subscribe => 'Abonnieren';

  @override
  String get unsubscribe => 'Abonnement beenden';

  @override
  String mentionedYouInX(String param1) {
    return 'erwähnte dich in \"$param1\".';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1 erwähnte dich in \"$param2\".';
  }

  @override
  String invitedYouToX(String param1) {
    return 'hat dich zu \"$param1\" eingeladen.';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1 hat dich zu \"$param2\" eingeladen.';
  }

  @override
  String get youAreNowPartOfTeam => 'Du bist nun Teammitglied.';

  @override
  String youHaveJoinedTeamX(String param1) {
    return 'Du bist \"$param1\" beigetreten.';
  }

  @override
  String get congratsYouWon => 'Glückwunsch, du hast gewonnen!';

  @override
  String gameVsX(String param1) {
    return 'Partie gegen $param1';
  }

  @override
  String resVsX(String param1, String param2) {
    return '$param1 gegen $param2';
  }

  @override
  String get lostAgainstTOSViolator => 'Du hast Elo an jemanden verloren, der gegen die Lichess -AGB verstoßen hat';

  @override
  String refundXpointsTimeControlY(String param1, String param2) {
    return 'Rückerstattung: $param1 $param2 Wertungspunkte.';
  }

  @override
  String get timeAlmostUp => 'Deine Zeit ist fast abgelaufen!';

  @override
  String get clickToRevealEmailAddress => '[Klicke, um die E-Mail-Adresse anzuzeigen]';

  @override
  String get download => 'Herunterladen';

  @override
  String get coachManager => 'Trainerverwaltung';

  @override
  String get streamerManager => 'Streamerverwaltung';

  @override
  String get cancelTournament => 'Turnier abbrechen';

  @override
  String get tournDescription => 'Turnierbeschreibung';

  @override
  String get tournDescriptionHelp => 'Etwas Besonderes, was du den Teilnehmern mitteilen möchtest? Versuche es kurz zu halten. Markdown-Links sind verfügbar: [name](https://url)';

  @override
  String get ratedFormHelp => 'Partien sind gewertet\nund beeinflussen die Wertungszahl der Spieler';

  @override
  String get onlyMembersOfTeam => 'Nur Teammitglieder';

  @override
  String get noRestriction => 'Keine Einschränkung';

  @override
  String get minimumRatedGames => 'Mindestanzahl gewerteter Partien';

  @override
  String get minimumAccountAge => 'Mindestalter des Kontos';

  @override
  String get titledPlayersBypassRestriction => 'Für Titelträger gilt diese Regelung nicht.';

  @override
  String get minimumRating => 'Niedrigste Wertungszahl';

  @override
  String get maximumWeeklyRating => 'Höchste Wertungszahl in dieser Woche';

  @override
  String positionInputHelp(String param) {
    return 'Füge eine gültige FEN ein, um jede Partie aus einer gegebenen Stellung zu beginnen.\nDas funktioniert nur für Standardspiele, nicht für Varianten.\nDu kannst den $param verwenden, um eine FEN-Stellung zu generieren und diese dann hier einfügen.\nLeer lassen, um Partien von der normalen Ausgangsstellung aus zu starten.';
  }

  @override
  String get cancelSimul => 'Die Simultan-Veranstaltung abbrechen';

  @override
  String get simulHostcolor => 'Farbe des Gastgebers für jede Partie';

  @override
  String get estimatedStart => 'Voraussichtliche Startzeit';

  @override
  String simulFeatured(String param) {
    return 'Auf $param zeigen';
  }

  @override
  String simulFeaturedHelp(String param) {
    return 'Zeige allen auf $param deine Simultan-Veranstaltung. Für private Simultan-Veranstaltungen deaktivieren.';
  }

  @override
  String get simulDescription => 'Simultan Beschreibung';

  @override
  String get simulDescriptionHelp => 'Möchtest du den Teilnehmern etwas mitteilen?';

  @override
  String youCanFormatTextUsing(String param) {
    return 'Du kannst Text mittels $param formatieren.';
  }

  @override
  String get embedsAvailable => 'Füge eine Partie-URL oder eine Studienkapitel-URL ein, um sie einzubetten.';

  @override
  String get inYourLocalTimezone => 'In deiner eigenen lokalen Zeitzone';

  @override
  String get tournChat => 'Turnierchat';

  @override
  String get noChat => 'Kein Chat';

  @override
  String get onlyTeamLeaders => 'Nur Teamleiter';

  @override
  String get onlyTeamMembers => 'Nur Teammitglieder';

  @override
  String get moveListNavigation => 'Zuglisten-Navigation';

  @override
  String get mouseTricks => 'Maus-Tricks';

  @override
  String get toggleLocalAnalysis => 'Lokale Computeranalyse aktivieren/deaktivieren';

  @override
  String get toggleAllAnalysis => 'Alle Computeranalysen aktivieren/deaktivieren';

  @override
  String get playComputerMove => 'Spiele den besten Computerzug';

  @override
  String get analysisOptions => 'Analyseoptionen';

  @override
  String get focusChat => 'Chat-Eingabefeld fokussieren';

  @override
  String get showHelpDialog => 'Diesen Hilfedialog anzeigen';

  @override
  String get reopenYourAccount => 'Wiedereröffnung deines Kontos';

  @override
  String get reopenYourAccountDescription => 'Wenn du deinen Account geschlossen hast, dann aber deine Meinung geändert hast, hast du die Chance, deinen Account wieder zu erhalten.';

  @override
  String get emailAssociatedToaccount => 'E-Mail-Adresse deines Kontos';

  @override
  String get sentEmailWithLink => 'Wir haben dir eine E-Mail mit einem Link geschickt.';

  @override
  String get tournamentEntryCode => 'Turnierbeitrittscode';

  @override
  String get hangOn => 'Moment mal!';

  @override
  String gameInProgress(String param) {
    return 'Du hast noch eine laufende Partie mit $param.';
  }

  @override
  String get abortTheGame => 'Partie abbrechen';

  @override
  String get resignTheGame => 'Partie aufgeben';

  @override
  String get youCantStartNewGame => 'Du kannst keine neue Partie starten, während du am Zug bist.';

  @override
  String get since => 'Seit';

  @override
  String get until => 'Bis';

  @override
  String get lichessDbExplanation => 'Aus gewerteten Partien aller Lichess-Spieler';

  @override
  String get switchSides => 'Seitenwechsel';

  @override
  String get closingAccountWithdrawAppeal => 'Dein Benutzerkonto zu schließen wird auch deinen Einspruch zurückziehen';

  @override
  String get ourEventTips => 'Unsere Tipps für die Organisation von Veranstaltungen';

  @override
  String get instructions => 'Anleitung';

  @override
  String get showMeEverything => 'Alles zeigen';

  @override
  String get lichessPatronInfo => 'Lichess ist eine Wohltätigkeitsorganisation und eine völlig kostenlose und freie Open-Source-Software. Wir sind auf Spenden unserer Nutzer bei Betriebskosten, der Entwicklung und bei der Content-Erstellung angewiesen. Ohne unsere großzügige Community wären wir nicht in der Lage, die Seite am Laufen zu halten. Vielen Dank, dass du uns beigetreten bist!';

  @override
  String get nothingToSeeHere => 'Im Moment gibt es hier nichts zu sehen.';

  @override
  String get stats => 'Statistiken';

  @override
  String get accessibility => 'Barrierefreiheit';

  @override
  String get enableBlindMode => 'Blindenmodus aktivieren';

  @override
  String get disableBlindMode => 'Blindenmodus deaktivieren';

  @override
  String get copyToClipboard => 'In die Zwischenablage kopieren';

  @override
  String get online => 'online';

  @override
  String get offline => 'offline';

  @override
  String get search => 'Suchen';

  @override
  String get clearSearch => 'Neue Suche';

  @override
  String searchInX(String param) {
    return 'Suche in \"$param\"';
  }

  @override
  String thereAreNoResultsForX(String param) {
    return 'Keine Ergebnisse für \"$param\"';
  }

  @override
  String get tags => 'Schlagwörter';

  @override
  String get enPassant => 'En passant';

  @override
  String get settings => 'Einstellungen';

  @override
  String get verifyingYourDevice => 'Dein Gerät wird überprüft...';

  @override
  String get chessOpenings => 'Schacheröffnungen';

  @override
  String get boards => 'Bretter';

  @override
  String get write => 'Schreiben';

  @override
  String get preview => 'Vorschau';

  @override
  String get done => 'Erledigt';

  @override
  String opponentLeftCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dein Gegner hat die Partie verlassen. Du kannst in $count Sekunden den Sieg beanspruchen.',
      one: 'Dein Gegner hat die Partie verlassen. Du kannst in $count Sekunde den Sieg beanspruchen.',
    );
    return '$_temp0';
  }

  @override
  String mateInXHalfMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Matt in $count Halbzügen',
      one: 'Matt in $count Halbzug',
    );
    return '$_temp0';
  }

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Grobe Patzer',
      one: '$count Grober Patzer',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '$count Fehler',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ungenauigkeiten',
      one: '$count Ungenauigkeit',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spieler',
      one: '$count Spieler',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '$count Partie',
    );
    return '$_temp0';
  }

  @override
  String ratingXOverYGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-Wertung aus $param2 Partien',
      one: '$count-Wertung aus $param2 Partien',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lesezeichen',
      one: '$count Lesezeichen',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '$count Stunde',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '$count Minute',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Platzierung wird alle $count Minuten aktualisiert',
      one: 'Platzierung wird minütlich aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '$count Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien mit dir',
      one: '$count Partie mit dir',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gewertet',
      one: '$count gewertet',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Siege',
      one: '$count Sieg',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Niederlagen',
      one: '$count Niederlage',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Remis',
      one: '$count Remis',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count laufende Partien',
      one: '$count laufende Partie',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dem Gegner $count Sekunden geben',
      one: 'Dem Gegner $count Sekunde geben',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Turnierpunkte',
      one: '$count Turnierpunkt',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Studien',
      one: '$count Studie',
    );
    return '$_temp0';
  }

  @override
  String nbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Simultanpartien',
      one: '$count Simultanschach',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count gewertete Spiele',
      one: '≥ $count gewertetes Spiel',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count gewertete $param2 Spiele',
      one: '≥ $count gewertetes $param2 Spiel',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du musst noch $count gewertete Partien mehr $param2 spielen',
      one: 'Du musst noch $count gewertete Partie mehr $param2 spielen',
    );
    return '$_temp0';
  }

  @override
  String needNbMoreGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du musst noch $count gewertete Spiele mehr spielen',
      one: 'Du musst noch $count gewertetes Spiel mehr spielen',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count importierte Partien',
      one: '$count importierte Partie',
    );
    return '$_temp0';
  }

  @override
  String nbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde online',
      one: '$count Freund online',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Follower',
      one: '$count Follower',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folgend',
      one: '$count folgend',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count laufende Partien',
      one: '$count laufende Partie',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Höchstens $count Zeichen.',
      one: 'Höchstens $count Zeichen.',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gesperrte Spieler',
      one: '$count gesperrter Spieler',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Forenbeiträge',
      one: '$count Forenbeitrag',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisWeek(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 Spieler diese Woche.',
      one: '$count $param2 Spieler diese Woche.',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verfügbar in $count Sprachen!',
      one: 'Verfügbar in $count Sprache!',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden, um den ersten Zug zu machen',
      one: '$count Sekunde, um den ersten Zug zu machen',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden',
      one: '$count Sekunde',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'und speichere $count Varianten im Voraus',
      one: 'und speichere $count Variante im Voraus',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => 'Ziehe, um zu beginnen';

  @override
  String get stormYouPlayTheWhitePiecesInAllPuzzles => 'Du spielst in allen Aufgaben mit den weißen Figuren';

  @override
  String get stormYouPlayTheBlackPiecesInAllPuzzles => 'Du spielst in allen Aufgaben mit den schwarzen Figuren';

  @override
  String get stormPuzzlesSolved => 'Aufgaben gelöst';

  @override
  String get stormNewDailyHighscore => 'Neuer Tagesrekord!';

  @override
  String get stormNewWeeklyHighscore => 'Neuer Wochenrekord!';

  @override
  String get stormNewMonthlyHighscore => 'Neuer Monatsrekord!';

  @override
  String get stormNewAllTimeHighscore => 'Neuer Allzeit-Rekord!';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return 'Dein vorheriger Rekord war $param';
  }

  @override
  String get stormPlayAgain => 'Erneut spielen';

  @override
  String stormHighscoreX(String param) {
    return 'Rekord: $param';
  }

  @override
  String get stormScore => 'Punktestand';

  @override
  String get stormMoves => 'Züge';

  @override
  String get stormAccuracy => 'Genauigkeit';

  @override
  String get stormCombo => 'Combo';

  @override
  String get stormTime => 'Zeit';

  @override
  String get stormTimePerMove => 'Zeit pro Zug';

  @override
  String get stormHighestSolved => 'Schwierigste gelöste Aufgabe';

  @override
  String get stormPuzzlesPlayed => 'Gespielte Aufgaben';

  @override
  String get stormNewRun => 'Neuer Durchlauf (drücke: Leertaste)';

  @override
  String get stormEndRun => 'Beende den Durchlauf (drücke: Eingabetaste)';

  @override
  String get stormHighscores => 'Rekorde';

  @override
  String get stormViewBestRuns => 'Beste Durchläufe anzeigen';

  @override
  String get stormBestRunOfDay => 'Bester Durchlauf des Tages';

  @override
  String get stormRuns => 'Durchläufe';

  @override
  String get stormGetReady => 'Mach dich bereit!';

  @override
  String get stormWaitingForMorePlayers => 'Warte auf weitere Teilnehmer...';

  @override
  String get stormRaceComplete => 'Rennen abgeschlossen!';

  @override
  String get stormSpectating => 'Zuschauen';

  @override
  String get stormJoinTheRace => 'Nimm am Rennen teil!';

  @override
  String get stormStartTheRace => 'Starte das Rennen';

  @override
  String stormYourRankX(String param) {
    return 'Deine Platzierung: $param';
  }

  @override
  String get stormWaitForRematch => 'Warte auf ein neues Rennen';

  @override
  String get stormNextRace => 'Nächstes Rennen';

  @override
  String get stormJoinRematch => 'Am nächsten Rennen teilnehmen';

  @override
  String get stormWaitingToStart => 'Warte auf den Start';

  @override
  String get stormCreateNewGame => 'Ein neues Rennen erstellen';

  @override
  String get stormJoinPublicRace => 'An einem öffentlichen Rennen teilnehmen';

  @override
  String get stormRaceYourFriends => 'Spiele ein Rennen mit deinen Freunden';

  @override
  String get stormSkip => 'überspringen';

  @override
  String get stormSkipHelp => 'Du kannst einen Zug pro Rennen überspringen:';

  @override
  String get stormSkipExplanation => 'Überspringe diesen Zug, um deine Kombination beizubehalten! Du kannst das nur einmal pro Rennen machen.';

  @override
  String get stormFailedPuzzles => 'Fehlgeschlagene Aufgaben';

  @override
  String get stormSlowPuzzles => 'Langsame Aufgaben';

  @override
  String get stormSkippedPuzzle => 'Übersprungene Aufgabe';

  @override
  String get stormThisWeek => 'Diese Woche';

  @override
  String get stormThisMonth => 'Dieser Monat';

  @override
  String get stormAllTime => 'Insgesamt';

  @override
  String get stormClickToReload => 'Klicke, um neu zu laden';

  @override
  String get stormThisRunHasExpired => 'Dieser Durchgang ist abgelaufen!';

  @override
  String get stormThisRunWasOpenedInAnotherTab => 'Dieser Durchgang wurde in einem anderen Fenster geöffnet!';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Durchläufe',
      one: '1 Durchlauf',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Durchläufe von $param2 gespielt',
      one: 'Hat einen Durchlauf von $param2 gespielt',
    );
    return '$_temp0';
  }

  @override
  String get streamerLichessStreamers => 'Lichess Streamer';

  @override
  String get studyPrivate => 'Privat';

  @override
  String get studyMyStudies => 'Meine Studien';

  @override
  String get studyStudiesIContributeTo => 'Studien, an denen ich mitwirke';

  @override
  String get studyMyPublicStudies => 'Meine öffentlichen Studien';

  @override
  String get studyMyPrivateStudies => 'Meine privaten Studien';

  @override
  String get studyMyFavoriteStudies => 'Meine Lieblingsstudien';

  @override
  String get studyWhatAreStudies => 'Was sind Studien?';

  @override
  String get studyAllStudies => 'Alle Studien';

  @override
  String studyStudiesCreatedByX(String param) {
    return 'Von $param erstellte Studien';
  }

  @override
  String get studyNoneYet => 'Bisher keine.';

  @override
  String get studyHot => 'Angesagt';

  @override
  String get studyDateAddedNewest => 'Veröffentlichungsdatum (neueste)';

  @override
  String get studyDateAddedOldest => 'Veröffentlichungsdatum (älteste)';

  @override
  String get studyRecentlyUpdated => 'Kürzlich aktualisiert';

  @override
  String get studyMostPopular => 'Beliebteste';

  @override
  String get studyAlphabetical => 'Alphabetisch';

  @override
  String get studyRelevant => 'Relevant';

  @override
  String get studyAddNewChapter => 'Neues Kapitel hinzufügen';

  @override
  String get studyAddMembers => 'Mitglieder hinzufügen';

  @override
  String get studyInviteToTheStudy => 'Zur Studie einladen';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'Bitte lade nur Leute ein, die dich kennen und die aktiv an dieser Studie teilnehmen möchten.';

  @override
  String get studySearchByUsername => 'Suche nach Benutzernamen';

  @override
  String get studySpectator => 'Zuschauer';

  @override
  String get studyContributor => 'Mitwirkender';

  @override
  String get studyRemove => 'Löschen';

  @override
  String get studyLeaveTheStudy => 'Studie verlassen';

  @override
  String get studyYouAreNowAContributor => 'Du bist jetzt ein Mitwirkender';

  @override
  String get studyYouAreNowASpectator => 'Du bist jetzt Zuschauer';

  @override
  String get studyPgnTags => 'PGN Tags';

  @override
  String get studyLike => 'Gefällt mir';

  @override
  String get studyNewTag => 'Neuer Tag';

  @override
  String get studyCommentThisPosition => 'Kommentiere diese Stellung';

  @override
  String get studyCommentThisMove => 'Kommentiere diesen Zug';

  @override
  String get studyAnnotateWithGlyphs => 'Mit Symbolen kommentieren';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => 'Das Kapitel ist zu kurz zum Analysieren.';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'Nur Mitwirkende an der Studie können eine Computeranalyse anfordern.';

  @override
  String get studyMakeSureTheChapterIsComplete => 'Stelle sicher, dass das Kapitel vollständig ist. Die Analyse kann nur einmal angefordert werden.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'Alle synchronisierten Mitglieder sehen die gleiche Stellung';

  @override
  String get studyShareChanges => 'Teile Änderungen mit den Zuschauern und speichere sie auf dem Server';

  @override
  String get studyPlaying => 'Laufende Partien';

  @override
  String get studyShowResults => 'Ergebnisse';

  @override
  String get studyShowEvalBar => 'Stellungsbewertungs-Balken';

  @override
  String get studyNext => 'Weiter';

  @override
  String get studyShareAndExport => 'Teilen und exportieren';

  @override
  String get studyCloneStudy => 'Klonen';

  @override
  String get studyStudyPgn => 'Studien PGN';

  @override
  String get studyChapterPgn => 'Kapitel PGN';

  @override
  String get studyCopyChapterPgn => 'PGN kopieren';

  @override
  String get studyCopyRawChapterPgn => 'PGN -Rohdaten kopieren';

  @override
  String get studyDownloadGame => 'Lade die Partie herunter';

  @override
  String get studyStudyUrl => 'Studien URL';

  @override
  String get studyCurrentChapterUrl => 'URL des aktuellen Kapitels';

  @override
  String get studyPasteToEmbedChapterInForumOrBlog => 'Um dieses Kapitel im Forum oder auf deinem Lichess-Blog einzubetten, kannst du das im Forum oder in deinem Lichess-Blog einfügen.';

  @override
  String get studyStartAtInitialPosition => 'Beginne mit der Anfangsstellung';

  @override
  String studyStartAtX(String param) {
    return 'Beginne mit $param';
  }

  @override
  String get studyEmbedInYourWebsite => 'In deine Webseite oder deinen Blog einbetten';

  @override
  String get studyReadMoreAboutEmbedding => 'Lies mehr über das Einbinden';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'Nur öffentliche Studien können eingebunden werden!';

  @override
  String get studyOpen => 'Öffnen';

  @override
  String studyXBroughtToYouByY(String param1, String param2) {
    return '$param1 präsentiert von $param2';
  }

  @override
  String get studyStudyNotFound => 'Studie nicht gefunden';

  @override
  String get studyEditChapter => 'Kapitel bearbeiten';

  @override
  String get studyNewChapter => 'Neues Kapitel';

  @override
  String studyImportFromChapterX(String param) {
    return 'Importiere aus $param';
  }

  @override
  String get studyOrientation => 'Ausrichtung';

  @override
  String get studyAnalysisMode => 'Analysemodus';

  @override
  String get studyPinnedChapterComment => 'Angepinnte Kapitelkommentare';

  @override
  String get studySaveChapter => 'Kapitel speichern';

  @override
  String get studyClearAnnotations => 'Anmerkungen löschen';

  @override
  String get studyClearVariations => 'Varianten löschen';

  @override
  String get studyDeleteChapter => 'Kapitel löschen';

  @override
  String get studyDeleteThisChapter => 'Kapitel löschen. Dies kann nicht rückgängig gemacht werden!';

  @override
  String get studyClearAllCommentsInThisChapter => 'Alle Kommentare, Symbole und gezeichnete Formen in diesem Kapitel löschen';

  @override
  String get studyRightUnderTheBoard => 'Direkt unterhalb des Bretts';

  @override
  String get studyNoPinnedComment => 'Keine';

  @override
  String get studyNormalAnalysis => 'Normale Analyse';

  @override
  String get studyHideNextMoves => 'Nächste Züge ausblenden';

  @override
  String get studyInteractiveLesson => 'Interaktive Übung';

  @override
  String studyChapterX(String param) {
    return 'Kapitel $param';
  }

  @override
  String get studyEmpty => 'Leer';

  @override
  String get studyStartFromInitialPosition => 'Von Ausgangsstellung starten';

  @override
  String get studyEditor => 'Editor';

  @override
  String get studyStartFromCustomPosition => 'Von benutzerdefinierter Stellung starten';

  @override
  String get studyLoadAGameByUrl => 'Lade eine Partie mittels URL';

  @override
  String get studyLoadAPositionFromFen => 'Lade eine Partie mittels FEN';

  @override
  String get studyLoadAGameFromPgn => 'Lade eine Partie mittels PGN';

  @override
  String get studyAutomatic => 'Automatisch';

  @override
  String get studyUrlOfTheGame => 'URL der Partie';

  @override
  String get studyCreateChapter => 'Kapitel erstellen';

  @override
  String get studyCreateStudy => 'Studie erstellen';

  @override
  String get studyEditStudy => 'Studie bearbeiten';

  @override
  String get studyVisibility => 'Sichtbarkeit';

  @override
  String get studyPublic => 'Öffentlich';

  @override
  String get studyUnlisted => 'Ungelistet';

  @override
  String get studyInviteOnly => 'Nur mit Einladung';

  @override
  String get studyAllowCloning => 'Klonen erlaubt';

  @override
  String get studyNobody => 'Niemand';

  @override
  String get studyOnlyMe => 'Nur ich';

  @override
  String get studyContributors => 'Mitwirkende';

  @override
  String get studyMembers => 'Mitglieder';

  @override
  String get studyEveryone => 'Alle';

  @override
  String get studyEnableSync => 'Sync aktivieren';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'Ja: Gleiche Stellung für alle';

  @override
  String get studyNoLetPeopleBrowseFreely => 'Nein: Unabhängige Navigation für alle';

  @override
  String get studyPinnedStudyComment => 'Angepinnter Studienkommentar';

  @override
  String get studyStart => 'Start';

  @override
  String get studyClearChat => 'Chat löschen';

  @override
  String get studyDeleteTheStudyChatHistory => 'Chatverlauf der Studie löschen? Dies kann nicht rückgängig gemacht werden!';

  @override
  String get studyDeleteStudy => 'Studie löschen';

  @override
  String studyConfirmDeleteStudy(String param) {
    return 'Die gesamte Studie löschen? Es gibt kein Zurück! Gib zur Bestätigung den Namen der Studie ein: $param';
  }

  @override
  String get studyWhereDoYouWantToStudyThat => 'Welche Studie möchtest du nutzen?';

  @override
  String get studyGoodMove => 'Guter Zug';

  @override
  String get studyBrilliantMove => 'Brillanter Zug';

  @override
  String get studyInterestingMove => 'Interessanter Zug';

  @override
  String get studyDubiousMove => 'Fragwürdiger Zug';

  @override
  String get studyOnlyMove => 'Einziger Zug';

  @override
  String get studyZugzwang => 'Zugzwang';

  @override
  String get studyEqualPosition => 'Ausgeglichene Stellung';

  @override
  String get studyUnclearPosition => 'Unklare Stellung';

  @override
  String get studyWhiteIsSlightlyBetter => 'Weiß steht leicht besser';

  @override
  String get studyBlackIsSlightlyBetter => 'Schwarz steht leicht besser';

  @override
  String get studyWhiteIsBetter => 'Weiß steht besser';

  @override
  String get studyBlackIsBetter => 'Schwarz steht besser';

  @override
  String get studyWhiteIsWinning => 'Weiß steht auf Gewinn';

  @override
  String get studyBlackIsWinning => 'Schwarz steht auf Gewinn';

  @override
  String get studyNovelty => 'Neuerung';

  @override
  String get studyDevelopment => 'Entwicklung';

  @override
  String get studyInitiative => 'Initiative';

  @override
  String get studyAttack => 'Angriff';

  @override
  String get studyCounterplay => 'Gegenspiel';

  @override
  String get studyTimeTrouble => 'Zeitnot';

  @override
  String get studyWithCompensation => 'Mit Kompensation';

  @override
  String get studyWithTheIdea => 'Mit der Idee';

  @override
  String get studyNextChapter => 'Nächstes Kapitel';

  @override
  String get studyPrevChapter => 'Vorheriges Kapitel';

  @override
  String get studyStudyActions => 'Studien-Aktionen';

  @override
  String get studyTopics => 'Themen';

  @override
  String get studyMyTopics => 'Meine Themen';

  @override
  String get studyPopularTopics => 'Beliebte Themen';

  @override
  String get studyManageTopics => 'Themen verwalten';

  @override
  String get studyBack => 'Zurück';

  @override
  String get studyPlayAgain => 'Erneut spielen';

  @override
  String get studyWhatWouldYouPlay => 'Was würdest du in dieser Stellung spielen?';

  @override
  String get studyYouCompletedThisLesson => 'Gratulation! Du hast diese Lektion abgeschlossen.';

  @override
  String studyPerPage(String param) {
    return '$param pro Seite';
  }

  @override
  String get studyGetTheTour => 'Brauchst du Hilfe? Hol dir die Tour!';

  @override
  String get studyWelcomeToLichessStudyTitle => 'Willkommen bei den Lichess -Studien!';

  @override
  String get studyWelcomeToLichessStudyText => 'Dies ist ein geteiltes Analysebrett.<br><br>Verwende es, um Spiele zu analysieren und zu kommentieren,<br>diskutiere Stellungen mit Freunden,<br>und verwende es natürlich für den Schachunterricht!<br><br>Es ist ein mächtiges Werkzeug, nehmen wir uns etwas Zeit, um zu sehen, wie es funktioniert.';

  @override
  String get studySharedAndSaveTitle => 'Geteilt und gespeichert';

  @override
  String get studySharedAndSavedText => 'Andere Mitglieder können deine Züge in Echtzeit sehen!<br> Zusätzlich wird alles für immer gespeichert.';

  @override
  String get studyStudyMembersTitle => 'Studienmitglieder';

  @override
  String studyStudyMembersText(String param1, String param2) {
    return '$param1 Zuschauer können die Studie ansehen und im Chat miteinander sprechen.<br><br>$param2 Mitwirkende können Züge ausführen und die Studie aktualisieren.';
  }

  @override
  String studyAddMembersText(String param) {
    return 'Klicke auf den $param Knopf.<br> Entscheide dann, wer oder wer nicht beitragen darf.';
  }

  @override
  String get studyStudyChaptersTitle => 'Studienkapitel';

  @override
  String get studyStudyChaptersText => 'Eine Studie kann mehrere Kapitel beinhalten.<br> Jedes Kapitel hat eine vordefinierte Ausgangsstellung und Zugbaum.';

  @override
  String get studyCommentPositionTitle => 'Kommentiere diese Stellung';

  @override
  String studyCommentPositionText(String param) {
    return 'Klicke auf den $param Knopf oder rechts-klicke auf die Zugliste auf der rechten Seite.<br> Kommentare werden geteilt und gespeichert.';
  }

  @override
  String get studyAnnotatePositionTitle => 'Kommentiere die Stellung';

  @override
  String get studyAnnotatePositionText => 'Klicke auf den !? Knopf oder rechts-klicke auf die Zugliste auf der rechten Seite.<br> Kommentar-Symbole werden geteilt und gespeichert.';

  @override
  String get studyConclusionTitle => 'Danke für Deine Zeit';

  @override
  String get studyConclusionText => 'Du findest deine <a href=\'/study/mine/hot\'>früheren Studien</a> auf deiner Profilseite.<br>Es gibt auch einen <a href=\'//lichess.org/blog/V0KrLSkAAMo3hsi4/study-chess-the-lichess-way\'>Blogbeitrag über Studien</a>.<br>Power-Benutzer möchten vielleicht \"?\" drücken, um Tastaturkürzel zu sehen.<br>Viel Spaß!';

  @override
  String get studyCreateChapterTitle => 'Lass uns ein Studienkapitel erstellen';

  @override
  String get studyCreateChapterText => 'Eine Studie kann mehrere Kapitel haben.<br>Jedes Kapitel hat einen eigenen Zugbaum,<br>und kann auf verschiedene Arten erstellt werden.';

  @override
  String get studyFromInitialPositionTitle => 'Von Ausgangsstellung beginnen';

  @override
  String get studyFromInitialPositionText => 'Nur eine Brettstellung für eine neue Partie.<br>Geeignet, um Eröffnungen zu erkunden.';

  @override
  String get studyCustomPositionTitle => 'Benutzerdefinierte Stellung';

  @override
  String get studyCustomPositionText => 'Baue das Brett auf deine eigene Weise auf.<br>Geeignet, um Endspiele zu erkunden.';

  @override
  String get studyLoadGameFromTheWebTitle => 'Lade eine Partie aus dem Internet';

  @override
  String get studyLoadGameFromTheWebText => 'Füge eine Partie-URL<br>(wie z.B. lichess.org/7fHIU0XI)<br>ein, um die Züge der Partie in das Kapitel zu laden.';

  @override
  String get studyFromFenStringTitle => 'Aus einer FEN-Zeichenkette';

  @override
  String get studyFromFenStringText => 'Fügen eine Position im FEN-Format<br><i>4k3/4rb2/8/7p/8/5Q2/1PP5/1K6 w</i><br>ein, um das Kapitel von dieser Stellung aus zu starten.';

  @override
  String get studyFromPgnGameTitle => 'Aus einer PGN';

  @override
  String get studyFromPgnGameText => 'Füge eine Partie im PGN-Format ein,<br>um Züge, Kommentare und Varianten in das Kapitel zu laden.';

  @override
  String get studyVariantsAreSupportedTitle => 'Studien unterstützen Schachvarianten';

  @override
  String get studyVariantsAreSupportedText => 'Ja, du kannst Crazyhouse<br>und alle Lichess -Varianten studieren!';

  @override
  String get studyChapterConclusionText => 'Kapitel werden für immer gespeichert.<br> Viel Spaß beim Organisieren deines Schachinhalts!';

  @override
  String get studyDoubleDefeat => 'Doppelte Niederlage';

  @override
  String get studyBlackDefeatWhiteCanNotWin => 'Niederlage von Schwarz, aber Weiß kann nicht gewinnen';

  @override
  String get studyWhiteDefeatBlackCanNotWin => 'Niederlage von Weiß, aber Schwarz kann nicht gewinnen';

  @override
  String get studyAnalysisEditor => 'Analyse-Editor';

  @override
  String get studyClearLocal => 'Lokale Analyse löschen?';

  @override
  String get studyClearPublished => 'Veröffentlichte Analyse löschen?';

  @override
  String get studyRequestAServerAnalysis => 'Computer-Analyse anfordern';

  @override
  String get studyAnalyzeOnYourDevice => 'Auf deinem Gerät analysieren';

  @override
  String get studySearchChapters => 'Kapitel durchsuchen';

  @override
  String get studySearchGames => 'Partien durchsuchen';

  @override
  String studyNbChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel',
      one: '$count Kapitel',
    );
    return '$_temp0';
  }

  @override
  String studyNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '$count Partie',
    );
    return '$_temp0';
  }

  @override
  String studyNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitglieder',
      one: '$count Mitglied',
    );
    return '$_temp0';
  }

  @override
  String studyPasteYourPgnTextHereUpToNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Füge deinen PGN Text hier ein, bis zu $count Partien.',
      one: 'Füge deinen PGN Text hier ein, bis zu $count Partie.',
    );
    return '$_temp0';
  }

  @override
  String get teamTeam => 'Team';

  @override
  String get teamTeamUpdates => 'Team-Updates';

  @override
  String get teamIncorrectEntryCode => 'Falscher Beitrittscode.';

  @override
  String teamBattleOfNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kampf von $count Teams',
      one: 'Kampf von $count Teams',
    );
    return '$_temp0';
  }

  @override
  String teamNbLeadersPerTeam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Führende pro Team',
      one: '$count Führende pro Team',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'Zwei-Faktor-Authentifizierung';

  @override
  String get tfaAuthenticationCode => 'Authentifizierungscode';

  @override
  String get tfaOpenTwoFactorApp => 'Öffne auf deinem Gerät die App zur zweistufigen Authentifizierung, um deinen Authentifizierungscode anzuzeigen und deine Identität zu bestätigen.';

  @override
  String get timeagoJustNow => 'in Kürze';

  @override
  String get timeagoRightNow => 'gerade eben';

  @override
  String get timeagoCompleted => 'abgeschlossen';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Sekunden',
      one: 'in $count Sekunde',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Minuten',
      one: 'in $count Minute',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Stunden',
      one: 'in $count Stunde',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Tagen',
      one: 'in $count Tag',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Wochen',
      one: 'in $count Woche',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Monaten',
      one: 'in $count Monat',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Jahren',
      one: 'in $count Jahr',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Minuten',
      one: 'vor $count Minute',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor $count Stunde',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor $count Tag',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Wochen',
      one: 'vor $count Woche',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Monaten',
      one: 'vor $count Monat',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Jahren',
      one: 'vor $count Jahr',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten verbleibend',
      one: '$count Minute verbleibend',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden verbleiben',
      one: '$count Stunde verbleiben',
    );
    return '$_temp0';
  }

  @override
  String get ublogCommunity => 'Gemeinschaft';

  @override
  String ublogXBlog(String param) {
    return 'Blog von $param';
  }

  @override
  String get ublogLatestBlogPosts => 'Neueste Blog-Beiträge';

  @override
  String get variantStandard => 'Standard';

  @override
  String get variantStandardTitle => 'Standardschachregeln (FIDE)';

  @override
  String get variantChess960 => 'Schach960';

  @override
  String get variantChess960Title => 'Die Startposition der Figuren auf der Grundreihe wird zufällig ermittelt.';

  @override
  String get variantKingOfTheHill => 'King of the Hill';

  @override
  String get variantKingOfTheHillTitle => 'Bring deinen König in die Mitte, um die Partie zu gewinnen.';

  @override
  String get variantThreeCheck => 'Three-Check';

  @override
  String get variantThreeCheckTitle => 'Biete deinem Gegner dreimal Schach, um diese Partie zu gewinnen.';

  @override
  String get variantAntichess => 'Räuberschach';

  @override
  String get variantAntichessTitle => 'Verliere alle deine Figuren (oder werde Patt gesetzt), um diese Partie zu gewinnen.';

  @override
  String get variantAtomic => 'Atomschach';

  @override
  String get variantAtomicTitle => 'Jage den gegnerischen König in die Luft, um zu gewinnen.';

  @override
  String get variantHorde => 'Horde';

  @override
  String get variantHordeTitle => 'Die eine Seite besitzt eine große Anzahl an Bauern, die andere eine normale Armee.';

  @override
  String get variantRacingKings => 'Racing Kings';

  @override
  String get variantRacingKingsTitle => 'Bringe deinen König auf die andere Seite des Bretts, um zu gewinnen.';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => 'Geschlagene Figuren können, statt eines regulären Zuges, auf das Brett zurückgebracht werden.';

  @override
  String get variantFromPosition => 'Von Stellung';

  @override
  String get variantFromPositionTitle => 'Standardschach mit einer selbstgewählten Stellung';
}
