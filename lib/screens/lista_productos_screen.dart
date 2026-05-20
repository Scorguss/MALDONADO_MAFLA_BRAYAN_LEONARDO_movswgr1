/// Pantalla de Listado de Productos
/// 
/// EXPLICACIÓN DEL RENDERIZADO FLUTTER:
/// ====================================
/// 
/// Esta pantalla demuestra cómo Flutter renderiza un listado sin usar RecyclerView de Android:
/// 
/// ListView.builder NO es un RecyclerView
/// - RecyclerView es un componente Android que maneja reciclaje de vistas
/// - ListView.builder es un widget Flutter que se renderiza por Skia
/// 
/// El flujo es:
/// 1. Flutter ejecuta build()
/// 2. Se crea un widget tree
/// 3. Flutter Engine dibuja cada widget usando Skia Canvas
/// 4. El resultado se renderiza en FlutterView (un único componente Android)
/// 
/// En el Layout Inspector de Android Studio verás:
/// ├── FlutterView
/// │   ├── [Todo el contenido del listado dibujado por Skia]
/// │   └── [Sin RecyclerView, sin ViewGroup nativo]

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto_service.dart';
import '../widgets/producto_card.dart';
import 'formulario_producto_screen.dart';

class ListaProductosScreen extends StatefulWidget {
  const ListaProductosScreen({Key? key}) : super(key: key);

  @override
  State<ListaProductosScreen> createState() => _ListaProductosScreenState();
}

class _ListaProductosScreenState extends State<ListaProductosScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos Flutter'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ProductoService>(
        builder: (context, productoService, _) {
          final productos = productoService.productos;

          if (productos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay productos',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Toca el + para crear uno',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          /// ListView.builder renderiza los productos dinámicamente
          /// Flutter solo renderiza los items visibles en la pantalla
          /// (virtual scrolling), lo que es eficiente como RecyclerView
          return ListView.builder(
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final producto = productos[index];

              return ProductoCard(
                producto: producto,
                /// Al tocar la tarjeta, se abre el formulario de edición
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => FormularioProductoScreen(
                        producto: producto,
                      ),
                    ),
                  );
                },
                /// Al hacer long press, se muestra diálogo de confirmación de eliminación
                onLongPress: () {
                  _mostrarDialogoEliminacion(context, producto);
                },
              );
            },
          );
        },
      ),
      /// FloatingActionButton para crear nuevo producto
      /// Demuestra un widget renderizado por Flutter, no un Android FloatingActionButton
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const FormularioProductoScreen(),
            ),
          );
        },
        tooltip: 'Crear producto',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Diálogo de confirmación antes de eliminar
  /// Este es un AlertDialog de Flutter, renderizado por Skia, no por Android
  void _mostrarDialogoEliminacion(BuildContext context, dynamic producto) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar producto'),
          content: Text('¿Eliminar "${producto.nombre}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                // Elimina el producto
                Provider.of<ProductoService>(context, listen: false)
                    .eliminarProducto(producto.id);

                Navigator.pop(context);

                // Muestra feedback - SnackBar (Flutter, no Android)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${producto.nombre} eliminado'),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }
}
