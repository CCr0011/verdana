import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// SCREENS
import 'features/products/presentation/products_screen.dart';
import 'features/orders/presentation/cotizacion_screen.dart';
import 'features/orders/presentation/pedidos_pendientes_screen.dart';
import 'features/orders/presentation/entregas_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://avqycuoawbrjazyoupsh.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF2cXljdW9hd2JyamF6eW91cHNoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc5MzAxMzQsImV4cCI6MjA5MzUwNjEzNH0.xwCKmRrTlwiW_QFOQPEXB4E-W_8XkzOpOTYc7YLOYH0',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verdana',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ================= HOME (MENÚ PRINCIPAL) =================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void go(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verdana'),
        actions: [
          IconButton(
            onPressed: () {
              // aquí luego va logout
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text('Bienvenido a Verdana', style: TextStyle(fontSize: 22)),
            const SizedBox(height: 30),

            // PRODUCTOS
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () => go(context, const ProductosScreen()),
              child: const Text('Productos'),
            ),

            const SizedBox(height: 15),

            // COTIZACIÓN
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () => go(context, const CotizacionScreen()),
              child: const Text('Nueva cotización'),
            ),

            const SizedBox(height: 15),

            // PENDIENTES
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () => go(context, const PedidosPendientesScreen()),
              child: const Text('Pedidos pendientes'),
            ),

            const SizedBox(height: 15),

            // ENTREGAS
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () => go(context, const EntregasScreen()),
              child: const Text('Pedidos por entregar'),
            ),
          ],
        ),
      ),
    );
  }
}
