import 'package:flutter/material.dart';

import '../models/storage_compartment.dart';
import '../repositories/encrypted_storage_repository.dart';
import '../repositories/plain_storage_repository.dart';
import '../repositories/reactive_storage_repository.dart';
import '../repositories/secret_storage_repository.dart';

class SecretProvider extends ChangeNotifier {
  final PlainStorageRepository _plainRepo = PlainStorageRepository();
  final ReactiveStorageRepository _reactiveRepo = ReactiveStorageRepository();
  final EncryptedStorageRepository _encryptedRepo = EncryptedStorageRepository();

  StorageCompartment _selectedCompartment = StorageCompartment.plain;
  bool _isLoading = false;
  String? _revealedSecret;
  String? _statusMessage;
  bool _isError = false;

  StorageCompartment get selectedCompartment => _selectedCompartment;
  bool get isLoading => _isLoading;
  String? get revealedSecret => _revealedSecret;
  String? get statusMessage => _statusMessage;
  bool get isError => _isError;

  Future<void> init() async {
    await _reactiveRepo.init();
  }

  void selectCompartment(StorageCompartment compartment) {
    _selectedCompartment = compartment;
    _clearReveal();
    notifyListeners();
  }

  Future<void> saveSecret(String key, String value) async {
    if (key.trim().isEmpty || value.trim().isEmpty) {
      _setStatus('Ingresa una llave y un valor válidos', isError: true);
      return;
    }

    _setLoading(true);
    _clearReveal();

    try {
      await _repository.save(key.trim(), value);
      _setStatus(
        'Secreto guardado en ${_selectedCompartment.label}',
        isError: false,
      );
    } catch (e) {
      _setStatus('Error al guardar: $e', isError: true);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> recoverSecret(String key) async {
    if (key.trim().isEmpty) {
      _setStatus('Ingresa la llave para recuperar el secreto', isError: true);
      return;
    }

    _setLoading(true);
    _revealedSecret = null;

    try {
      final value = await _repository.retrieve(key.trim());
      if (value != null) {
        _revealedSecret = value;
        _setStatus('Secreto recuperado correctamente', isError: false);
      } else {
        _setStatus('El secreto solicitado no existe', isError: true);
      }
    } catch (e) {
      _setStatus('Error al recuperar: $e', isError: true);
    } finally {
      _setLoading(false);
    }
  }

  void clearReveal() {
    _clearReveal();
    notifyListeners();
  }

  SecretStorageRepository get _repository {
    switch (_selectedCompartment) {
      case StorageCompartment.plain:
        return _plainRepo;
      case StorageCompartment.reactive:
        return _reactiveRepo;
      case StorageCompartment.encrypted:
        return _encryptedRepo;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setStatus(String message, {required bool isError}) {
    _statusMessage = message;
    _isError = isError;
    notifyListeners();
  }

  void _clearReveal() {
    _revealedSecret = null;
    _statusMessage = null;
    _isError = false;
  }

  @override
  void dispose() {
    _reactiveRepo.dispose();
    super.dispose();
  }
}
