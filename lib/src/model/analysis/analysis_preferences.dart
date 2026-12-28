import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_prefs.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'analysis_preferences.freezed.dart';
part 'analysis_preferences.g.dart';

final analysisPreferencesProvider = NotifierProvider<AnalysisPreferences, AnalysisPrefs>(
  AnalysisPreferences.new,
  name: 'AnalysisPreferencesProvider',
);

class AnalysisPreferences() extends Notifier<AnalysisPrefs> with PreferencesStorage<AnalysisPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.analysis;

  @override
  @protected
  AnalysisPrefs get defaults => AnalysisPrefs.defaults;

  @override
  AnalysisPrefs fromJson(Map<String, dynamic> json) => AnalysisPrefs.fromJson(json);

  @override
  AnalysisPrefs build() {
    return fetch();
  }

  Future<void> toggleServerAnalysis() {
    return save(state.copyWith(enableServerAnalysis: !state.enableServerAnalysis));
  }

  Future<void> toggleShowEvaluationGauge() {
    return save(state.copyWith(showEvaluationGauge: !state.showEvaluationGauge));
  }

  Future<void> toggleShowEngineLines() {
    return save(state.copyWith(showEngineLines: !state.showEngineLines));
  }

  Future<void> toggleAnnotations() {
    return save(state.copyWith(showAnnotations: !state.showAnnotations));
  }

  Future<void> togglePgnComments() {
    return save(state.copyWith(showPgnComments: !state.showPgnComments));
  }

  Future<void> toggleShowBestMoveArrow() {
    return save(state.copyWith(showBestMoveArrow: !state.showBestMoveArrow));
  }

  Future<void> toggleInlineNotation() {
    return save(state.copyWith(inlineNotation: !state.inlineNotation));
  }

  Future<void> toggleShowUndefendedPieces() {
    return save(state.copyWith(showUndefendedPieces: !state.showUndefendedPieces));
  }

  Future<void> toggleShowPinnedPieces() {
    return save(state.copyWith(showPinnedPieces: !state.showPinnedPieces));
  }

  Future<void> toggleShowCheckableKing() {
    return save(state.copyWith(showCheckableKing: !state.showCheckableKing));
  }

  Future<void> toggleShowTrappedPieces() {
    return save(state.copyWith(showTrappedPieces: !state.showTrappedPieces));
  }

  Future<void> toggleChartSeries(AnalysisChartSeries series) {
    final current = List<String>.from(state.visibleChartSeries);
    if (current.contains(series.name)) {
      current.remove(series.name);
    } else {
      current.add(series.name);
    }
    return save(state.copyWith(visibleChartSeries: current));
  }
}

const List<String> _defaultChartSeriesNames = [
  'accuracy',
  'local',
  'material',
  'principled',
  'critical',
  'moves',
];

@Freezed(fromJson: true, toJson: true)
sealed class const AnalysisPrefs._()
    with _$AnalysisPrefs
    implements Serializable, CommonAnalysisPrefs {
  const factory({
    @JsonKey(defaultValue: true) required bool enableServerAnalysis,
    required bool showEvaluationGauge,
    @JsonKey(defaultValue: false) required bool showEngineLines,
    required bool showBestMoveArrow,
    required bool showAnnotations,
    required bool showPgnComments,
    @JsonKey(defaultValue: false) required bool inlineNotation,
    @JsonKey(defaultValue: false) required bool showUndefendedPieces,
    @JsonKey(defaultValue: false) required bool showPinnedPieces,
    @JsonKey(defaultValue: false) required bool showCheckableKing,
    @JsonKey(defaultValue: false) required bool showTrappedPieces,
    @JsonKey(defaultValue: _defaultChartSeriesNames) required List<String> visibleChartSeries,
  }) = _AnalysisPrefs;

  static const defaults = AnalysisPrefs(
    enableServerAnalysis: true,
    showEvaluationGauge: true,
    showEngineLines: false,
    showBestMoveArrow: true,
    showAnnotations: true,
    showPgnComments: true,
    inlineNotation: false,
    showUndefendedPieces: false,
    showPinnedPieces: false,
    showCheckableKing: false,
    showTrappedPieces: false,
    visibleChartSeries: _defaultChartSeriesNames,
  );

  /// Parsed set of currently enabled analysis graph series.
  Set<AnalysisChartSeries> get enabledChartSeries => {
    for (final name in visibleChartSeries) ?AnalysisChartSeries.fromName(name),
  };

  factory fromJson(Map<String, dynamic> json) {
    return _$AnalysisPrefsFromJson(json);
  }
}
