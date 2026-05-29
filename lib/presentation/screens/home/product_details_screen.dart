import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';

class ProductDetailsScreen extends StatelessWidget {
  final QueryDocumentSnapshot game;

  const ProductDetailsScreen({super.key, required this.game});

  // Agrega o quita el juego de la colección de favoritos en Firebase
  Future<void> _toggleFavorite(BuildContext context, String? userId, bool isFav, String? favDocId) async {
    if (userId == null) return;
    final favRef = FirebaseFirestore.instance.collection('favorites');

    if (isFav && favDocId != null) {
      await favRef.doc(favDocId).delete();
    } else {
      await favRef.add({
        'id_user': userId,
        'id_producto': game.id,
        'nombre': game['nombre'],
        'precio': game['precio'],
        'imagen_url': game['imagen_url'] ?? '',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.uid;

    // Escucha en tiempo real si este producto específico ya es favorito del usuario
    final favStream = FirebaseFirestore.instance
        .collection('favorites')
        .where('id_user', isEqualTo: userId)
        .where('id_producto', isEqualTo: game.id)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: favStream,
      builder: (context, favSnapshot) {
        final isFav = favSnapshot.hasData && favSnapshot.data!.docs.isNotEmpty;
        final favDocId = isFav ? favSnapshot.data!.docs.first.id : null;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.grey,
                  size: 28,
                ),
                onPressed: () => _toggleFavorite(context, userId, isFav, favDocId),
              )
            ],
          ),
          extendBodyBehindAppBar: true,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  game['imagen_url'] ?? '', 
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(height: 300, color: Colors.grey, child: const Icon(Icons.videogame_asset, size: 100)),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                        child: Text(game['genero'] ?? 'Juego', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(game['nombre'], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
                          Text('\$${game['precio']}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...List.generate(5, (index) => Icon(index < (game['rating'] ?? 5).floor() ? Icons.star : Icons.star_border, color: Colors.amber, size: 18)),
                          const SizedBox(width: 8), Text('(${(game['rating'] ?? 5.0).toString()})', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('Descripción', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(game['descripcion'] ?? 'Sin descripción', style: const TextStyle(color: Colors.grey, height: 1.5)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildInfoCard(Icons.star, Colors.amber, '${game['rating']}', 'Rating'),
                          _buildInfoCard(Icons.videogame_asset, Colors.purple, game['genero'] ?? 'N/A', 'Género'),
                          _buildInfoCard(Icons.check_circle, Colors.green, game['stock'] > 0 ? 'Disponible' : 'Agotado', 'Estado'),
                        ],
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
                        onPressed: () async {
                          if (userId == null) return;
                          final cartRef = FirebaseFirestore.instance.collection('cart');
                          final query = await cartRef.where('id_user', isEqualTo: userId).where('id_producto', isEqualTo: game.id).get();

                          if (query.docs.isNotEmpty) {
                            await cartRef.doc(query.docs.first.id).update({'cantidad': query.docs.first['cantidad'] + 1});
                          } else {
                            await cartRef.add({
                              'id_user': userId, 'id_producto': game.id, 'nombre': game['nombre'],
                              'precio': game['precio'], 'imagen_url': game['imagen_url'] ?? '', 'cantidad': 1,
                            });
                          }

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Juego agregado', style: TextStyle(color: Colors.white)),
                                backgroundColor: Colors.green, 
                                duration: const Duration(milliseconds: 1500),
                                action: SnackBarAction(
                                  label: 'IR AL CARRITO', textColor: Colors.white,
                                  onPressed: () => context.push('/cart'),
                                ),
                              ),
                            );

                            Future.delayed(const Duration(milliseconds: 1500), () {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.shopping_cart, color: Colors.white),
                        label: const Text('Agregar al Carrito', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 55), 
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          side: BorderSide(color: isFav ? Colors.red : Colors.grey.shade400),
                        ),
                        onPressed: () => _toggleFavorite(context, userId, isFav, favDocId), 
                        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null), 
                        label: Text(
                          isFav ? 'Quitar de Favoritos' : 'Agregar a Favoritos', 
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isFav ? Colors.red : null)
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildInfoCard(IconData icon, Color iconColor, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: iconColor), const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}