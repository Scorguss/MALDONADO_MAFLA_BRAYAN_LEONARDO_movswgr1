import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/post.dart';
import '../providers/post_provider.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final TextEditingController _idController = TextEditingController(text: '1');
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  int? _parseId() {
    final parsed = int.tryParse(_idController.text.trim());
    if (parsed == null || parsed < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un ID numérico válido')),
      );
      return null;
    }
    return parsed;
  }

  void _syncFieldsFromPost(Post? post) {
    if (post == null) return;
    _titleController.text = post.title;
    _bodyController.text = post.body;
  }

  Future<void> _handleFetch(PostProvider provider) async {
    final id = _parseId();
    if (id == null) return;
    await provider.fetchPost(id);
    if (!mounted) return;
    _syncFieldsFromPost(provider.post);
  }

  Future<void> _handleUpdate(PostProvider provider) async {
    final id = _parseId();
    if (id == null) return;

    if (_titleController.text.trim().isEmpty ||
        _bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Título y cuerpo no pueden estar vacíos')),
      );
      return;
    }

    final post = Post(
      id: id,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
    );
    await provider.updatePost(post);
    if (!mounted) return;
    _syncFieldsFromPost(provider.post);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REST API — JSONPlaceholder'),
        centerTitle: true,
      ),
      body: Consumer<PostProvider>(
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
                          'Conectividad Asíncrona REST',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'GET /posts/{id} · PUT /posts/{id}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _idController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'ID del Post',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.tag),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleController,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bodyController,
                  enabled: !isLoading,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Cuerpo',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.notes),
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
                        onPressed: isLoading ? null : () => _handleFetch(provider),
                        icon: const Icon(Icons.download),
                        label: const Text('Obtener (GET)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : () => _handleUpdate(provider),
                        icon: const Icon(Icons.upload),
                        label: const Text('Actualizar (PUT)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (provider.errorMessage != null)
                  Card(
                    color: Colors.red.shade50,
                    child: ListTile(
                      leading: Icon(Icons.error_outline, color: Colors.red.shade700),
                      title: Text(
                        provider.errorMessage!,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                    ),
                  ),
                if (provider.successMessage != null)
                  Card(
                    color: Colors.green.shade50,
                    child: ListTile(
                      leading: Icon(Icons.check_circle_outline,
                          color: Colors.green.shade700),
                      title: Text(
                        provider.successMessage!,
                        style: TextStyle(color: Colors.green.shade900),
                      ),
                    ),
                  ),
                if (provider.post != null) ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'Estado visual del Post',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ID: ${provider.post!.id}',
                              style: Theme.of(context).textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Text(provider.post!.title,
                              style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 8),
                          Text(provider.post!.body),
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
