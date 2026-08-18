import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

// Importa tus vistas
import 'views/login_view.dart';
import 'views/selector_backend_view.dart';
import 'views/inventario_view.dart';
import 'views/registro_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializamos Firebase junto con Supabase
  await Firebase.initializeApp();

  // Inicialización de Supabase
  await Supabase.initialize(
    url: 'https://tbmgngaitymapoehpeom.supabase.co',
    publishableKey: 'sb_publishable_Z2pbp2asv58RJq8dkvSvWA_dj_1PjBg',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DualStore Farmacia',
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/selector': (context) => const SelectorBackendView(), // Corregido aquí para coincidir con la clase exacta
        '/register': (context) => const RegistroView(),
      },
      // Usamos onGenerateRoute para atrapar el argumento del Switch y mandarlo a InventarioView
      onGenerateRoute: (settings) {
        if (settings.name == '/inventario') {
          final bool usarFirebase = settings.arguments as bool? ?? true;
          return MaterialPageRoute(
            builder: (context) => InventarioView(
              backendType: usarFirebase ? 'firebase' : 'supabase',
            ),
          );
        }
        return null;
      },
    );
  }
}