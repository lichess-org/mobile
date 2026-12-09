import 'package:chessground/chessground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:material_ui/material_ui.dart';

part 'board_preferences.freezed.dart';
part 'board_preferences.g.dart';

const kBoardDefaultBrightnessFilter = 1.0;
const kBoardDefaultContrastFilter = 1.0;
const kBoardDefaultHueFilter = 0.0;

/// The brightness filter of the boards when they are dimmed in dark mode.
const kBoardDimmedBrightnessFilter = 0.85;

final boardPreferencesProvider = NotifierProvider<BoardPreferences, BoardPrefs>(
  BoardPreferences.new,
  name: 'BoardPreferencesProvider',
);

class BoardPreferences() extends Notifier<BoardPrefs> with PreferencesStorage<BoardPrefs> {
  @override
  @protected
  PrefCategory get prefCategory => PrefCategory.board;

  @override
  @protected
  BoardPrefs get defaults => BoardPrefs.defaults;

  @override
  BoardPrefs fromJson(Map<String, dynamic> json) => BoardPrefs.fromJson(json);

  @override
  BoardPrefs build() {
    return fetch();
  }

  Future<void> setPieceSet(PieceSet pieceSet) {
    return save(state.copyWith(pieceSet: pieceSet));
  }

  Future<void> toggleEnable3dAssets(bool enable3dAssets) async {
    state = state.copyWith(enable3dAssets: enable3dAssets);
    await save(state);
  }

  Future<void> setBoardTheme(BoardTheme boardTheme) async {
    await save(state.copyWith(boardTheme: boardTheme));
  }

  Future<void> togglePremoves() async {
    await save(state.copyWith(premoves: !state.premoves));
  }

  Future<void> toggleConfirmResignAndDraw() async {
    await save(state.copyWith(confirmResignAndDraw: !state.confirmResignAndDraw));
  }

  Future<void> setPieceShiftMethod(PieceShiftMethod pieceShiftMethod) async {
    await save(state.copyWith(pieceShiftMethod: pieceShiftMethod));
  }

  Future<void> toggleMoveOnRelease() async {
    await save(state.copyWith(moveOnRelease: !state.moveOnRelease));
  }

  Future<void> setCastlingMethod(CastlingMethod castlingMethod) {
    return save(state.copyWith(castlingMethod: castlingMethod));
  }

  Future<void> toggleHapticFeedback() {
    return save(state.copyWith(hapticFeedback: !state.hapticFeedback));
  }

  Future<void> toggleImmersiveModeWhilePlaying() {
    return save(
      state.copyWith(immersiveModeWhilePlaying: !(state.immersiveModeWhilePlaying ?? false)),
    );
  }

  Future<void> toggleShowLegalMoves() {
    return save(state.copyWith(showLegalMoves: !state.showLegalMoves));
  }

  Future<void> toggleBoardHighlights() {
    return save(state.copyWith(boardHighlights: !state.boardHighlights));
  }

  Future<void> toggleCoordinates() {
    return save(state.copyWith(coordinates: !state.coordinates));
  }

  Future<void> toggleBorder() {
    return save(state.copyWith(showBorder: !state.showBorder));
  }

  Future<void> toggleDimInDarkMode() {
    return save(state.copyWith(dimInDarkMode: !state.dimInDarkMode));
  }

  Future<void> togglePieceAnimation() {
    return save(state.copyWith(pieceAnimation: !state.pieceAnimation));
  }

  Future<void> toggleMagnifyDraggedPiece() {
    return save(state.copyWith(magnifyDraggedPiece: !state.magnifyDraggedPiece));
  }

  Future<void> setDragTargetKind(DragTargetKind dragTargetKind) {
    return save(state.copyWith(dragTargetKind: dragTargetKind));
  }

  Future<void> setMaterialDifferenceFormat(MaterialDifferenceFormat materialDifferenceFormat) {
    return save(state.copyWith(materialDifferenceFormat: materialDifferenceFormat));
  }

  Future<void> setClockPosition(ClockPosition clockPosition) {
    return save(state.copyWith(clockPosition: clockPosition));
  }

  Future<void> setLandscapeBoardPosition(LandscapeBoardPosition landscapeBoardPosition) {
    return save(state.copyWith(landscapeBoardPosition: landscapeBoardPosition));
  }

  Future<void> toggleMoveListDisplay() {
    return save(state.copyWith(moveListDisplay: !state.moveListDisplay));
  }

  Future<void> toggleEnableShapeDrawings() {
    return save(state.copyWith(enableShapeDrawings: !state.enableShapeDrawings));
  }

  Future<void> setShapeColor(ShapeColor shapeColor) {
    return save(state.copyWith(shapeColor: shapeColor));
  }

  Future<void> adjustColors({double? brightness, double? contrast, double? hue}) {
    return save(
      state.copyWith(
        brightness: brightness ?? state.brightness,
        contrast: contrast ?? state.contrast,
        hue: hue ?? state.hue,
      ),
    );
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const BoardPrefs._() with _$BoardPrefs implements Serializable {
  @Assert(
    'brightness >= 0.2 && brightness <= 1.4, contrast >= 0.4 && contrast <= 2.0 && hue >= 0.0 && hue <= 360.0',
  )
  const factory({
    @JsonKey(defaultValue: PieceSet.cburnett, unknownEnumValue: PieceSet.cburnett)
    required PieceSet pieceSet,
    @JsonKey(defaultValue: false)
    required bool enable3dAssets,
    @JsonKey(defaultValue: BoardTheme.brown, unknownEnumValue: BoardTheme.brown)
    required BoardTheme boardTheme,
    bool? immersiveModeWhilePlaying,
    required bool hapticFeedback,
    required bool showLegalMoves,
    required bool boardHighlights,
    required bool coordinates,
    required bool pieceAnimation,
    @JsonKey(
      defaultValue: MaterialDifferenceFormat.materialDifference,
      unknownEnumValue: MaterialDifferenceFormat.materialDifference,
    )
    required MaterialDifferenceFormat materialDifferenceFormat,
    @JsonKey(defaultValue: ClockPosition.right, unknownEnumValue: ClockPosition.right)
    required ClockPosition clockPosition,
    @JsonKey(
      defaultValue: LandscapeBoardPosition.left,
      unknownEnumValue: LandscapeBoardPosition.left,
    )
    required LandscapeBoardPosition landscapeBoardPosition,
    @JsonKey(defaultValue: PieceShiftMethod.either, unknownEnumValue: PieceShiftMethod.either)
    required PieceShiftMethod pieceShiftMethod,
    @JsonKey(defaultValue: false) required bool moveOnRelease,
    @JsonKey(
      defaultValue: CastlingMethod.kingOverRook,
      unknownEnumValue: CastlingMethod.kingOverRook,
    )
    required CastlingMethod castlingMethod,
    @JsonKey(defaultValue: true) required bool moveListDisplay,
    @JsonKey(defaultValue: true) required bool premoves,
    @JsonKey(defaultValue: true) required bool confirmResignAndDraw,

    /// Whether to enable shape drawings on the board for games and puzzles.
    @JsonKey(defaultValue: true) required bool enableShapeDrawings,
    @JsonKey(defaultValue: true) required bool magnifyDraggedPiece,
    @JsonKey(defaultValue: DragTargetKind.circle, unknownEnumValue: DragTargetKind.circle)
    required DragTargetKind dragTargetKind,
    @JsonKey(defaultValue: ShapeColor.green, unknownEnumValue: ShapeColor.green)
    required ShapeColor shapeColor,
    @JsonKey(defaultValue: false) required bool showBorder,

    /// Whether to dim the boards in dark mode, overriding the [brightness] filter.
    ///
    /// On for new installs ([defaults]), off for stored preferences that predate the setting.
    @JsonKey(defaultValue: false) required bool dimInDarkMode,
    @JsonKey(defaultValue: kBoardDefaultBrightnessFilter) required double brightness,
    @JsonKey(defaultValue: kBoardDefaultContrastFilter) required double contrast,
    @JsonKey(defaultValue: kBoardDefaultHueFilter) required double hue,
  }) = _BoardPrefs;

  static const defaults = BoardPrefs(
    pieceSet: PieceSet.cburnett,
    enable3dAssets: false,
    boardTheme: BoardTheme.brown,
    immersiveModeWhilePlaying: false,
    hapticFeedback: true,
    showLegalMoves: true,
    boardHighlights: true,
    coordinates: true,
    pieceAnimation: true,
    materialDifferenceFormat: MaterialDifferenceFormat.materialDifference,
    clockPosition: ClockPosition.right,
    landscapeBoardPosition: LandscapeBoardPosition.left,
    moveListDisplay: true,
    premoves: true,
    confirmResignAndDraw: true,
    pieceShiftMethod: PieceShiftMethod.either,
    moveOnRelease: false,
    castlingMethod: CastlingMethod.kingOverRook,
    enableShapeDrawings: true,
    magnifyDraggedPiece: true,
    dragTargetKind: DragTargetKind.circle,
    shapeColor: ShapeColor.green,
    showBorder: false,
    dimInDarkMode: true,
    brightness: kBoardDefaultBrightnessFilter,
    contrast: kBoardDefaultContrastFilter,
    hue: kBoardDefaultHueFilter,
  );

  bool get hasColorAdjustments =>
      brightness != kBoardDefaultBrightnessFilter ||
      contrast != kBoardDefaultContrastFilter ||
      hue != kBoardDefaultHueFilter;

  /// Whether the boards are dimmed when the app has the [appBrightness], overriding the
  /// [brightness] filter.
  bool isDimmed(Brightness appBrightness) => dimInDarkMode && appBrightness == .dark;

  /// The brightness filter to apply to the boards when the app has the [appBrightness].
  double effectiveBrightness(Brightness appBrightness) =>
      isDimmed(appBrightness) ? kBoardDimmedBrightnessFilter : brightness;

  ChessboardSettings toBoardSettings(Variant variant, {required Brightness appBrightness}) {
    return ChessboardSettings(
      pieceAssets: pieceSet.assets,
      enable3dAssets: enable3dAssets,
      colorScheme: boardTheme.colors,
      brightness: effectiveBrightness(appBrightness),
      contrast: contrast,
      hue: hue,
      border: showBorder
          ? BoardBorder(color: darken(boardTheme.colors.darkSquare, 0.2), width: 16.0)
          : null,
      showValidMoves: showLegalMoves,
      showLastMove: boardHighlights,
      enableCoordinates: coordinates,
      animationDuration: pieceAnimationDuration,
      dragFeedbackScale: magnifyDraggedPiece ? 2.0 : 1.0,
      dragFeedbackOffset: Offset(0.0, magnifyDraggedPiece ? -1.0 : 0.0),
      dragTargetKind: dragTargetKind,
      pieceShiftMethod: pieceShiftMethod,
      moveOnRelease: moveOnRelease,
      drawShape: DrawShapeOptions(enable: enableShapeDrawings, newShapeColor: shapeColor.color),
      enableDrops: variant == Variant.crazyhouse,
      canPromoteToKing: variant == Variant.antichess,
    );
   debugPrint('Created ChessBoardSettings - enable3dAssets: ${settings.enable3dAssets}');
   return settings;
  }

  factory fromJson(Map<String, dynamic> json) {
    return _$BoardPrefsFromJson(json);
  }

  Duration get pieceAnimationDuration =>
      pieceAnimation ? const Duration(milliseconds: 150) : Duration.zero;
}

/// Colors taken from lila: https://github.com/lichess-org/chessground/blob/54a7e71bf88701c1109d3b9b8106b464012b94cf/src/state.ts#L178
enum ShapeColor() {
  green,
  red,
  blue,
  yellow;

  Color get color => Color(switch (this) {
    ShapeColor.green => 0x15781B,
    ShapeColor.red => 0x882020,
    ShapeColor.blue => 0x003088,
    ShapeColor.yellow => 0xe68f00,
  }).withAlpha(0xAA);
}

/// The chessboard theme.
enum BoardTheme(final String label, final String gifApiName) {
  system('System', 'system'),
  brown('Brown', 'brown'),
  wood('Wood', 'wood'),
  wood2('Wood 2', 'wood2'),
  wood3('Wood 3', 'wood3'),
  wood4('Wood 4', 'wood4'),
  maple('Maple', 'maple'),
  maple2('Maple 2', 'maple2'),
  blue('Blue', 'blue'),
  blue2('Blue 2', 'blue2'),
  blue3('Blue 3', 'blue3'),
  blueMarble('Blue Marble', 'blue-marble'),
  canvas('Canvas', 'canvas'),
  leather('Leather', 'leather'),
  ic('IC', 'ic'),
  green('Green', 'green'),
  marble('Marble', 'marble'),
  greenPlastic('Green Plastic', 'green-plastic'),
  grey('Grey', 'grey'),
  metal('Metal', 'metal'),
  olive('Olive', 'olive'),
  newspaper('Newspaper', 'newspaper'),
  purple('Purple', 'purple'),
  purpleDiag('Purple-Diag', 'purple-diag'),
  pinkPyramid('Pink', 'pink'),
  horsey('Horsey', 'horsey'),
  
/// 3D boards
  blackwhitealuminium('Black White Aluminium','blackwhitealuminium'),
  chinablue('China Blue','chinablue'),
  chinagreen('China Green','chinagreen'),
  chinagrey('China Grey','chinagrey'),
  chinascarlet('China Scarlet','chinascarlet'),
  jade('Jade','jade'),
  lightwood('Light Wood','lightwood'),
  powercoated('Power Coated','powercoated'),
  rosewood('Rosewood','rosewood'),
  wax('Wax','wax');

  static List<BoardTheme> get3dBoards() => [BoardTheme.chinablue,BoardTheme.chinagreen, BoardTheme.chinascarlet, BoardTheme.jade, BoardTheme.lightwood, BoardTheme.powercoated, BoardTheme.rosewood,BoardTheme.wax];

  static List<BoardTheme> get2dBoards() => [BoardTheme.system, BoardTheme.blue,BoardTheme.blue2,BoardTheme.blue3,BoardTheme.blueMarble,BoardTheme.canvas,BoardTheme.wood,BoardTheme.wood2,BoardTheme.wood3,BoardTheme.wood4,BoardTheme.maple,BoardTheme.maple2,BoardTheme.brown,BoardTheme.leather,BoardTheme.ic,BoardTheme.green,BoardTheme.marble,BoardTheme.greenPlastic,BoardTheme.grey,BoardTheme.metal,BoardTheme.olive,BoardTheme.newspaper,BoardTheme.purple,BoardTheme.purpleDiag, BoardTheme.pinkPyramid, BoardTheme.horsey];

  ChessboardColorScheme get colors {
    switch (this) {
      case BoardTheme.system:
        return getBoardColorScheme() ?? ChessboardColorScheme.brown;
      case BoardTheme.blue:
        return ChessboardColorScheme.blue;
      case BoardTheme.blue2:
        return ChessboardColorScheme.blue2;
      case BoardTheme.blue3:
        return ChessboardColorScheme.blue3;
      case BoardTheme.blueMarble:
        return ChessboardColorScheme.blueMarble;
      case BoardTheme.canvas:
        return ChessboardColorScheme.canvas;
      case BoardTheme.wood:
        return ChessboardColorScheme.wood;
      case BoardTheme.wood2:
        return ChessboardColorScheme.wood2;
      case BoardTheme.wood3:
        return ChessboardColorScheme.wood3;
      case BoardTheme.wood4:
        return ChessboardColorScheme.wood4;
      case BoardTheme.maple:
        return ChessboardColorScheme.maple;
      case BoardTheme.maple2:
        return ChessboardColorScheme.maple2;
      case BoardTheme.brown:
        return ChessboardColorScheme.brown;
      case BoardTheme.leather:
        return ChessboardColorScheme.leather;
      case BoardTheme.ic:
        return ChessboardColorScheme.ic;
      case BoardTheme.green:
        return ChessboardColorScheme.green;
      case BoardTheme.marble:
        return ChessboardColorScheme.marble;
      case BoardTheme.greenPlastic:
        return ChessboardColorScheme.greenPlastic;
      case BoardTheme.grey:
        return ChessboardColorScheme.grey;
      case BoardTheme.metal:
        return ChessboardColorScheme.metal;
      case BoardTheme.olive:
        return ChessboardColorScheme.olive;
      case BoardTheme.newspaper:
        return ChessboardColorScheme.newspaper;
      case BoardTheme.purple:
        return ChessboardColorScheme.purple;
      case BoardTheme.purpleDiag:
        return ChessboardColorScheme.purpleDiag;
      case BoardTheme.pinkPyramid:
        return ChessboardColorScheme.pinkPyramid;
      case BoardTheme.horsey:
        return ChessboardColorScheme.horsey;

	/// 3D Boards
      case BoardTheme.blackwhitealuminium:
	return ChessboardColorScheme.blackwhitealuminium;
      case BoardTheme.chinablue:
	return ChessboardColorScheme.chinablue;
      case BoardTheme.chinagreen:
	return ChessboardColorScheme.chinagreen;
      case BoardTheme.chinagrey:
	return ChessboardColorScheme.chinagrey;
      case BoardTheme.chinascarlet:
	return ChessboardColorScheme.chinascarlet;
      case BoardTheme.rosewood:
	return ChessboardColorScheme.rosewood;
      case BoardTheme.powercoated:
	return ChessboardColorScheme.powercoated;
      case BoardTheme.lightwood:
	return ChessboardColorScheme.lightwood;
      case BoardTheme.jade:
	return ChessboardColorScheme.jade;
      case BoardTheme.wax:
	return ChessboardColorScheme.wax;   
    }
      
}

  Widget get thumbnail => switch (this) {
    BoardTheme.system => SizedBox(
      height: 44,
      width: 44 * 6,
      child: Row(
        children: [
          for (final c in const [1, 2, 3, 4, 5, 6])
            Container(
              width: 44,
              color: c.isEven
                  ? BoardTheme.system.colors.darkSquare
                  : BoardTheme.system.colors.lightSquare,
            ),
        ],
      ),
    ),
    BoardTheme.ic => SizedBox(
      height: 44,
      width: 44 * 6,
      child: Row(
        children: [
          for (final c in const [1, 2, 3, 4, 5, 6])
            Container(
              width: 44,
              color: c.isEven ? BoardTheme.ic.colors.darkSquare : BoardTheme.ic.colors.lightSquare,
            ),
        ],
      ),
    ),
    _ => Image.asset(
      'assets/board-thumbnails/$name.jpg',
      height: 44,
      errorBuilder: (context, o, st) => const SizedBox.shrink(),
    ),
  };
}

enum MaterialDifferenceFormat() {
  materialDifference,
  capturedPieces,
  hidden;

  bool get visible => this != MaterialDifferenceFormat.hidden;

  String l10n(AppLocalizations l10n) => switch (this) {
    MaterialDifferenceFormat.materialDifference => l10n.preferencesMaterialDifference,
    MaterialDifferenceFormat.capturedPieces => l10n.mobileSettingsMaterialDifferenceCapturedPieces,
    MaterialDifferenceFormat.hidden => l10n.puzzleHidden, // should be good to reuse this
  };
}

enum ClockPosition() {
  left,
  right;

  String label(AppLocalizations l10n) => switch (this) {
    ClockPosition.left => l10n.mobilePositionLeft,
    ClockPosition.right => l10n.mobilePositionRight,
  };
}

enum LandscapeBoardPosition(final TextDirection textDirection) {
  left(TextDirection.ltr),
  right(TextDirection.rtl);

  String label(AppLocalizations l10n) => switch (this) {
    LandscapeBoardPosition.left => l10n.mobilePositionLeft,
    LandscapeBoardPosition.right => l10n.mobilePositionRight,
  };
}

enum CastlingMethod() {
  /// Allow castling by moving either the king over the rook or two squares (to match lichess website).
  kingOverRook,

  /// Allow castling only by moving the king two squares.
  kingTwoSquares;

  String l10n(AppLocalizations l10n) => switch (this) {
    CastlingMethod.kingOverRook => l10n.preferencesCastleByMovingOntoTheRook,
    CastlingMethod.kingTwoSquares => l10n.preferencesCastleByMovingTwoSquares,
  };
}

String dragTargetKindLabel(AppLocalizations l10n, DragTargetKind kind) => switch (kind) {
  DragTargetKind.circle => l10n.mobileSettingsDraggedTargetCircle,
  DragTargetKind.square => l10n.mobileSettingsDraggedTargetSquare,
  DragTargetKind.none => l10n.none,
};
