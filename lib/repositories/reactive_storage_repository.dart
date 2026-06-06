import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/storage_compartment.dart';
import 'secret_storage_repository.dart';

class ReactiveStorageRepository implements SecretStorageRepository {
  static const String _storageKey = 'reactive_secrets_vault';

  SharedPreferences? _prefs;
  final StreamController<Map<String, String>> _changesController =
      StreamController<Map<String, String>>.broadcast();

  Map<String, String> _cache = {};
  bool _initialized = false;

  Stream<Map<String, String>> get changes => _changesController.stream;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _cache = decoded.map((k, v) => MapEntry(k, v as String));
    }
    _initialized = true;
  }

  Future<SharedPreferences> get _preferences async {
    await init();
    return _prefs!;
  }

  @override
  StorageCompartment get compartment => StorageCompartment.reactive;

  @override
  Future<void> save(String key, String value) async {
    await Future<void>.delayed(Duration.zero);
    _cache[key] = value;
    _changesController.add(Map.unmodifiable(_cache));

    final prefs = await _preferences;
    await Future<void>(() async {
      await prefs.setString(_storageKey, jsonEncode(_cache));
    });
  }

  @override
  Future<String?> retrieve(String key) async {
    await init();
    await Future<void>.delayed(Duration.zero);
    return _cache[key];
  }

  void dispose() {
    _changesController.close();
  }
}
