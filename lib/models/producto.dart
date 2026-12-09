class Producto {
  final String? id;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;
  final String descripcion;
  final DateTime? createdAt;

  const Producto({
    this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
    this.descripcion = '',
    this.createdAt,
  });

  factory Producto.fromMap(Map<String, dynamic> map) => Producto(
        id: map['id'] as String,
        nombre: map['nombre'] as String,
        categoria: map['categoria'] as String,
        precio: (map['precio'] as num).toDouble(),
        stock: (map['stock'] as num).toInt(),
        descripcion: (map['descripcion'] as String?) ?? '',
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
      );

  /// Solo los campos que se envían al crear o actualizar.
  Map<String, dynamic> toMap() => {
        'nombre': nombre.trim(),
        'categoria': categoria.trim(),
        'precio': precio,
        'stock': stock,
        'descripcion': descripcion.trim(),
      };
}
