import '../models/item.dart';

abstract class DataRepository {
  Future<void> create(Item item);
  Future<List<Item>> getAll();
  Future<void> update(Item item);
  Future<void> delete(int id);
  String get name;
}
