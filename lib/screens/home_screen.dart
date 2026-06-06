import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/item.dart';
import '../providers/data_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;
  Item? _selectedItem;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController();
    _descripcionController = TextEditingController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider>().loadItems();
    });
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _tituloController.clear();
    _descripcionController.clear();
    _selectedItem = null;
  }

  void _handleAdd() {
    if (_tituloController.text.isEmpty || _descripcionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor rellena todos los campos')),
      );
      return;
    }

    context.read<DataProvider>().createItem(
      _tituloController.text,
      _descripcionController.text,
    );
    _clearForm();
  }

  void _handleUpdate() {
    if (_selectedItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un item para editar')),
      );
      return;
    }

    if (_tituloController.text.isEmpty || _descripcionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor rellena todos los campos')),
      );
      return;
    }

    context.read<DataProvider>().updateItem(
      _selectedItem!.id!,
      _tituloController.text,
      _descripcionController.text,
    );
    _clearForm();
  }

  void _handleDelete() {
    if (_selectedItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un item para eliminar')),
      );
      return;
    }

    context.read<DataProvider>().deleteItem(_selectedItem!.id!);
    _clearForm();
  }

  void _selectItem(Item item) {
    setState(() {
      _selectedItem = item;
      _tituloController.text = item.titulo;
      _descripcionController.text = item.descripcion;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Runtime Dual Persistence'),
        centerTitle: true,
        actions: [
          Consumer<DataProvider>(
            builder: (context, provider, _) => Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Row(
                  children: [
                    Text(
                      provider.useSQLite ? 'SQLite' : 'Hive',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: !provider.useSQLite,
                      onChanged: (_) => provider.toggleRepository(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, provider, _) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Chip(
                  label: Text('Origen: ${provider.repositoryName}'),
                  backgroundColor: provider.useSQLite ? Colors.blue[100] : Colors.purple[100],
                  avatar: Icon(
                    provider.useSQLite ? Icons.storage : Icons.hive,
                    color: provider.useSQLite ? Colors.blue : Colors.purple,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _tituloController,
                  decoration: InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descripcionController,
                  decoration: InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleAdd,
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleUpdate,
                        icon: const Icon(Icons.edit),
                        label: const Text('Update'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleDelete,
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  'Items (${provider.items.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                provider.items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text(
                            'No hay items',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.items.length,
                        itemBuilder: (context, index) {
                          final item = provider.items[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              title: Text(item.titulo),
                              subtitle: Text(item.descripcion),
                              trailing: Text('ID: ${item.id}'),
                              onTap: () => _selectItem(item),
                              selected: _selectedItem?.id == item.id,
                              selectedTileColor: Colors.blue[50],
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
