import 'package:shared_preferences/shared_preferences.dart';

import '../models/storage_compartment.dart';
import 'secret_storage_repository.dart';

class PlainStorageRepository implements SecretStorageRepository {
  static const String _prefix = 'plain_secret_';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  @override
  StorageCompartment get compartment => StorageCompartment.plain;

  @override
  Future<void> save(String key, String value) async {
    final prefs = await _preferences;
    await prefs.setString('$_prefix$key', value);
  }

  @override
  Future<String?> retrieve(String key) async {
    final prefs = await _preferences;
    return prefs.getString('$_prefix$key');
  }
}
