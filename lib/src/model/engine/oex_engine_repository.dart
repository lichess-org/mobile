import 'dart:io';

import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine.dart';
import 'package:logging/logging.dart';

final _logger = Logger('OexEngineRepository');

const kOexEnginesChannelName = 'mobile.lichess.org/oex_engines';

/// A provider for [OexEngineRepository].
final oexEngineRepositoryProvider = Provider<OexEngineRepository>((ref) {
  return OexEngineRepository();
}, name: 'OexEngineRepositoryProvider');

/// The OEX engines installed on this Android device, or none on other platforms.
///
/// Not retried: an evaluator waiting on a failed lookup should fall back to built-in Stockfish.
final oexEnginesProvider = FutureProvider.autoDispose<IList<OexEngine>>(
  (ref) => ref.read(oexEngineRepositoryProvider).getOexEngines(),
  name: 'OexEnginesProvider',
  retry: (_, _) => null,
);

/// The OEX engine the user chose for [context], while it is installed and supports standard chess.
///
/// Null in a context that names its own engine, or for variants requiring Fairy-Stockfish.
final chosenOexEngineProvider = Provider.autoDispose.family<OexEngine?, EvaluationContext>((
  ref,
  context,
) {
  if (context.enginePref != null) return null;
  if (!officialStockfishVariants.contains(context.variant) ||
      hasNonStandardMaterial(context.initialPosition)) {
    return null;
  }
  final id = ref.watch(engineEvaluationPreferencesProvider.select((prefs) => prefs.oexEngineId));
  if (id == null) return null;
  final engines = ref.watch(oexEnginesProvider).value;
  return engines == null ? null : findOexEngine(engines, id);
}, name: 'ChosenOexEngineProvider');

/// The OEX engine with [id] among [engines], if installed.
OexEngine? findOexEngine(Iterable<OexEngine> engines, String id) =>
    engines.firstWhereOrNull((engine) => engine.id == id);

class OexEngineRepository {
  OexEngineRepository({
    MethodChannel channel = const MethodChannel(kOexEnginesChannelName),
    bool? isSupported,
  }) : _channel = channel,
       _isSupported = isSupported ?? (!kIsWeb && Platform.isAndroid);

  final MethodChannel _channel;
  final bool _isSupported;

  Future<IList<OexEngine>> getOexEngines() async {
    if (!_isSupported) return const IListConst([]);
    try {
      final rawList = await _channel.invokeListMethod<Object?>('listEngines');
      if (rawList == null) return const IListConst([]);
      final engines = <OexEngine>[];
      for (final item in rawList) {
        if (item is Map<Object?, Object?>) {
          try {
            engines.add(OexEngine.fromMap(item));
          } catch (e, st) {
            _logger.warning('Skipping malformed OEX engine entry: $item', e, st);
          }
        }
      }
      return engines.toIList();
    } on MissingPluginException {
      return const IListConst([]);
    } on PlatformException catch (e, st) {
      _logger.warning('Failed to list OEX engines', e, st);
      return const IListConst([]);
    }
  }

  Future<ResolvedOexExecutable?> resolveExecutable(OexEngine engine) async {
    if (!_isSupported) return null;
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('resolveExecutable', {
        'packageName': engine.packageName,
        'fileName': engine.fileName,
      });
      if (raw == null) return null;
      return ResolvedOexExecutable.fromMap(raw);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e, st) {
      _logger.warning('Failed to resolve executable for ${engine.id}', e, st);
      return null;
    }
  }
}