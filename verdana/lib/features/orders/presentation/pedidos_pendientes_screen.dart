import 'package:flutter/material.dart';
import 'order_viewmodel.dart';
import '../Data/order_repository.dart';
import 'cotizacion_screen.dart';
import '../../core/services/pdf_service.dart';

class PedidosPendientesScreen extends StatefulWidget {
  const PedidosPendientesScreen({super.key});

  @override
  State<PedidosPendientesScreen> createState() =>
      _PedidosPendientesScreenState();
}

class _PedidosPendientesScreenState extends State<PedidosPendientesScreen> {
  late OrderViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = OrderViewModel(OrderRepository());
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    await viewModel.loadPendientes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos Pendientes'),
        backgroundColor: const Color(0xFFE8F5E9),
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => viewModel.loadPendientes(),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: viewModel,
          builder: (context, _) {
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (viewModel.pendientes.isEmpty) {
              return const Center(child: Text('No hay pedidos pendientes'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: viewModel.pendientes.length,
              itemBuilder: (_, i) {
                final p = viewModel.pendientes[i];

                return GestureDetector(
                  onLongPress: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Eliminar pedido'),
                        content: Text(
                          '¿Estás seguro que deseas eliminar el pedido de ${p.nombreCliente}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text(
                              'Eliminar',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await viewModel.eliminarPedido(p.id);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pedido eliminado correctamente'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: Colors.green.shade50,
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.nombreCliente,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Total: \$${p.total.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  try {
                                    final items = await viewModel.repository
                                        .getPedidoItems(p.id);

                                    if (!mounted) return;

                                    await PdfService.generarPdf(
                                      cliente: p.nombreCliente,
                                      items: items,
                                      total: p.total,
                                      nombreArchivo:
                                          'cotizacion_${p.nombreCliente}',
                                    );
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.share, size: 18),
                                label: const Text('Compartir'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final resultado = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CotizacionScreen(pedido: p),
                                  ),
                                );

                                if (resultado == true) {
                                  viewModel.loadPendientes();
                                }
                              },
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Ver/Editar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Mantén presionado para eliminar',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
