import '../models/storage_compartment.dart';

abstract class SecretStorageRepository {
  StorageCompartment get compartment;

  Future<void> save(String key, String value);

  Future<String?> retrieve(String key);
}
