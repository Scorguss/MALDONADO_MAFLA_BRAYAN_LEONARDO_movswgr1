import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import '../models/item.dart';
import 'data_repository.dart';

class SQLiteRepository implements DataRepository {
  static Database? _database;
  static const String tableName = 'items';

  @override
  String get name => 'SQLite';

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize sqflite FFI for desktop platforms
    if (!Platform.isAndroid && !Platform.isIOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'runtime_dual_persistence.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            descripcion TEXT NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<void> create(Item item) async {
    try {
      final db = await database;
      await db.insert(
        tableName,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('[INFO] Item created in SQLite');
    } catch (e) {
      print('[ERROR] Create failed in SQLite: $e');
      rethrow;
    }
  }

  @override
  Future<List<Item>> getAll() async {
    try {
      final db = await database;
      final maps = await db.query(tableName);
      return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
    } catch (e) {
      print('[ERROR] Get all failed in SQLite: $e');
      rethrow;
    }
  }

  @override
  Future<void> update(Item item) async {
    try {
      final db = await database;
      await db.update(
        tableName,
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
      print('[INFO] Item updated in SQLite');
    } catch (e) {
      print('[ERROR] Update failed in SQLite: $e');
      rethrow;
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      final db = await database;
      await db.delete(
        tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
      print('[INFO] Item deleted in SQLite');
    } catch (e) {
      print('[ERROR] Delete failed in SQLite: $e');
      rethrow;
    }
  }

  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'runtime_dual_persistence.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
