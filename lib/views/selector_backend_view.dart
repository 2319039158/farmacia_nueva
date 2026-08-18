import 'package:flutter/material.dart';
import 'inventario_view.dart';

class SelectorBackendView extends StatelessWidget {
  const SelectorBackendView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color azulRey = const Color(0xFF1E3A8A);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmacia Cornejo'),
        centerTitle: true,
        backgroundColor: azulRey,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo integrado arriba del título sin modificar la estructura original
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/logofarmacia.jpg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Tu Farmacia de Confianza',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: azulRey,
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InventarioView(backendType: 'firebase'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.cloud, color: Colors.white),
                  label: const Text('Inventario Firebase', style: TextStyle(fontSize: 16, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InventarioView(backendType: 'supabase'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.storage, color: Colors.white),
                  label: const Text('Inventario Supabase', style: TextStyle(fontSize: 16, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}