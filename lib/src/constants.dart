import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const kLichessHost = String.fromEnvironment('LICHESS_HOST', defaultValue: 'lichess.dev');

/// The websocket host used when the server could not tell which ones to use, or the one set with
/// `--dart-define=LICHESS_WS_HOST`, which overrides the hosts given by the server.
///
/// Defaults to the socket host of lichess.org and lichess.dev, and to [kLichessHost] itself for
/// any other server, such as a local one, which serves its websockets on the same host.
const kLichessWSHost = String.fromEnvironment(
  'LICHESS_WS_HOST',
  defaultValue: kLichessHost == 'lichess.org' || kLichessHost == 'lichess.dev'
      ? 'socket.$kLichessHost'
      : kLichessHost,
);

const kLichessWSSecret = String.fromEnvironment(
  'LICHESS_WS_SECRET',
  defaultValue: 'somethingElseInProd',
);

const kLichessCDNHost = String.fromEnvironment(
  'LICHESS_CDN_HOST',
  defaultValue: 'https://lichess.org',
);

const kLichessOpeningExplorerHost = String.fromEnvironment(
  'LICHESS_OPENING_EXPLORER_HOST',
  defaultValue: 'explorer.lichess.org',
);

const kLichessTablebaseHost = String.fromEnvironment(
  'LICHESS_TABLEBASE_HOST',
  defaultValue: 'tablebase.lichess.org',
);

const kLichessExternalEngineEndpoint = String.fromEnvironment(
  'LICHESS_EXTERNAL_ENGINE_ENDPOINT',
  defaultValue: 'https://engine.lichess.ovh',
);

const kLichessVapidPublicKey = String.fromEnvironment(
  'LICHESS_VAPID_PUBLIC_KEY',
  defaultValue:
      'BKLo08qJgT9tmfl1dgFpvh5l-Dd17cpuqJ_ZWP-_mcfPjPns89Zjg3W49rrQR_AQJYzn4arFPiSb4_k0HM7NACA',
);

const kIsFdroidBuild = bool.fromEnvironment('isFdroidBuild');

const kLichessCustomUriSchemeName = 'org.lichess.mobile';

const kLichessClientId = 'lichess_mobile';

const kSRIStorageKey = 'socket_random_identifier';

const kFideRatingsUrl = 'https://ratings.fide.com/profile/';

// lichess
// https://github.com/lichess-org/lila/blob/4562a83cdb263c3ebf7e148c0f666f0ff92b91c7/modules/rating/src/main/Glicko.scala#L71
const kProvisionalDeviation = 110;
const kClueLessDeviation = 230;

const kMaintenanceDrawingAuthorUrl = 'https://www.pixiv.net/member.php?id=34624';
const kLichessMastodonUrl = 'https://mastodon.online/@lichess';
const kLichessBlueskyUrl = 'https://bsky.app/profile/lichess.org';
const kLichessDiscordUrl = 'https://discord.gg/lichess';

// UI
const double kCupertinoBarOpacity = 0.8;

const kGoldenRatio = 1.61803398875;

/// Use same box shadows as material widgets with elevation 1.
List<BoxShadow> get boardShadows =>
    defaultTargetPlatform == .iOS ? const <BoxShadow>[] : kElevationToShadow[1]!;

const kMaxClockTextScaleFactor = 1.94;
const kEmptyWidget = SizedBox.shrink();
const kTabletBoardTableSidePadding = 16.0;

/// Horizontal margin around the board on phones in portrait orientation, on screens where the board
/// does not span the whole screen width (analysis, learn, practice...).
///
/// It makes the board smaller, which leaves more vertical space below it.
const kPhoneBoardSideMargin = 12.0;

/// Horizontal margin around the board on phones with a short screen (`isShortVerticalScreen`) in
/// portrait orientation, wider than [kPhoneBoardSideMargin] to leave enough vertical space below
/// the board.
const kShortScreenBoardSideMargin = 32.0;

const kBottomBarHeight = 56.0;
const kMaterialPopupMenuMaxWidth = 500.0;

/// The threshold to detect screens with a small remaining height minus board.
const kSmallHeightMinusBoard = 200;
