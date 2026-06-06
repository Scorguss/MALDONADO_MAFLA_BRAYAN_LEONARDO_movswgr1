import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/storage_compartment.dart';
import 'secret_storage_repository.dart';

class EncryptedStorageRepository implements SecretStorageRepository {
  static const String _prefix = 'enc_secret_';

  final FlutterSecureStorage _secureStorage;

  EncryptedStorageRepository({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  @override
  StorageCompartment get compartment => StorageCompartment.encrypted;

  @override
  Future<void> save(String key, String value) async {
    await _secureStorage.write(key: '$_prefix$key', value: value);
  }

  @override
  Future<String?> retrieve(String key) async {
    return _secureStorage.read(key: '$_prefix$key');
  }
}
