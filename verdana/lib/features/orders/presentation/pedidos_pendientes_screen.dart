import 'package:flutter/material.dart';
import 'order_viewmodel.dart';
import '../Data/order_repository.dart';
import 'confirmacion_pedido_screen.dart';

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
    viewModel.loadPendientes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos Pendientes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => viewModel.loadPendientes(),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: viewModel,
        builder: (_, __) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.pendientes.isEmpty) {
            return const Center(child: Text('No hay pedidos pendientes'));
          }

          return ListView.builder(
            itemCount: viewModel.pendientes.length,
            itemBuilder: (_, i) {
              final p = viewModel.pendientes[i];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(p.nombreCliente),
                  subtitle: Text('Total: \$${p.total.toStringAsFixed(2)}'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () async {
                    final resultado = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConfirmacionPedidoScreen(pedido: p),
                      ),
                    );

                    // Si se confirmó, recargar lista
                    if (resultado == true) {
                      viewModel.loadPendientes();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
