import 'package:supabase_flutter/supabase_flutter.dart';
import '../Domain/delivery_model.dart';

class DeliveryRepository {
  final supabase = Supabase.instance.client;

  // ================= CREAR ENTREGA =================
  Future<void> crearEntrega(Entrega entrega) async {
    try {
      await supabase.from('entregas').insert(entrega.toJson());
    } catch (e) {
      print('Error al crear entrega: $e');
      rethrow;
    }
  }

  // ================= OBTENER POR REPARTIDOR =================
  Future<List<Entrega>> getEntregasPorRepartidor(String repartidor) async {
    try {
      final response = await supabase
          .from('entregas')
          .select()
          .eq('repartidor', repartidor)
          .order('fecha_entrega', ascending: true);

      return (response as List).map((e) => Entrega.fromJson(e)).toList();
    } catch (e) {
      print('Error al obtener entregas: $e');
      rethrow;
    }
  }

  // ================= OBTENER TODAS =================
  Future<List<Entrega>> getTodasEntregas() async {
    try {
      final response = await supabase
          .from('entregas')
          .select()
          .order('fecha_entrega', ascending: true);

      return (response as List).map((e) => Entrega.fromJson(e)).toList();
    } catch (e) {
      print('Error al obtener entregas: $e');
      rethrow;
    }
  }
}
