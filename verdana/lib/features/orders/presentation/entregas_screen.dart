import 'package:flutter/material.dart';
import '../Domain/delivery_model.dart';
import '../Data/delivery_repository.dart';

class EntregasScreen extends StatefulWidget {
  const EntregasScreen({super.key});

  @override
  State<EntregasScreen> createState() => _EntregasScreenState();
}

class _EntregasScreenState extends State<EntregasScreen> {
  late DeliveryRepository repository;
  final repartidorController = TextEditingController();

  List<Entrega> entregas = [];
  bool isLoading = false;
  String repartidorActual = '';

  @override
  void initState() {
    super.initState();
    repository = DeliveryRepository();
  }

  @override
  void dispose() {
    repartidorController.dispose();
    super.dispose();
  }

  Future<void> _cargarEntregas() async {
    if (repartidorController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa tu nombre')));
      return;
    }

    setState(() => isLoading = true);

    try {
      final resultado = await repository.getEntregasPorRepartidor(
        repartidorController.text,
      );
      setState(() {
        entregas = resultado;
        repartidorActual = repartidorController.text;
      });

      if (resultado.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No tienes entregas pendientes por hoy'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pedidos por entregar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Input para nombre del repartidor
            TextField(
              controller: repartidorController,
              decoration: InputDecoration(
                labelText: 'Tu nombre (repartidor)',
                border: const OutlineInputBorder(),
                suffixIcon: isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
              onSubmitted: (_) => _cargarEntregas(),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: isLoading ? null : _cargarEntregas,
              child: const Text('Ver mis entregas'),
            ),

            const SizedBox(height: 20),

            // Lista de entregas
            if (repartidorActual.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'Entregas para: $repartidorActual (${entregas.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            Expanded(
              child: entregas.isEmpty
                  ? Center(
                      child: Text(
                        repartidorActual.isEmpty
                            ? 'Ingresa tu nombre para ver entregas'
                            : 'No tienes entregas pendientes',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: entregas.length,
                      itemBuilder: (_, i) {
                        final entrega = entregas[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Encabezado
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entrega.nombreRecibe,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Fecha: ${_formatearFecha(entrega.fechaEntrega)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        entrega.horaEntrega,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),
                                const Divider(),
                                const SizedBox(height: 12),

                                // Dirección
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 20,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(entrega.direccion)),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Teléfono
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.phone,
                                      size: 20,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(entrega.telefono),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
