import 'package:supabase_flutter/supabase_flutter.dart';
import '../Domain/order_model.dart';

class OrderRepository {
  final supabase = Supabase.instance.client;

  // ================= GUARDAR =================
  Future<void> guardarPedido({
    required String nombreCliente,
    required List<PedidoItem> items,
    required double total,
  }) async {
    final pedido = await supabase
        .from('pedidos')
        .insert({
          'nombre_cliente': nombreCliente,
          'total': total,
          'estado': 'pendiente',
        })
        .select()
        .single();

    final pedidoId = pedido['id'];

    for (var item in items) {
      await supabase.from('pedido_items').insert({
        ...item.toJson(),
        'pedido_id': pedidoId,
      });
    }
  }

  // ================= TRAER PENDIENTES =================
  Future<List<Pedido>> getPendientes() async {
    final response = await supabase
        .from('pedidos')
        .select()
        .eq('estado', 'pendiente');

    return (response as List).map((e) => Pedido.fromJson(e)).toList();
  }

  // ================= CONFIRMAR =================
  Future<void> confirmarPedido(String id) async {
    await supabase
        .from('pedidos')
        .update({'estado': 'confirmado'})
        .eq('id', id);
  }
}
