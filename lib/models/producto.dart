/// Modelo de datos Producto
/// Este es el modelo que representa los datos en memoria.
/// 
/// En una aplicación real, estos datos vendrían de una base de datos o API.
/// Para este taller, usamos datos hardcoded en memoria.
library;

class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final String imagen; // URL o asset path
  bool activo; // Permite modificación
  final DateTime fecha;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.imagen,
    this.activo = true,
    required this.fecha,
  });

  /// Método para crear una copia con cambios específicos
  /// Esto es útil cuando actualizamos un producto
  Producto copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? imagen,
    bool? activo,
    DateTime? fecha,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      activo: activo ?? this.activo,
      fecha: fecha ?? this.fecha,
    );
  }
}
