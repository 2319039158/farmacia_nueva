class Producto {
  String id;
  String nombre;
  double precio;
  int stock;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
  });

  // Convertir a Mapa para subirlo a la base de datos
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
    };
  }

  // Crear un Producto desde la base de datos
  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'].toString(),
      nombre: map['nombre'] ?? '',
      precio: double.tryParse(map['precio'].toString()) ?? 0.0,
      stock: int.tryParse(map['stock'].toString()) ?? 0,
    );
  }
}