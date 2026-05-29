import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:gameshop/core/router/app_router.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';
import 'package:gameshop/firebase_options.dart'; // <-- IMPORTANTE: Importamos tus opciones de Firebase

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // <-- IMPORTANTE: Agregamos la configuración para que funcione en Web
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner:
            false, // <-- Esto quita la etiqueta roja de Debug
        title: 'Gameshop',
        routerConfig: appRouter,
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.grey[50],
        ),
      ),
    );
  }
}
