import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditarProductoSupabaseView extends StatefulWidget {
  final dynamic productId; // Puede ser String o int dependiendo de tu tabla
  final String nombreActual;
  final double precioActual;
  final int stockActual;

  const EditarProductoSupabaseView({
    Key? key,
    required this.productId,
    required this.nombreActual,
    required this.precioActual,
    required this.stockActual,
  }) : super(key: key);

  @override
  State<EditarProductoSupabaseView> createState() => _EditarProductoSupabaseViewState();
}

class _EditarProductoSupabaseViewState extends State<EditarProductoSupabaseView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _precioController;
  late TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombreActual);
    _precioController = TextEditingController(text: widget.precioActual.toString());
    _stockController = TextEditingController(text: widget.stockActual.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Producto (Supabase)'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                validator: (value) => (value == null || value.isEmpty) ? 'El nombre es obligatorio' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Precio (Decimal)'),
                validator: (value) => (value == null || value.isEmpty) ? 'El precio es obligatorio' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock (Entero)'),
                validator: (value) => (value == null || value.isEmpty) ? 'El stock es obligatorio' : null,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  if (_formKey.currentState != null && _formKey.currentState!.validate()) {
                    try {
                      // Actualizamos el registro en la tabla 'productos' de Supabase
                      await Supabase.instance.client
                          .from('productos')
                          .update({
                        'nombre': _nombreController.text,
                        'precio': double.tryParse(_precioController.text) ?? 0.0,
                        'stock': int.tryParse(_stockController.text) ?? 0,
                      })
                          .eq('id', widget.productId);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Producto actualizado en Supabase')),
                      );
                      Navigator.pop(context);
                    } catch (e) {
                      print('Error al actualizar en Supabase: $e');
                    }
                  }
                },
                child: const Text('Actualizar Producto', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}