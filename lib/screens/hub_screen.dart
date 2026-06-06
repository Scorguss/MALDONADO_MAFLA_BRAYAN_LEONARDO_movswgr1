import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'post_screen.dart';
import 'secret_storage_screen.dart';

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MVP Flutter — Arquitectura Modular'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Módulos del proyecto',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Selecciona un módulo para explorar persistencia dual, '
            'conectividad REST o almacenamiento seguro nativo.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _ModuleCard(
            icon: Icons.storage,
            color: Colors.blue,
            title: 'Dual Persistence (SQLite / Hive)',
            description:
                'CRUD en tiempo de ejecución con conmutación entre SQLite y Hive.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _ModuleCard(
            icon: Icons.cloud_sync,
            color: Colors.teal,
            title: 'Conectividad REST (JSONPlaceholder)',
            description:
                'GET y PUT asíncronos con estados de carga y bloqueo de UI.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PostScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _ModuleCard(
            icon: Icons.security,
            color: Colors.deepPurple,
            title: 'Almacenamiento Seguro Nativo',
            description:
                'Plano, Reactivo (DataStore) y Encriptado (Secure Storage).',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SecretStorageScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(description,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade600),
            ],
          ),
        ),
      ),
    );
  }
}
