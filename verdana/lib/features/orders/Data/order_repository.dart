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

    for (var item in List.from(items)) {
      final data = item.toJson();
      data.remove('id');

      await supabase.from('pedido_items').insert({
        ...data,
        'pedido_id': pedidoId,
      });
    }
  }

  // ================= 🔥 FIX REAL =================
  Future<List<PedidoItem>> getPedidoItems(String pedidoId) async {
    final response = await supabase
        .from('pedido_items')
        .select()
        .eq('pedido_id', pedidoId);

    final rawList = (response as List);

    // 🔥 elimina duplicados
    final uniqueMap = <String, Map<String, dynamic>>{};

    for (var e in rawList) {
      final map = e as Map<String, dynamic>;
      uniqueMap[map['id'].toString()] = map;
    }

    return uniqueMap.values.map((e) => PedidoItem.fromJson(e)).toList();
  }

  // ================= ACTUALIZAR =================
  Future<void> actualizarPedido({
    required String pedidoId,
    required String nombreCliente,
    required double total,
  }) async {
    await supabase
        .from('pedidos')
        .update({'nombre_cliente': nombreCliente})
        .eq('id', pedidoId);
  }

  Future<void> actualizarItems({
    required String pedidoId,
    required List<PedidoItem> items,
  }) async {
    await supabase.from('pedido_items').delete().eq('pedido_id', pedidoId);

    for (var item in List.from(items)) {
      final data = item.toJson();
      data.remove('id');

      await supabase.from('pedido_items').insert({
        ...data,
        'pedido_id': pedidoId,
      });
    }
  }

  // ================= PENDIENTES =================
  Future<List<Pedido>> getPendientes() async {
    final response = await supabase
        .from('pedidos')
        .select()
        .eq('estado', 'pendiente');

    return (response as List).map((e) => Pedido.fromJson(e)).toList();
  }

  Future<void> confirmarPedido(String id) async {
    await supabase
        .from('pedidos')
        .update({'estado': 'confirmado'})
        .eq('id', id);
  }

  Future<void> eliminarPedido(String id) async {
    await supabase.from('pedido_items').delete().eq('pedido_id', id);
    await supabase.from('pedidos').delete().eq('id', id);
  }
}
