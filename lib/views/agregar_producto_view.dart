import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AgregarProductoView extends StatefulWidget {
  final String backendType; // 'firebase' o 'supabase'

  const AgregarProductoView({Key? key, required this.backendType}) : super(key: key);

  @override
  State<AgregarProductoView> createState() => _AgregarProductoViewState();
}

class _AgregarProductoViewState extends State<AgregarProductoView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bool isFirebase = widget.backendType == 'firebase';

    return Scaffold(
      appBar: AppBar(
        title: Text('Agregar en ${isFirebase ? "Firebase" : "Supabase"}'),
        backgroundColor: isFirebase ? Colors.orange : Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(labelText: 'ID (Identificador único)'),
                validator: (value) => (value == null || value.isEmpty) ? 'El ID es obligatorio' : null,
              ),
              const SizedBox(height: 12),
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
                  backgroundColor: isFirebase ? Colors.orange : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  if (_formKey.currentState != null && _formKey.currentState!.validate()) {
                    try {
                      if (isFirebase) {
                        // Guardar en Firestore (Firebase)
                        await FirebaseFirestore.instance.collection('productos').doc(_idController.text).set({
                          'id': _idController.text,
                          'nombre': _nombreController.text,
                          'precio': double.tryParse(_precioController.text) ?? 0.0,
                          'stock': int.tryParse(_stockController.text) ?? 0,
                        });
                      } else {
                        // Guardar en Supabase
                        await Supabase.instance.client.from('productos').insert({
                          'id': _idController.text,
                          'nombre': _nombreController.text,
                          'precio': double.tryParse(_precioController.text) ?? 0.0,
                          'stock': int.tryParse(_stockController.text) ?? 0,
                        });
                      }

                      // Mensaje idéntico al diagrama: "Datos guardados correctamente"
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Datos guardados correctamente')),
                      );
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al guardar: $e')),
                      );
                    }
                  }
                },
                child: const Text('Agregar Producto', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}