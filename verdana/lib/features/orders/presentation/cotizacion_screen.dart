import 'package:flutter/material.dart';
import 'order_viewmodel.dart';
import '../Data/order_repository.dart';
import '../../products/Data/product_repository.dart';
import '../../products/presentation/product_viewmodel.dart';
import '../../core/services/pdf_service.dart';
import 'pedidos_pendientes_screen.dart';

class CotizacionScreen extends StatefulWidget {
  const CotizacionScreen({super.key});

  @override
  State<CotizacionScreen> createState() => _CotizacionScreenState();
}

class _CotizacionScreenState extends State<CotizacionScreen> {
  late OrderViewModel orderVM;
  late ProductViewModel productVM;

  @override
  void initState() {
    super.initState();
    orderVM = OrderViewModel(OrderRepository());
    productVM = ProductViewModel(ProductRepository());
    productVM.loadProductos();
  }

  void finalizar() async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nombre del cliente'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () async {
              final nombre = controller.text;

              await PdfService.generarPdf(
                cliente: nombre,
                items: orderVM.items,
                total: orderVM.total,
              );

              await orderVM.guardarPedido(nombre);

              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PedidosPendientesScreen(),
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cotización')),
      body: Column(
        children: [
          // ================= PRODUCTOS =================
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
                      trailing: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => orderVM.agregarProducto(p),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          const Divider(),

          // ================= ITEMS DE LA COTIZACION =================
          Expanded(
            child: AnimatedBuilder(
              animation: orderVM,
              builder: (_, __) {
                return ListView.builder(
                  itemCount: orderVM.items.length,
                  itemBuilder: (_, i) {
                    final item = orderVM.items[i];

                    final producto = productVM.productos.firstWhere(
                      (p) => p.id == item.productoId,
                    );

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text(
                              item.nombreProducto,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                // ===== UNIDAD =====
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
                                    onChanged: (v) {
                                      orderVM.cambiarUnidad(i, v!, producto);
                                    },
                                  ),
                                ),

                                const SizedBox(width: 10),

                                // ===== CANTIDAD =====
                                Expanded(
                                  child: TextField(
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Cantidad',
                                      border: OutlineInputBorder(),
                                    ),
                                    onChanged: (v) {
                                      final n = double.tryParse(v) ?? 0;
                                      orderVM.cambiarCantidad(i, n);
                                    },
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Precio: ${item.precioUnitario}'),
                                Text('Total: ${item.total.toStringAsFixed(0)}'),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => orderVM.eliminarItem(i),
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

          // ================= TOTAL (CORREGIDO) =================
          AnimatedBuilder(
            animation: orderVM,
            builder: (_, __) {
              return SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                  color: Colors.green.shade100,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total: ${orderVM.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: orderVM.items.isEmpty ? null : finalizar,
                        child: const Text('Exportar PDF y guardar'),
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
