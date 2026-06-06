import 'package:hive_flutter/hive_flutter.dart';
import '../models/item.dart';
import 'data_repository.dart';

class HiveRepository implements DataRepository {
  static const String boxName = 'items_box';
  late Box<Map<String, dynamic>> _box;

  @override
  String get name => 'Hive';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map<String, dynamic>>(boxName);
    } else {
      _box = Hive.box<Map<String, dynamic>>(boxName);
    }
  }

  @override
  Future<void> create(Item item) async {
    try {
      final key = DateTime.now().millisecondsSinceEpoch.toString();
      final map = item.toMap();
      map['id'] = int.tryParse(key) ?? 0;
      await _box.put(key, map);
      print('[INFO] Item created in Hive');
    } catch (e) {
      print('[ERROR] Create failed in Hive: $e');
      rethrow;
    }
  }

  @override
  Future<List<Item>> getAll() async {
    try {
      final items = _box.values
          .map((map) => Item.fromMap(Map<String, dynamic>.from(map)))
          .toList();
      return items;
    } catch (e) {
      print('[ERROR] Get all failed in Hive: $e');
      rethrow;
    }
  }

  @override
  Future<void> update(Item item) async {
    try {
      final key = item.id.toString();
      final map = item.toMap();
      await _box.put(key, map);
      print('[INFO] Item updated in Hive');
    } catch (e) {
      print('[ERROR] Update failed in Hive: $e');
      rethrow;
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      final key = id.toString();
      await _box.delete(key);
      print('[INFO] Item deleted in Hive');
    } catch (e) {
      print('[ERROR] Delete failed in Hive: $e');
      rethrow;
    }
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
