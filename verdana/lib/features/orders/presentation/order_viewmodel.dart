import 'package:flutter/material.dart';
import '../Domain/order_model.dart';
import '../Data/order_repository.dart';
import '../../products/Domain/product_model.dart';

class OrderViewModel extends ChangeNotifier {
  final OrderRepository repository;

  OrderViewModel(this.repository);

  List<PedidoItem> items = [];
  List<Pedido> pendientes = [];

  bool isLoading = false;

  double get total => items.fold(0, (sum, item) => sum + item.total);

  // ================= AGREGAR =================
  void agregarProducto(Producto producto) {
    items.add(
      PedidoItem(
        productoId: producto.id,
        nombreProducto: producto.nombre,
        unidad: 'kilo',
        cantidad: 1,
        precioUnitario: producto.precioKilo,
      ),
    );
    notifyListeners();
  }

  // ================= UNIDAD =================
  void cambiarUnidad(int index, String unidad, Producto producto) {
    double precio = 0;

    if (unidad == 'kilo') precio = producto.precioKilo;
    if (unidad == 'libra') precio = producto.precioLibra;
    if (unidad == 'unidad') precio = producto.precioUnidad;

    final item = items[index];

    items[index] = PedidoItem(
      productoId: item.productoId,
      nombreProducto: item.nombreProducto,
      unidad: unidad,
      cantidad: item.cantidad,
      precioUnitario: precio,
    );

    notifyListeners();
  }

  // ================= CANTIDAD =================
  void cambiarCantidad(int index, double cantidad) {
    final item = items[index];

    items[index] = PedidoItem(
      productoId: item.productoId,
      nombreProducto: item.nombreProducto,
      unidad: item.unidad,
      cantidad: cantidad,
      precioUnitario: item.precioUnitario,
    );

    notifyListeners();
  }

  // ================= ELIMINAR =================
  void eliminarItem(int index) {
    items.removeAt(index);
    notifyListeners();
  }

  // ================= GUARDAR =================
  Future<void> guardarPedido(String nombreCliente) async {
    await repository.guardarPedido(
      nombreCliente: nombreCliente,
      items: items,
      total: total,
    );

    items.clear();
    notifyListeners();
  }

  // ================= PENDIENTES =================
  Future<void> loadPendientes() async {
    isLoading = true;
    notifyListeners();

    pendientes = await repository.getPendientes();

    isLoading = false;
    notifyListeners();
  }

  Future<void> confirmar(String id) async {
    await repository.confirmarPedido(id);
    await loadPendientes();
  }
}
