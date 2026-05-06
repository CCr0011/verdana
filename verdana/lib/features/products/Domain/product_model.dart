class Producto {
  final String id;
  final String nombre;
  final double precioKilo;
  final double precioLibra;
  final double precioUnidad;

  Producto({
    required this.id,
    required this.nombre,
    required this.precioKilo,
    required this.precioLibra,
    required this.precioUnidad,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      nombre: json['nombre'],
      precioKilo: json['precio_kilo'] != null
          ? (json['precio_kilo'] as num).toDouble()
          : 0.0,
      precioLibra: json['precio_libra'] != null
          ? (json['precio_libra'] as num).toDouble()
          : 0.0,
      precioUnidad: json['precio_unidad'] != null
          ? (json['precio_unidad'] as num).toDouble()
          : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'precio_kilo': precioKilo,
      'precio_libra': precioLibra,
      'precio_unidad': precioUnidad,
    };
  }
}
