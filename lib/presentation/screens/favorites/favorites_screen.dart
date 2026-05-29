import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.uid;

    if (userId == null) {
      return const Center(child: Text('Inicia sesión para ver tus favoritos'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Favoritos', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('favorites')
            .where('id_user', isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final favItems = snapshot.data!.docs;

          if (favItems.isEmpty) {
            return const Center(
              child: Text('Aún no tienes juegos favoritos.', style: TextStyle(color: Colors.grey, fontSize: 16)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: favItems.length,
            itemBuilder: (context, index) {
              var item = favItems[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item['imagen_url'] ?? '',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => const Icon(Icons.videogame_asset, size: 40),
                    ),
                  ),
                  title: Text(item['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '\$${item['precio']}',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () async {
                      // Eliminar directamente de favoritos
                      await FirebaseFirestore.instance.collection('favorites').doc(item.id).delete();
                    },
                  ),
                  onTap: () async {
                    // Recupera el documento original de la colección products para abrir sus detalles completos
                    var prodDoc = await FirebaseFirestore.instance
                        .collection('products')
                        .doc(item['id_producto'])
                        .get();
                    if (context.mounted && prodDoc.exists) {
                      context.push('/details', extra: prodDoc);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}