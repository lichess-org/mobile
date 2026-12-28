import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('App database v6', () {
    test('game table has composite index covering history paging', () async {
      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);

      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'game'",
      );
      expect(indexes.map((row) => row['name']), contains('idx_game_user_lastModified'));

      final plan = await db.rawQuery(
        'EXPLAIN QUERY PLAN SELECT * FROM game WHERE userId = ? ORDER BY lastModified DESC LIMIT 20',
        ['**anonymous**'],
      );
      final detail = plan.map((row) => row['detail']! as String).join(' ');
      expect(detail, contains('idx_game_user_lastModified'));
      expect(detail, isNot(contains('SCAN')));
    });
  });

  group('App database v8', () {
    test('an upgrade from v7 adds the practice progress table and keeps learn progress', () async {
      final dir = await Directory.systemTemp.createTemp('db_upgrade');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/app.db';

      final v7 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 7,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE learn_progress(stageKey TEXT NOT NULL, levelId INTEGER NOT NULL, '
              'score INTEGER NOT NULL, lastModified TEXT NOT NULL, syncedAt TEXT, '
              'PRIMARY KEY (stageKey, levelId))',
            );
            await db.execute(
              'CREATE TABLE http_log(id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'httpLogId TEXT NOT NULL UNIQUE, requestDateTime TEXT NOT NULL, '
              'requestMethod TEXT NOT NULL, requestUrl TEXT NOT NULL, responseCode INTEGER, '
              'responseDateTime TEXT, lastModified TEXT NOT NULL, errorMessage TEXT)',
            );
            await db.insert('learn_progress', {
              'stageKey': 'rook',
              'levelId': 1,
              'score': 500,
              'lastModified': DateTime.now().toIso8601String(),
            });
          },
        ),
      );
      await v7.close();

      final db = await openAppDatabase(databaseFactoryFfi, path);
      addTearDown(db.close);

      expect(await db.getVersion(), 10);
      expect(await db.query('learn_progress'), hasLength(1));
      await db.insert('practice_progress', {
        'chapterId': 'dW7KIuoY',
        'nbMoves': 3,
        'lastModified': DateTime.now().toIso8601String(),
      });
      expect(await db.query('practice_progress'), hasLength(1));
    });
  });

  group('App database v9', () {
    test(
      'an upgrade from v8 adds the cache and size columns to the http log and keeps entries',
      () async {
        final dir = await Directory.systemTemp.createTemp('db_upgrade');
        addTearDown(() => dir.delete(recursive: true));
        final path = '${dir.path}/app.db';

        final v8 = await databaseFactoryFfi.openDatabase(
          path,
          options: OpenDatabaseOptions(
            version: 8,
            onCreate: (db, version) async {
              await db.execute(
                'CREATE TABLE http_log(id INTEGER PRIMARY KEY AUTOINCREMENT, '
                'httpLogId TEXT NOT NULL UNIQUE, requestDateTime TEXT NOT NULL, '
                'requestMethod TEXT NOT NULL, requestUrl TEXT NOT NULL, responseCode INTEGER, '
                'responseDateTime TEXT, lastModified TEXT NOT NULL, errorMessage TEXT)',
              );
              await db.insert('http_log', {
                'httpLogId': '1',
                'requestDateTime': DateTime.now().toIso8601String(),
                'requestMethod': 'GET',
                'requestUrl': 'https://lichess.org/api/account',
                'lastModified': DateTime.now().toIso8601String(),
              });
            },
          ),
        );
        await v8.close();

        final db = await openAppDatabase(databaseFactoryFfi, path);
        addTearDown(db.close);

        expect(await db.getVersion(), 10);
        final rows = await db.query('http_log');
        expect(rows, hasLength(1));
        expect(rows.single, containsPair('cache', null));
        expect(rows.single, containsPair('responseSize', null));
      },
    );
  });

  group('App database v10', () {
    test('an upgrade from v9 adds the tutor tables and keeps http log entries', () async {
      final dir = await Directory.systemTemp.createTemp('db_upgrade');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/app.db';

      final v9 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 9,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE http_log(id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'httpLogId TEXT NOT NULL UNIQUE, requestDateTime TEXT NOT NULL, '
              'requestMethod TEXT NOT NULL, requestUrl TEXT NOT NULL, responseCode INTEGER, '
              'responseDateTime TEXT, lastModified TEXT NOT NULL, errorMessage TEXT, '
              'cache TEXT, responseSize INTEGER)',
            );
            await db.insert('http_log', {
              'httpLogId': '1',
              'requestDateTime': DateTime.now().toIso8601String(),
              'requestMethod': 'GET',
              'requestUrl': 'https://lichess.org/api/account',
              'lastModified': DateTime.now().toIso8601String(),
            });
          },
        ),
      );
      await v9.close();

      final db = await openAppDatabase(databaseFactoryFfi, path);
      addTearDown(db.close);

      expect(await db.getVersion(), 10);
      expect(await db.query('http_log'), hasLength(1));

      final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'");
      expect(
        tables.map((row) => row['name']),
        containsAll(['tutor_game_digest', 'tutor_snapshot', 'tutor_mistake_progress']),
      );

      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'tutor_game_digest'",
      );
      expect(indexes.map((row) => row['name']), contains('idx_tutor_game_digest_user_created'));
    });
  });
}
