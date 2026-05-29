import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gameshop/core/constants/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Temporizador de 2.5 segundos para mostrar el logo antes de ir al login
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        context.go(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Fondo limpio en blanco
      body: Center(
        child: Image.network(
          'https://raw.githubusercontent.com/CarlosLozano0257/Imagenes-para-flutter-6J-11-02-2026/refs/heads/main/gameshop.jpg',
          width: 200,
          height: 200,
          fit: BoxFit.contain,
          // Si el dispositivo no tiene internet o falla el enlace, muestra la G azul de respaldo
          errorBuilder: (context, error, stackTrace) {
            return const Text(
              'G',
              style: TextStyle(
                fontSize: 120,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            );
          },
        ),
      ),
    );
  }
}
