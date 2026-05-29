import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/core/constants/app_routes.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _addToCart(BuildContext context, String? userId, QueryDocumentSnapshot game) async {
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
            label: 'IR AL CARRITO',
            textColor: Colors.white,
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
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.uid;
    final productsStream = FirebaseFirestore.instance.collection('products').snapshots();

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 16.0, top: 12.0),
          child: Text('G', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary)), 
        ),
        title: const SizedBox.shrink(),
        actions: [
          if (auth.userRole == 'admin')
            IconButton(icon: const Icon(Icons.admin_panel_settings, color: AppColors.primary, size: 28), onPressed: () => context.push('/admin')),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.grey, size: 28),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Ajustes'), content: const Text('¿Deseas cerrar sesión?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context); await auth.logout();
                        if (context.mounted) context.go(AppRoutes.login);
                      },
                      child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: productsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No hay juegos disponibles.'));

          final featuredGame = docs.first;
          final otherGames = docs.skip(1).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Destacados', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const Text('Los mejores juegos del momento', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                
                GestureDetector(
                  onTap: () => context.push('/details', extra: featuredGame),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        // Regresamos al BoxFit.cover y quitamos el fondo negro
                        Image.network(
                          featuredGame['imagen_url'] ?? '', 
                          height: 200, 
                          width: double.infinity, 
                          fit: BoxFit.cover, 
                          errorBuilder: (c,e,s) => Container(height: 200, color: Colors.grey[300], child: const Icon(Icons.videogame_asset, size: 50))
                        ),
                        Positioned(
                          bottom: 0, left: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.9), Colors.transparent])),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: List.generate(5, (index) => Icon(index < (featuredGame['rating'] ?? 5).floor() ? Icons.star : Icons.star_border, color: Colors.amber, size: 16))),
                                    Text(featuredGame['nombre'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text('\$${featuredGame['precio']}', style: const TextStyle(color: Colors.white, fontSize: 16)),
                                  ],
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                  onPressed: () => _addToCart(context, userId, featuredGame), 
                                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                                  label: const Text('Carrito', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                const Text('Más juegos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: otherGames.length,
                  itemBuilder: (context, index) {
                    var game = otherGames[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        onTap: () => context.push('/details', extra: game),
                        borderRadius: BorderRadius.circular(12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            // Regresamos al BoxFit.cover
                            child: Image.network(
                              game['imagen_url'] ?? '', 
                              width: 60, height: 60, fit: BoxFit.cover, 
                              errorBuilder: (c,e,s) => const Icon(Icons.videogame_asset, size: 40)
                            ),
                          ),
                          title: Text(game['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: List.generate(5, (i) => Icon(i < (game['rating'] ?? 5).floor() ? Icons.star : Icons.star_border, color: Colors.amber, size: 14))),
                              Text('\$${game['precio']}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.primary), 
                            onPressed: () => _addToCart(context, userId, game)
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}