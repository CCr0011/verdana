import 'package:flutter/material.dart';
import '../Domain/order_model.dart';
import 'order_viewmodel.dart';
import '../Data/order_repository.dart';
import '../../products/Data/product_repository.dart';
import '../../products/Domain/product_model.dart';
import '../../products/presentation/product_viewmodel.dart';
import '../../core/services/pdf_service.dart';

class CotizacionScreen extends StatefulWidget {
  final Pedido? pedido;

  const CotizacionScreen({super.key, this.pedido});

  @override
  State<CotizacionScreen> createState() => _CotizacionScreenState();
}

class _CotizacionScreenState extends State<CotizacionScreen> {
  late OrderViewModel orderVM;
  late ProductViewModel productVM;

  final TextEditingController searchController = TextEditingController();
  final TextEditingController clienteController = TextEditingController();
  final List<TextEditingController> cantidadControllers = [];

  bool isLoadingItems = false;

  @override
  void initState() {
    super.initState();
    orderVM = OrderViewModel(OrderRepository());
    productVM = ProductViewModel(ProductRepository());
    productVM.loadProductos();

    if (widget.pedido != null) {
      clienteController.text = widget.pedido!.nombreCliente;
      _loadPedidoItems(widget.pedido!.id);
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    clienteController.dispose();
    for (var c in cantidadControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPedidoItems(String pedidoId) async {
    setState(() => isLoadingItems = true);

    orderVM.items.clear();
    await orderVM.loadPedidoItems(pedidoId);

    _syncCantidadControllers();

    setState(() => isLoadingItems = false);
  }

  void _syncCantidadControllers() {
    for (final c in cantidadControllers) {
      c.dispose();
    }
    cantidadControllers.clear();

    for (var item in orderVM.items) {
      cantidadControllers.add(
        TextEditingController(text: item.cantidad.toString()),
      );
    }
  }

  void _addCantidadController(double cantidad) {
    cantidadControllers.add(TextEditingController(text: cantidad.toString()));
  }

  void _handleAgregarProducto(Producto producto) {
    orderVM.agregarProducto(producto);
    _addCantidadController(1);
  }

  void _handleEliminarItem(int index) {
    orderVM.eliminarItem(index);
    if (index < cantidadControllers.length) {
      cantidadControllers[index].dispose();
      cantidadControllers.removeAt(index);
    }
  }

  void _handleCantidadChanged(int index, String value) {
    final cantidad = double.tryParse(value.replaceAll(',', '.')) ?? 0;
    orderVM.cambiarCantidad(index, cantidad);
  }

  Future<void> finalizar() async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nombre del cliente'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () async {
              final nombre = controller.text.trim();
              if (nombre.isEmpty) return;

              final itemsToShare = List<PedidoItem>.from(orderVM.items);
              final totalToShare = orderVM.total;

              await orderVM.guardarPedido(nombre);

              await PdfService.generarPdf(
                cliente: nombre,
                items: itemsToShare,
                total: totalToShare,
                nombreArchivo: 'cotizacion_$nombre',
              );

              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarCambios() async {
    if (widget.pedido == null) return;

    try {
      final nombre = clienteController.text.trim().isEmpty
          ? widget.pedido!.nombreCliente
          : clienteController.text.trim();

      await orderVM.guardarPedido(nombre);

      // Generar PDF con los cambios
      await PdfService.generarPdf(
        cliente: nombre,
        items: List<PedidoItem>.from(orderVM.items),
        total: orderVM.total,
        nombreArchivo: 'cotizacion_$nombre',
      );

      // Eliminar el pedido anterior
      await orderVM.eliminarPedido(widget.pedido!.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cambios guardados correctamente, pedido anterior eliminado',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _compartirPdf() async {
    if (widget.pedido == null) return;

    try {
      final items = await orderVM.repository.getPedidoItems(widget.pedido!.id);
      await PdfService.generarPdf(
        cliente: widget.pedido!.nombreCliente,
        items: items,
        total: widget.pedido!.total,
        nombreArchivo: 'cotizacion_${widget.pedido!.nombreCliente}',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al generar PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pedido == null ? 'Cotización' : 'Editar cotización'),
        backgroundColor: const Color(0xFFE8F5E9),
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: 'Buscar producto',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.green.shade50,
                  ),
                  onChanged: (v) => productVM.setSearch(v),
                ),
                if (widget.pedido != null) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: clienteController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del cliente',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.green.shade50,
                    ),
                  ),
                ],
              ],
            ),
          ),

          /// 🔥 LISTA PRODUCTOS
          Expanded(
            child: AnimatedBuilder(
              animation: productVM,
              builder: (_, __) {
                return ListView.builder(
                  itemCount: productVM.productos.length,
                  itemBuilder: (_, i) {
                    final p = productVM.productos[i];
                    return ListTile(
                      title: Text(p.nombre),
                      tileColor: i.isEven
                          ? Colors.green.shade50
                          : Colors.transparent,
                      trailing: IconButton(
                        icon: const Icon(Icons.add, color: Colors.green),
                        onPressed: () => _handleAgregarProducto(p),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Divider(color: Colors.green.shade200, thickness: 2),

          /// 🔥 ITEMS CON CANTIDAD Y UNIDAD
          Expanded(
            child: AnimatedBuilder(
              animation: orderVM,
              builder: (_, __) {
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: orderVM.items.length,
                  itemBuilder: (_, i) {
                    final item = orderVM.items[i];

                    final producto = productVM.productos.firstWhere(
                      (p) => p.id == item.productoId,
                      orElse: () => Producto(
                        id: item.productoId,
                        nombre: item.nombreProducto,
                        precioKilo: item.precioUnitario,
                        precioLibra: item.precioUnitario,
                        precioUnidad: item.precioUnitario,
                      ),
                    );

                    if (i >= cantidadControllers.length) {
                      _addCantidadController(item.cantidad);
                    }

                    return Card(
                      margin: const EdgeInsets.all(8),
                      color: Colors.green.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text(
                              item.nombreProducto,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                /// 🔥 UNIDAD
                                Expanded(
                                  child: DropdownButton<String>(
                                    value: item.unidad,
                                    isExpanded: true,
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'kilo',
                                        child: Text('Kilo'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'libra',
                                        child: Text('Libra'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'unidad',
                                        child: Text('Unidad'),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        orderVM.cambiarUnidad(
                                          i,
                                          value,
                                          producto,
                                        );
                                      }
                                    },
                                  ),
                                ),

                                const SizedBox(width: 10),

                                /// 🔥 CANTIDAD
                                Expanded(
                                  child: TextField(
                                    controller: cantidadControllers[i],
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: InputDecoration(
                                      labelText: 'Cantidad',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                    ),
                                    onChanged: (value) =>
                                        _handleCantidadChanged(i, value),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Precio: ${item.precioUnitario.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Colors.black87),
                                ),
                                Text(
                                  'Total: ${item.total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _handleEliminarItem(i),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// 🔥 TOTAL (RESPETA SAFE AREA)
          AnimatedBuilder(
            animation: orderVM,
            builder: (_, __) {
              return SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                  color: Colors.green.shade100,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total: ${orderVM.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (widget.pedido == null)
                        ElevatedButton(
                          onPressed: orderVM.items.isEmpty ? null : finalizar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: const Text('Exportar PDF y guardar'),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: orderVM.items.isEmpty
                                    ? null
                                    : _guardarCambios,
                                icon: const Icon(Icons.save),
                                label: const Text('Guardar cambios'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _compartirPdf,
                                icon: const Icon(Icons.share),
                                label: const Text('Compartir PDF'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
