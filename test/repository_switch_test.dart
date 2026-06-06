import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taller3/models/item.dart';
import 'package:taller3/repositories/hive_repository.dart';
import 'package:taller3/repositories/sqlite_repository.dart';

void main() {
  group('Runtime Dual Persistence Tests', () {
    late SQLiteRepository sqliteRepository;
    late HiveRepository hiveRepository;
    late Directory hiveTestDir;
    var initialized = false;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;

      hiveTestDir = Directory.systemTemp.createTempSync('hive_test_');
      Hive.init(hiveTestDir.path);

      sqliteRepository = SQLiteRepository();
      hiveRepository = HiveRepository();
      await hiveRepository.init();
      await hiveRepository.clear();
      await sqliteRepository.deleteDatabase();
      initialized = true;
    });

    tearDownAll(() async {
      if (!initialized) return;
      await hiveRepository.clear();
      await sqliteRepository.deleteDatabase();
      await Hive.close();
      if (hiveTestDir.existsSync()) {
        hiveTestDir.deleteSync(recursive: true);
      }
    });

    test('A) Independent storage: SQLite and Hive maintain separate data', () async {
      final sqliteItem = Item(
        titulo: 'Nota SQL',
        descripcion: 'Item desde SQLite',
      );

      final hiveItem = Item(
        titulo: 'Nota Hive',
        descripcion: 'Item desde Hive',
      );

      await sqliteRepository.create(sqliteItem);
      await hiveRepository.create(hiveItem);

      final sqliteItems = await sqliteRepository.getAll();
      final hiveItems = await hiveRepository.getAll();

      expect(sqliteItems.length, equals(1));
      expect(hiveItems.length, equals(1));
      expect(sqliteItems[0].titulo, equals('Nota SQL'));
      expect(hiveItems[0].titulo, equals('Nota Hive'));

      expect(sqliteItems[0].titulo, isNot(equals(hiveItems[0].titulo)));
    });

    test('B) Repository switching: Active repository changes correctly', () async {
      await hiveRepository.clear();
      await sqliteRepository.deleteDatabase();

      final item1 = Item(
        titulo: 'Item 1',
        descripcion: 'Para SQLite',
      );

      final item2 = Item(
        titulo: 'Item 2',
        descripcion: 'Para Hive',
      );

      await sqliteRepository.create(item1);
      var sqliteItems = await sqliteRepository.getAll();
      expect(sqliteItems.length, equals(1));

      await hiveRepository.create(item2);
      var hiveItems = await hiveRepository.getAll();
      expect(hiveItems.length, equals(1));

      sqliteItems = await sqliteRepository.getAll();
      hiveItems = await hiveRepository.getAll();

      expect(sqliteItems.length, equals(1));
      expect(hiveItems.length, equals(1));
      expect(sqliteItems[0].titulo, equals('Item 1'));
      expect(hiveItems[0].titulo, equals('Item 2'));
    });

    test('Repository names are correct', () {
      expect(sqliteRepository.name, equals('SQLite'));
      expect(hiveRepository.name, equals('Hive'));
    });

    test('CRUD operations work in SQLiteRepository', () async {
      await sqliteRepository.deleteDatabase();

      final item = Item(titulo: 'Test', descripcion: 'Test Description');
      await sqliteRepository.create(item);

      var items = await sqliteRepository.getAll();
      expect(items.length, equals(1));
      expect(items[0].titulo, equals('Test'));

      final updatedItem = items[0].copyWith(titulo: 'Updated');
      await sqliteRepository.update(updatedItem);

      items = await sqliteRepository.getAll();
      expect(items[0].titulo, equals('Updated'));

      await sqliteRepository.delete(items[0].id!);
      items = await sqliteRepository.getAll();
      expect(items.length, equals(0));
    });

    test('CRUD operations work in HiveRepository', () async {
      await hiveRepository.clear();

      final item = Item(titulo: 'Hive Test', descripcion: 'Hive Description');
      await hiveRepository.create(item);

      var items = await hiveRepository.getAll();
      expect(items.length, equals(1));
      expect(items[0].titulo, equals('Hive Test'));

      final updatedItem = items[0].copyWith(titulo: 'Hive Updated');
      await hiveRepository.update(updatedItem);

      items = await hiveRepository.getAll();
      expect(items[0].titulo, equals('Hive Updated'));

      await hiveRepository.delete(items[0].id!);
      items = await hiveRepository.getAll();
      expect(items.length, equals(0));
    });
  });
}
