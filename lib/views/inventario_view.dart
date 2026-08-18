import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'agregar_producto_view.dart';
import 'editar_producto_view.dart';
import 'editar_producto_supabase_view.dart';

class InventarioView extends StatefulWidget {
  final String backendType; // 'firebase' o 'supabase'

  const InventarioView({Key? key, required this.backendType}) : super(key: key);

  @override
  State<InventarioView> createState() => _InventarioViewState();
}

class _InventarioViewState extends State<InventarioView> {
  // Método para forzar la recarga de la pantalla en Supabase
  void _recargarPantalla() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool isFirebase = widget.backendType == 'firebase';
    final Color azulRey = const Color(0xFF1E3A8A);

    // Obtenemos el usuario actual de Supabase Auth para extraer su correo o metadatos (foto si aplica)
    final user = Supabase.instance.client.auth.currentUser;
    final String? avatarUrl = user?.userMetadata?['avatar_url'] ?? user?.userMetadata?['picture'];
    final String emailUser = user?.email ?? 'Usuario';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/images/logofarmacia.jpg',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Text('Inventario (${isFirebase ? 'Firebase' : 'Supabase'})'),
          ],
        ),
        backgroundColor: isFirebase ? azulRey : Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Menú desplegable con la foto de perfil en la esquina superior derecha
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: PopupMenuButton<String>(
              offset: const Offset(0, 50),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                    ? NetworkImage(avatarUrl) as ImageProvider
                    : const AssetImage('assets/images/logofarmacia.jpg'),
              ),
              onSelected: (value) async {
                if (value == 'logout') {
                  // Cerrar sesión en Supabase y regresar al Login
                  await Supabase.instance.client.auth.signOut();
                  if (!mounted) return;
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                }
              },
              itemBuilder: (BuildContext context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Text(
                    emailUser,
                    style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.exit_to_app, color: Colors.red),
                      SizedBox(width: 10),
                      Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: isFirebase
          ? StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('productos').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Error al cargar datos'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No hay productos en Firebase', style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String docId = docs[index].id;
              String nombre = data['nombre'] ?? 'Sin nombre';
              double precio = (data['precio'] ?? 0).toDouble();
              int stock = (data['stock'] ?? 0).toInt();

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Precio: \$$precio | Stock: $stock'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditarProductoView(
                                docId: docId,
                                nombreActual: nombre,
                                precioActual: precio,
                                stockActual: stock,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarFirebase(context, docId),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      )
          : FutureBuilder<List<Map<String, dynamic>>>(
        future: Supabase.instance.client.from('productos').select(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final rows = snapshot.data ?? [];
          if (rows.isEmpty) {
            return const Center(child: Text('No hay productos en Supabase', style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              var row = rows[index];
              var prodId = row['id'];
              String nombre = row['nombre'] ?? 'Sin nombre';
              double precio = (row['precio'] ?? 0).toDouble();
              int stock = (row['stock'] ?? 0).toInt();

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Precio: \$$precio | Stock: $stock'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditarProductoSupabaseView(
                                productId: prodId,
                                nombreActual: nombre,
                                precioActual: precio,
                                stockActual: stock,
                              ),
                            ),
                          ).then((_) => _recargarPantalla());
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarSupabase(context, prodId),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AgregarProductoView(backendType: widget.backendType),
            ),
          ).then((_) {
            _recargarPantalla();
          });
        },
        backgroundColor: isFirebase ? azulRey : Colors.green,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Agregar Producto', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _eliminarFirebase(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Seguro deseas eliminar este producto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('productos').doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text('Sí', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _eliminarSupabase(BuildContext context, dynamic prodId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Seguro deseas eliminar este producto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await Supabase.instance.client.from('productos').delete().eq('id', prodId);
              Navigator.pop(context);
              _recargarPantalla();
            },
            child: const Text('Sí', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}