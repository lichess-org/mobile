import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/db/openings_database.dart';
import 'package:lichess_mobile/src/service/opening_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late ProviderContainer container;

  setUp(() async {
    final database = await databaseFactoryFfi.openDatabase(
      File('assets/chess_openings.db').absolute.path,
      options: OpenDatabaseOptions(readOnly: true),
    );
    container = ProviderContainer(
      overrides: [
        openingsDatabaseProvider.overrideWith((ref) {
          ref.onDispose(database.close);
          return database;
        }),
      ],
    );
    addTearDown(container.dispose);
  });

  group('OpeningService.searchOpenings', () {
    test('returns the shortest record for a repeated opening key', () async {
      final results = await container
          .read(openingServiceProvider)
          .searchOpenings('Sicilian Defense');

      expect(results.first.name, 'Sicilian Defense');
      expect(results.first.eco, 'B20');
      expect(results.where((opening) => opening.name == 'Sicilian Defense'), hasLength(1));
    });

    test('matches partial and accent-normalized names', () async {
      final service = container.read(openingServiceProvider);

      expect((await service.searchOpenings('Sicil')).first.name, 'Sicilian Defense');
      expect((await service.searchOpenings('Sìcîlián')).first.name, 'Sicilian Defense');
      expect((await service.searchOpenings('--sIcIlIaN**__')).first.name, 'Sicilian Defense');
      expect((await service.searchOpenings('Sicilian Defence')).first.name, 'Sicilian Defense');
    });

    test('matches ECO codes', () async {
      final results = await container.read(openingServiceProvider).searchOpenings('D30');

      expect(results.any((opening) => opening.name == "Queen's Gambit Declined"), isTrue);
    });

    test('matches numbered SAN and UCI move prefixes', () async {
      final service = container.read(openingServiceProvider);

      expect((await service.searchOpenings('1. e4 e5 2. f4')).first.name, "King's Gambit");
      expect((await service.searchOpenings('1.e4 e5 2.f4')).first.name, "King's Gambit");
      expect((await service.searchOpenings('e4 e5 f4')).first.name, "King's Gambit");
      expect((await service.searchOpenings('e2e4 e7e5 f2f4')).first.name, "King's Gambit");
    });

    test('returns at most 32 results', () async {
      final results = await container.read(openingServiceProvider).searchOpenings('Nc6');

      expect(results, hasLength(32));
    });

    test('returns no results for empty, generic-only, and unknown queries', () async {
      final service = container.read(openingServiceProvider);

      expect(await service.searchOpenings('  '), isEmpty);
      expect(await service.searchOpenings('opening variation'), isEmpty);
      expect(await service.searchOpenings('zzqqx'), isEmpty);
    });
  });
}
