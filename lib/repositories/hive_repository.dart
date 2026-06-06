import 'package:hive_flutter/hive_flutter.dart';
import '../models/item.dart';
import 'data_repository.dart';

class HiveRepository implements DataRepository {
  static const String boxName = 'items_box';
  late Box _box;

  @override
  String get name => 'Hive';

  Map<String, dynamic> _asStringKeyMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    throw FormatException('Valor Hive inválido: ${raw.runtimeType}');
  }

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox(boxName);
    } else {
      _box = Hive.box(boxName);
    }
  }

  @override
  Future<void> create(Item item) async {
    try {
      final key = DateTime.now().millisecondsSinceEpoch.toString();
      final map = item.toMap();
      map['id'] = int.tryParse(key) ?? 0;
      await _box.put(key, Map<String, dynamic>.from(map));
      print('[INFO] Item created in Hive');
    } catch (e) {
      print('[ERROR] Create failed in Hive: $e');
      rethrow;
    }
  }

  @override
  Future<List<Item>> getAll() async {
    try {
      return _box.values
          .map((raw) => Item.fromMap(_asStringKeyMap(raw)))
          .toList();
    } catch (e) {
      print('[ERROR] Get all failed in Hive: $e');
      rethrow;
    }
  }

  @override
  Future<void> update(Item item) async {
    try {
      final key = item.id.toString();
      await _box.put(key, Map<String, dynamic>.from(item.toMap()));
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
