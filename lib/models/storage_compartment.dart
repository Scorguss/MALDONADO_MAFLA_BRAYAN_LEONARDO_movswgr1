enum StorageCompartment {
  plain('Plano (SharedPreferences)', 'Configuraciones básicas sin encriptación'),
  reactive('Reactivo (DataStore simulado)', 'Persistencia asíncrona con flujos reactivos'),
  encrypted('Encriptado (Secure Storage)', 'Cifrado AES nativo en disco');

  final String label;
  final String description;

  const StorageCompartment(this.label, this.description);
}
