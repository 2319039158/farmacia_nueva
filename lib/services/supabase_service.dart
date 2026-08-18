import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient client = Supabase.instance.client;

  // Aquí puedes agregar métodos futuros para tu inventario
  // Ejemplo: Obtener productos
  Future<List<Map<String, dynamic>>> obtenerProductos() async {
    final response = await client.from('productos').select();
    return List<Map<String, dynamic>>.from(response);
  }
}