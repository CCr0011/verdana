class Pedido {
  final String id;
  final String nombreCliente;
  final double total;
  final String estado;
  final String? userId;
  final bool synced;
  final DateTime? createdAt;

  Pedido({
    required this.id,
    required this.nombreCliente,
    required this.total,
    required this.estado,
    this.userId,
    this.synced = false,
    this.createdAt,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      nombreCliente: json['nombre_cliente'],
      total: json['total'] != null ? (json['total'] as num).toDouble() : 0.0,
      estado: json['estado'] ?? 'pendiente',
      userId: json['user_id'] as String?,
      synced: json['synced'] == null
          ? false
          : (json['synced'] is bool
                ? json['synced'] as bool
                : json['synced'].toString().toLowerCase() == 'true'),
      createdAt: json['created_at'] == null
          ? null
          : (json['created_at'] is DateTime
                ? json['created_at'] as DateTime
                : DateTime.parse(json['created_at'].toString())),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre_cliente': nombreCliente,
      'total': total,
      'estado': estado,
      if (userId != null) 'user_id': userId,
      'synced': synced,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}

// ================= ITEM =================

class PedidoItem {
  final String? id;
  final String? pedidoId;
  final String productoId;
  final String nombreProducto;
  final String unidad;
  final double cantidad;
  final double precioUnitario;

  PedidoItem({
    this.id,
    this.pedidoId,
    required this.productoId,
    required this.nombreProducto,
    required this.unidad,
    required this.cantidad,
    required this.precioUnitario,
  });

  double get total => cantidad * precioUnitario;

  factory PedidoItem.fromJson(Map<String, dynamic> json) {
    return PedidoItem(
      id: json['id'] as String?,
      pedidoId: json['pedido_id'] as String?,
      productoId: json['producto_id'],
      nombreProducto: json['nombre_producto'] ?? json['nombre'] ?? '',
      unidad: json['tipo_unidad'] ?? json['unidad'] ?? '',
      cantidad: json['cantidad'] != null
          ? (json['cantidad'] as num).toDouble()
          : 0.0,
      precioUnitario: json['precio_unitario'] != null
          ? (json['precio_unitario'] as num).toDouble()
          : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'producto_id': productoId,
      'nombre_producto': nombreProducto,
      'tipo_unidad': unidad,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'total': total,
    };

    if (id != null) data['id'] = id;
    if (pedidoId != null) data['pedido_id'] = pedidoId;

    return data;
  }
}
