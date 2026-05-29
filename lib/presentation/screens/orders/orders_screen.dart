import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.uid;

    if (userId == null) return const Center(child: Text('Inicia sesión para ver tus compras'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Compras', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Quitamos el orderBy de Firebase para evitar el error de índices
        stream: FirebaseFirestore.instance.collection('orders').where('id_user', isEqualTo: userId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          var orders = snapshot.data!.docs.toList();

          if (orders.isEmpty) {
            return const Center(child: Text('Aún no has realizado ninguna compra.', style: TextStyle(color: Colors.grey, fontSize: 16)));
          }

          // Ordenamos las compras localmente (las más recientes primero)
          orders.sort((a, b) {
            Timestamp tA = a['fecha'] ?? Timestamp.now();
            Timestamp tB = b['fecha'] ?? Timestamp.now();
            return tB.compareTo(tA); // Descendente
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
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
                  padding: const EdgeInsets.all(16.0),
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
                          const Text('Total pagado:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('\$${order['total']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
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
    );
  }
}