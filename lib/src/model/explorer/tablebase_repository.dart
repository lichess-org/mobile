import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/chess.dart' show Variant;
import 'package:lichess_mobile/src/model/explorer/tablebase.dart';
import 'package:lichess_mobile/src/network/http.dart';

const _kRequestTimeout = Duration(seconds: 15);

/// A provider for fetching tablebase entries.
final tablebaseProvider = FutureProvider.autoDispose
    .family<TablebaseEntry?, ({String fen, Variant variant})>((ref, request) {
      final abort = Completer<void>();
      ref.onDispose(abort.complete);

      return ref
          .read(tablebaseRepositoryProvider)
          .getTablebaseEntry(request.fen, request.variant, abortTrigger: abort.future);
    }, name: 'TablebaseProvider');

final tablebaseRepositoryProvider = Provider<TablebaseRepository>((ref) {
  // The tablebase is public: it needs neither the bearer token nor the SRI.
  final client = ref.watch(sessionlessClientProvider);
  return TablebaseRepository(client);
}, name: 'TablebaseRepositoryProvider');

class const TablebaseRepository(final Client client) {
  Future<TablebaseEntry> getTablebaseEntry(
    String fen,
    Variant variant, {
    Future<void>? abortTrigger,
  }) {
    return client
        .readJson(
          Uri.https(kLichessTablebaseHost, _tablebasePath(variant), {
            'source': 'mobile',
            'fen': fen,
          }),
          mapper: TablebaseEntry.fromJson,
          abortTrigger: abortTrigger,
        )
        .timeout(_kRequestTimeout);
  }
}

String _tablebasePath(Variant variant) {
  // Standard, imported positions, and Chess960 all use the standard tablebase
  // endpoint; only variants with dedicated tablebases get their own path.
  return switch (variant) {
    Variant.standard || Variant.fromPosition || Variant.chess960 => '/standard',
    Variant.atomic => '/atomic',
    Variant.antichess => '/antichess',
    _ => throw ArgumentError.value(variant, 'variant', 'Unsupported tablebase variant.'),
  };
}
