import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameshop/core/constants/app_colors.dart';

class AdminUserDetailsScreen extends StatelessWidget {
  final QueryDocumentSnapshot userDoc;
  
  const AdminUserDetailsScreen({super.key, required this.userDoc});

  @override
  Widget build(BuildContext context) {
    final userId = userDoc.id;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(userDoc['nombre'] ?? 'Detalles del Usuario'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(icon: Icon(Icons.shopping_bag), text: 'Órdenes'),
              Tab(icon: Icon(Icons.favorite), text: 'Favoritos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // PESTAÑA 1: ÓRDENES DEL USUARIO
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('orders').where('id_user', isEqualTo: userId).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                var orders = snapshot.data!.docs.toList();
                if (orders.isEmpty) return const Center(child: Text('Este usuario no tiene compras.'));
                
                orders.sort((a, b) {
                  Timestamp tA = a['fecha'] ?? Timestamp.now();
                  Timestamp tB = b['fecha'] ?? Timestamp.now();
                  return tB.compareTo(tA);
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    var order = orders[index];
                    Timestamp? timestamp = order['fecha'];
                    DateTime date = timestamp != null ? timestamp.toDate() : DateTime.now();
                    var items = order['productos'] as List<dynamic>;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Orden #${order.id.substring(0, 8).toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                Text('${date.day}/${date.month}/${date.year}', style: const TextStyle(color: Colors.grey)),
                              ],
                            ),
                            const Divider(height: 24),
                            ...items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Text('${item['cantidad']}x', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(item['nombre'])),
                                  Text('\$${item['precio']}'),
                                ],
                              ),
                            )),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total pagado:', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('\$${order['total']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            
            // PESTAÑA 2: FAVORITOS DEL USUARIO
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('favorites').where('id_user', isEqualTo: userId).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                var favs = snapshot.data!.docs;
                if (favs.isEmpty) return const Center(child: Text('Este usuario no tiene juegos favoritos.'));

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favs.length,
                  itemBuilder: (context, index) {
                    var fav = favs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            fav['imagen_url'] ?? '', 
                            width: 50, 
                            height: 50, 
                            fit: BoxFit.cover, 
                            errorBuilder: (c, e, s) => const Icon(Icons.videogame_asset)
                          ),
                        ),
                        title: Text(fav['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('\$${fav['precio']}', style: const TextStyle(color: AppColors.primary)),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}