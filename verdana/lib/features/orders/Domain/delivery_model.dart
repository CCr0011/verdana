// ================= ENTREGA =================

class Entrega {
  final String id;
  final String pedidoId;
  final String repartidor;
  final String direccion;
  final DateTime fechaEntrega;
  final String horaEntrega;
  final String nombreRecibe;
  final String telefono;
  final DateTime? createdAt;

  Entrega({
    required this.id,
    required this.pedidoId,
    required this.repartidor,
    required this.direccion,
    required this.fechaEntrega,
    required this.horaEntrega,
    required this.nombreRecibe,
    required this.telefono,
    this.createdAt,
  });

  factory Entrega.fromJson(Map<String, dynamic> json) {
    return Entrega(
      id: json['id'],
      pedidoId: json['pedido_id'],
      repartidor: json['repartidor'],
      direccion: json['direccion'],
      fechaEntrega: json['fecha_entrega'] is DateTime
          ? json['fecha_entrega'] as DateTime
          : DateTime.parse(json['fecha_entrega'].toString()),
      horaEntrega: json['hora_entrega'],
      nombreRecibe: json['nombre_recibe'],
      telefono: json['telefono'],
      createdAt: json['created_at'] == null
          ? null
          : (json['created_at'] is DateTime
                ? json['created_at'] as DateTime
                : DateTime.parse(json['created_at'].toString())),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pedido_id': pedidoId,
      'repartidor': repartidor,
      'direccion': direccion,
      'fecha_entrega': fechaEntrega.toIso8601String().split('T').first,
      'hora_entrega': horaEntrega,
      'nombre_recibe': nombreRecibe,
      'telefono': telefono,
    };
  }
}
