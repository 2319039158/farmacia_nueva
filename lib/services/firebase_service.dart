import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Referencia a la colección de productos
  CollectionReference get productosCollection => _db.collection('productos');

  // Método para agregar un nuevo producto a Firestore
  Future<void> agregarProducto(Map<String, dynamic> productoData) async {
    try {
      await productosCollection.add(productoData);
      print('Producto guardado correctamente en Firestore');
    } catch (e) {
      print('Error al guardar en Firestore: $e');
    }
  }

  // Método para obtener los productos
  Future<void> obtenerProductos() async {
    try {
      QuerySnapshot snapshot = await productosCollection.get();
      for (var doc in snapshot.docs) {
        print(doc.data());
      }
    } catch (e) {
      print('Error al obtener de Firestore: $e');
    }
  }
}