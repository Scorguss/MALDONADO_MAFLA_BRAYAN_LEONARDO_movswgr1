class Item {
  final int? id;
  final String titulo;
  final String descripcion;

  Item({
    this.id,
    required this.titulo,
    required this.descripcion,
  });

  Item copyWith({
    int? id,
    String? titulo,
    String? descripcion,
  }) {
    return Item(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');

    return Item(
      id: id,
      titulo: map['titulo']?.toString() ?? '',
      descripcion: map['descripcion']?.toString() ?? '',
    );
  }

  @override
  String toString() => 'Item(id: $id, titulo: $titulo, descripcion: $descripcion)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          titulo == other.titulo &&
          descripcion == other.descripcion;

  @override
  int get hashCode => id.hashCode ^ titulo.hashCode ^ descripcion.hashCode;
}
