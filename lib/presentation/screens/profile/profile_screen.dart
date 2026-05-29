import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <-- Importante para interactuar con la base de datos
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/core/constants/app_routes.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';
import 'package:gameshop/presentation/screens/favorites/favorites_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Cuadro de diálogo para editar el nombre de usuario
  void _showEditNameDialog(
      BuildContext parentContext, String userId, String currentName) {
    final nameController = TextEditingController(text: currentName);

    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Editar Nombre',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Nuevo Nombre',
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isEmpty) return;

              // Actualiza el campo "nombre" directamente en el documento del usuario en Firestore
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .update({'nombre': newName});

              if (dialogContext.mounted) {
                Navigator.pop(
                    dialogContext); // Cierra el diálogo de forma segura
              }
            },
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.uid;

    if (userId == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: Text('Inicia sesión para ver tu perfil')),
      );
    }

    // Escucha en tiempo real los datos del documento del usuario
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {
        // Valores por defecto mientras carga o por si no encuentra el documento
        String displayName = auth.userName;
        String displayEmail = auth.user?.email ?? '';

        if (snapshot.hasData && snapshot.data!.exists) {
          final userData = snapshot.data!.data() as Map<String, dynamic>?;
          if (userData != null && userData.containsKey('nombre')) {
            displayName = userData['nombre'];
          }
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.grey, size: 28),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Ajustes'),
                      content: const Text('¿Deseas cerrar sesión?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            await auth.logout();
                            if (context.mounted) context.go(AppRoutes.login);
                          },
                          child: const Text('Cerrar Sesión',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),

                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 2,
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person,
                              size: 70, color: AppColors.primary),
                        ),
                      ),
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.check, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Contenedor del nombre con el botón de edición al lado
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                        width:
                            40), // Equilibra visualmente el espacio del botón
                    Text(
                      'Hola, $displayName',
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit,
                          color: AppColors.primary, size: 20),
                      tooltip: 'Editar nombre',
                      onPressed: () =>
                          _showEditNameDialog(context, userId, displayName),
                    ),
                  ],
                ),
                Text(
                  displayEmail,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),

                const SizedBox(height: 40),
                const Divider(
                    height: 1, thickness: 1, indent: 24, endIndent: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  key: const Key('profile_options'),
                  child: Column(
                    children: [
                      _buildProfileTile(
                        icon: Icons.shopping_bag_outlined,
                        title: 'Mis Compras',
                        subtitle: 'Historial de órdenes y recibos',
                        onTap: () => context.push('/orders'),
                      ),
                      _buildProfileTile(
                        icon: Icons.favorite_border,
                        title: 'Mis Favoritos',
                        subtitle: 'Juegos que guardaste en tu lista',
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const FavoritesScreen())),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Colors.grey, fontSize: 13)),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}
