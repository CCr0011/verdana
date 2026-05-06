import 'package:flutter/material.dart';
import '../Domain/order_model.dart';
import '../Domain/delivery_model.dart';
import '../Data/order_repository.dart';
import '../Data/delivery_repository.dart';

class ConfirmacionPedidoScreen extends StatefulWidget {
  final Pedido pedido;

  const ConfirmacionPedidoScreen({super.key, required this.pedido});

  @override
  State<ConfirmacionPedidoScreen> createState() =>
      _ConfirmacionPedidoScreenState();
}

class _ConfirmacionPedidoScreenState extends State<ConfirmacionPedidoScreen> {
  late OrderRepository orderRepository;
  late DeliveryRepository deliveryRepository;

  final repartidorController = TextEditingController();
  final direccionController = TextEditingController();
  final nombreRecibidoController = TextEditingController();
  final telefonoController = TextEditingController();

  DateTime? fechaSeleccionada;
  TimeOfDay? horaSeleccionada;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    orderRepository = OrderRepository();
    deliveryRepository = DeliveryRepository();
    fechaSeleccionada = DateTime.now();
    horaSeleccionada = TimeOfDay.now();
  }

  @override
  void dispose() {
    repartidorController.dispose();
    direccionController.dispose();
    nombreRecibidoController.dispose();
    telefonoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => fechaSeleccionada = picked);
    }
  }

  Future<void> _seleccionarHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: horaSeleccionada ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => horaSeleccionada = picked);
    }
  }

  Future<void> _guardarConfirmacion() async {
    if (repartidorController.text.isEmpty ||
        direccionController.text.isEmpty ||
        nombreRecibidoController.text.isEmpty ||
        telefonoController.text.isEmpty ||
        fechaSeleccionada == null ||
        horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // Crear entrega
      final entrega = Entrega(
        id: '', // Supabase genera el ID
        pedidoId: widget.pedido.id,
        repartidor: repartidorController.text,
        direccion: direccionController.text,
        fechaEntrega: fechaSeleccionada!,
        horaEntrega:
            '${horaSeleccionada!.hour.toString().padLeft(2, '0')}:${horaSeleccionada!.minute.toString().padLeft(2, '0')}',
        nombreRecibe: nombreRecibidoController.text,
        telefono: telefonoController.text,
      );

      // Guardar entrega
      await deliveryRepository.crearEntrega(entrega);

      // Actualizar estado de pedido a "confirmado"
      await orderRepository.confirmarPedido(widget.pedido.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido confirmado y entrega creada')),
      );

      Navigator.pop(context, true); // Regresar a pendientes para refrescar
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar pedido')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Datos del pedido (solo lectura)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Datos del pedido',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Cliente: ${widget.pedido.nombreCliente}'),
                    Text('Total: \$${widget.pedido.total.toStringAsFixed(2)}'),
                    Text('Estado: ${widget.pedido.estado}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Formulario de entrega
            const Text(
              'Datos de entrega',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // Repartidor
            TextField(
              controller: repartidorController,
              decoration: const InputDecoration(
                labelText: 'Nombre del repartidor',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            // Dirección
            TextField(
              controller: direccionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Dirección de entrega',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            // Fecha
            ListTile(
              title: Text(
                fechaSeleccionada == null
                    ? 'Selecciona fecha'
                    : 'Fecha: ${fechaSeleccionada!.toIso8601String().split('T').first}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: _seleccionarFecha,
            ),

            const SizedBox(height: 15),

            // Hora
            ListTile(
              title: Text(
                horaSeleccionada == null
                    ? 'Selecciona hora'
                    : 'Hora: ${horaSeleccionada!.format(context)}',
              ),
              trailing: const Icon(Icons.access_time),
              onTap: _seleccionarHora,
            ),

            const SizedBox(height: 15),

            // Nombre de quien recibe
            TextField(
              controller: nombreRecibidoController,
              decoration: const InputDecoration(
                labelText: 'Nombre de quien recibe',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            // Teléfono
            TextField(
              controller: telefonoController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            // Botón guardar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _guardarConfirmacion,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Confirmar y crear entrega'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
