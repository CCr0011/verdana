import 'package:supabase_flutter/supabase_flutter.dart';
import '../Domain/product_model.dart';

class ProductRepository {
  final supabase = Supabase.instance.client;

  Future<List<Producto>> getProductos() async {
    final response = await supabase.from('productos').select();

    return (response as List).map((e) => Producto.fromJson(e)).toList();
  }

  Future<void> addProducto(Producto producto) async {
    await supabase.from('productos').insert(producto.toJson());
  }

  Future<void> updateProducto(Producto producto) async {
    await supabase
        .from('productos')
        .update(producto.toJson())
        .eq('id', producto.id);
  }

  Future<void> deleteProducto(String id) async {
    await supabase.from('productos').delete().eq('id', id);
  }
}
