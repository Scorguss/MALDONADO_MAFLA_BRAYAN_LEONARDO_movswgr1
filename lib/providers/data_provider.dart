import 'package:flutter/material.dart';
import '../models/item.dart';
import '../repositories/data_repository.dart';
import '../repositories/sqlite_repository.dart';
import '../repositories/hive_repository.dart';

class DataProvider extends ChangeNotifier {
  late DataRepository _repository;
  late final SQLiteRepository _sqliteRepo;
  late final HiveRepository _hiveRepo;
  bool _initialized = false;
  
  List<Item> _items = [];
  bool _useSQLite = true;
  
  List<Item> get items => _items;
  bool get useSQLite => _useSQLite;
  String get repositoryName => _repository.name;

  DataProvider() {
    // Los repositorios se inicializan en initRepositories()
  }

  Future<void> initRepositories() async {
    if (_initialized) return;
    
    _sqliteRepo = SQLiteRepository();
    _hiveRepo = HiveRepository();
    
    // Inicializar Hive
    try {
      await _hiveRepo.init();
      print('[INFO] HiveRepository initialized');
    } catch (e) {
      print('[ERROR] Failed to initialize HiveRepository: $e');
    }
    
    _repository = _sqliteRepo;
    _initialized = true;
  }

  Future<void> toggleRepository() async {
    _useSQLite = !_useSQLite;
    
    if (_useSQLite) {
      _repository = _sqliteRepo;
      print('[INFO] SQLite active');
    } else {
      _repository = _hiveRepo;
      print('[INFO] Hive active');
    }
    
    await loadItems();
    notifyListeners();
  }

  Future<void> loadItems() async {
    try {
      _items = await _repository.getAll();
      notifyListeners();
    } catch (e) {
      print('[ERROR] Failed to load items: $e');
    }
  }

  Future<void> createItem(String titulo, String descripcion) async {
    try {
      final item = Item(
        titulo: titulo,
        descripcion: descripcion,
      );
      await _repository.create(item);
      await loadItems();
    } catch (e) {
      print('[ERROR] Failed to create item: $e');
    }
  }

  Future<void> updateItem(int id, String titulo, String descripcion) async {
    try {
      final item = Item(
        id: id,
        titulo: titulo,
        descripcion: descripcion,
      );
      await _repository.update(item);
      await loadItems();
    } catch (e) {
      print('[ERROR] Failed to update item: $e');
    }
  }

  Future<void> deleteItem(int id) async {
    try {
      await _repository.delete(id);
      await loadItems();
    } catch (e) {
      print('[ERROR] Failed to delete item: $e');
    }
  }
}
