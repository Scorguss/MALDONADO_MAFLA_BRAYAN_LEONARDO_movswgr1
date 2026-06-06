import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/storage_compartment.dart';
import '../providers/secret_provider.dart';

class SecretStorageScreen extends StatefulWidget {
  const SecretStorageScreen({super.key});

  @override
  State<SecretStorageScreen> createState() => _SecretStorageScreenState();
}

class _SecretStorageScreenState extends State<SecretStorageScreen> {
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _handleSave(SecretProvider provider) async {
    await provider.saveSecret(_keyController.text, _valueController.text);
    if (!mounted) return;
    if (!provider.isError) {
      _valueController.clear();
    }
  }

  Future<void> _handleRecover(SecretProvider provider) async {
    provider.clearReveal();
    await provider.recoverSecret(_keyController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Almacenamiento Seguro'),
        centerTitle: true,
      ),
      body: Consumer<SecretProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gestión de Secretos',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Los secretos no se listan. Debes conocer la llave '
                          'para recuperar un valor.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Compartimento de persistencia',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: StorageCompartment.values.map((compartment) {
                    final selected =
                        provider.selectedCompartment == compartment;
                    return FilterChip(
                      label: Text(compartment.label),
                      selected: selected,
                      onSelected: isLoading
                          ? null
                          : (_) => provider.selectCompartment(compartment),
                    );
                  }).toList(),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    provider.selectedCompartment.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _keyController,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    labelText: 'Llave (Key)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.vpn_key),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _valueController,
                  enabled: !isLoading,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Valor (Secreto)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),
                const SizedBox(height: 16),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isLoading
                            ? null
                            : () => _handleSave(provider),
                        icon: const Icon(Icons.save),
                        label: const Text('Guardar'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isLoading
                            ? null
                            : () => _handleRecover(provider),
                        icon: const Icon(Icons.search),
                        label: const Text('Recuperar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (provider.statusMessage != null)
                  Card(
                    color: provider.isError
                        ? Colors.orange.shade50
                        : Colors.green.shade50,
                    child: ListTile(
                      leading: Icon(
                        provider.isError
                            ? Icons.info_outline
                            : Icons.check_circle_outline,
                        color: provider.isError
                            ? Colors.orange.shade800
                            : Colors.green.shade800,
                      ),
                      title: Text(provider.statusMessage!),
                    ),
                  ),
                if (provider.revealedSecret != null) ...[
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Secreto recuperado',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          SelectableText(
                            provider.revealedSecret!,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
