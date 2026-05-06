import 'package:flutter/material.dart';
import '../presentation/product_viewmodel.dart';
import '../Data/product_repository.dart';
import '../Domain/product_model.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  late ProductViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ProductViewModel(ProductRepository());
    viewModel.loadProductos();
  }

  // ================= VALIDADOR NUMÉRICO =================
  String? validarNumero(String? value) {
    if (value == null || value.isEmpty) return 'Campo obligatorio';
    final n = double.tryParse(value);
    if (n == null) return 'Debe ser número';
    if (n < 0) return 'No puede ser negativo';
    return null;
  }

  // ================= FORMULARIO =================
  void abrirFormulario({Producto? producto}) {
    final nombreController = TextEditingController(
      text: producto?.nombre ?? '',
    );
    final kiloController = TextEditingController(
      text: producto?.precioKilo.toString() ?? '',
    );
    final libraController = TextEditingController(
      text: producto?.precioLibra.toString() ?? '',
    );
    final unidadController = TextEditingController(
      text: producto?.precioUnidad.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    producto == null ? 'Nuevo producto' : 'Editar producto',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  TextFormField(
                    controller: nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: kiloController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio kilo',
                      border: OutlineInputBorder(),
                    ),
                    validator: validarNumero,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: libraController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio libra',
                      border: OutlineInputBorder(),
                    ),
                    validator: validarNumero,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: unidadController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio unidad',
                      border: OutlineInputBorder(),
                    ),
                    validator: validarNumero,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      final nuevo = Producto(
                        id: producto?.id ?? '',
                        nombre: nombreController.text.trim(),
                        precioKilo: double.parse(kiloController.text),
                        precioLibra: double.parse(libraController.text),
                        precioUnidad: double.parse(unidadController.text),
                      );

                      if (producto == null) {
                        await viewModel.addProducto(nuevo);
                      } else {
                        await viewModel.updateProducto(nuevo);
                      }

                      Navigator.pop(context);
                    },
                    child: const Text('Guardar'),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= ELIMINAR =================
  void confirmarEliminar(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar'),
        content: const Text('¿Seguro que deseas eliminar este producto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await viewModel.deleteProducto(id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text('Productos'),
        backgroundColor: Colors.green[400],
      ),
      body: AnimatedBuilder(
        animation: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // ================= BUSCADOR =================
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar producto...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: viewModel.setSearch,
                ),
              ),

              // ================= LISTA =================
              Expanded(
                child: viewModel.productos.isEmpty
                    ? const Center(child: Text('No hay productos'))
                    : ListView.builder(
                        itemCount: viewModel.productos.length,
                        itemBuilder: (context, index) {
                          final p = viewModel.productos[index];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: ListTile(
                              title: Text(p.nombre),
                              subtitle: Text(
                                'K: ${p.precioKilo} | L: ${p.precioLibra} | U: ${p.precioUnidad}',
                              ),
                              onTap: () => abrirFormulario(producto: p),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => confirmarEliminar(p.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green[400],
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
