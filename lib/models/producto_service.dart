/// Servicio de Gestión de Productos
/// 
/// Este archivo gestiona el estado global de los productos en memoria.
/// Sin librerías externas como Provider, Riverpod o Bloc.
/// 
/// Para propósitos educativos, usamos un patrón simple de notificadores.
/// En producción, usarían Provider, Riverpod o BLoC Pattern.
library;

import 'package:flutter/foundation.dart';
import 'producto.dart';

class ProductoService extends ChangeNotifier {
  // Lista de productos en memoria
  late List<Producto> _productos;

  ProductoService() {
    _inicializarDatos();
  }

  /// Inicializa los datos hardcoded
  /// Esto simula datos que vendrían de una API o base de datos
  void _inicializarDatos() {
    _productos = [
      Producto(
        id: '1',
        nombre: 'Smartphone Flutter',
        descripcion: 'Dispositivo renderizado completamente con Skia',
        imagen: 'https://picsum.photos/seed/smartphone/400/300',
        activo: true,
        fecha: DateTime(2024, 1, 15),
      ),
      Producto(
        id: '2',
        nombre: 'Laptop Desarrollo',
        descripcion: 'Máquina para desarrollo de apps con Flutter',
        imagen: 'https://picsum.photos/seed/laptop/400/300',
        activo: true,
        fecha: DateTime(2024, 2, 10),
      ),
      Producto(
        id: '3',
        nombre: 'Tablet Educativa',
        descripcion: 'Tablet para aprender arquitectura móvil',
        imagen: 'https://picsum.photos/seed/tablet/400/300',
        activo: true,
        fecha: DateTime(2024, 3, 5),
      ),
      Producto(
        id: '4',
        nombre: 'Smartwatch',
        descripcion: 'Reloj inteligente con interfaz Flutter',
        imagen: 'https://picsum.photos/seed/smartwatch/400/300',
        activo: false,
        fecha: DateTime(2024, 3, 20),
      ),
    ];
  }

  /// Obtiene todos los productos
  List<Producto> get productos => List.unmodifiable(_productos);

  /// Obtiene un producto por ID
  Producto? obtenerPorId(String id) {
    try {
      return _productos.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Crea un nuevo producto
  /// El ID se genera automáticamente
  void crearProducto({
    required String nombre,
    required String descripcion,
    required String imagen,
    required bool activo,
    required DateTime fecha,
  }) {
    final nuevoId = (int.parse(_productos.last.id) + 1).toString();
    
    final nuevoProducto = Producto(
      id: nuevoId,
      nombre: nombre,
      descripcion: descripcion,
      imagen: imagen,
      activo: activo,
      fecha: fecha,
    );

    _productos.add(nuevoProducto);
    notifyListeners(); // Notifica a los widgets que escuchan cambios
  }

  /// Actualiza un producto existente
  void actualizarProducto({
    required String id,
    required String nombre,
    required String descripcion,
    required String imagen,
    required bool activo,
    required DateTime fecha,
  }) {
    final indice = _productos.indexWhere((p) => p.id == id);
    
    if (indice != -1) {
      _productos[indice] = Producto(
        id: id,
        nombre: nombre,
        descripcion: descripcion,
        imagen: imagen,
        activo: activo,
        fecha: fecha,
      );
      notifyListeners();
    }
  }

  /// Elimina un producto por ID
  void eliminarProducto(String id) {
    _productos.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
