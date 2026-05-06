import 'package:flutter/material.dart';
import '../Data/product_repository.dart';
import '../Domain/product_model.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository repository;

  ProductViewModel(this.repository);

  List<Producto> _allProductos = [];
  List<Producto> productos = [];

  bool isLoading = false;
  String searchQuery = '';

  // ================= CARGAR =================
  Future<void> loadProductos() async {
    isLoading = true;
    notifyListeners();

    _allProductos = await repository.getProductos();
    aplicarFiltros();

    isLoading = false;
    notifyListeners();
  }

  // ================= FILTROS =================
  void setSearch(String query) {
    searchQuery = query;
    aplicarFiltros();
    notifyListeners();
  }

  void aplicarFiltros() {
    productos = _allProductos.where((p) {
      return p.nombre.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    // orden por nombre
    productos.sort((a, b) => a.nombre.compareTo(b.nombre));
  }

  // ================= CRUD =================
  Future<void> addProducto(Producto producto) async {
    await repository.addProducto(producto);
    await loadProductos();
  }

  Future<void> updateProducto(Producto producto) async {
    await repository.updateProducto(producto);
    await loadProductos();
  }

  Future<void> deleteProducto(String id) async {
    await repository.deleteProducto(id);
    await loadProductos();
  }
}
