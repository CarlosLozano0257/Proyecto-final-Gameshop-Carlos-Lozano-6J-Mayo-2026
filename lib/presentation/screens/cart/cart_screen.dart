import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/presentation/providers/auth_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _processCheckout(BuildContext parentContext, String userId, List<QueryDocumentSnapshot> cartItems, double total) async {
    // Usamos parentContext y creamos un loadingContext para no confundir a la app
    showDialog(
      context: parentContext,
      barrierDismissible: false,
      builder: (loadingContext) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      final orderRef = firestore.collection('orders').doc();
      List<Map<String, dynamic>> orderProducts = cartItems.map((item) {
        return {
          'id_producto': item['id_producto'],
          'nombre': item['nombre'],
          'precio': item['precio'],
          'cantidad': item['cantidad'],
        };
      }).toList();

      batch.set(orderRef, {
        'id_user': userId,
        'fecha': FieldValue.serverTimestamp(),
        'total': total,
        'productos': orderProducts,
      });

      for (var item in cartItems) {
        batch.delete(firestore.collection('cart').doc(item.id));
      }

      await batch.commit();

      if (parentContext.mounted) {
        Navigator.of(parentContext, rootNavigator: true).pop(); // Cerramos la carga de forma segura
        ScaffoldMessenger.of(parentContext).showSnackBar(
          const SnackBar(content: Text('¡Compra realizada con éxito!'), backgroundColor: Colors.green),
        );
        parentContext.push('/orders');
      }
    } catch (e) {
      if (parentContext.mounted) {
        Navigator.of(parentContext, rootNavigator: true).pop();
        ScaffoldMessenger.of(parentContext).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  void _showCheckoutConfirmation(BuildContext parentContext, String userId, List<QueryDocumentSnapshot> cartItems, double total) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar Compra'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Resumen de tu pedido:'),
            const SizedBox(height: 8),
            Text('Total a pagar: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
            const SizedBox(height: 16),
            const Text('¿Deseas confirmar y procesar el pago?'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(dialogContext); // Cierra el diálogo usando su propio contexto
              _processCheckout(parentContext, userId, cartItems, total); // Procesa la compra con el contexto principal
            },
            child: const Text('Confirmar Pago', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.uid;

    if (userId == null) return const Center(child: Text('Inicia sesión para ver tu carrito'));

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Carrito', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: false),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('cart').where('id_user', isEqualTo: userId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final cartItems = snapshot.data!.docs;
          double total = 0;
          
          for (var item in cartItems) {
            total += (item['precio'] * item['cantidad']);
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${cartItems.length} producto(s)', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                
                Expanded(
                  child: cartItems.isEmpty 
                    ? const Center(child: Text('Tu carrito está vacío.', style: TextStyle(fontSize: 18, color: Colors.grey)))
                    : ListView.builder(
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          var item = cartItems[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(item['imagen_url'], width: 70, height: 70, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.videogame_asset, size: 40)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['nombre'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        Text('\$${item['precio']}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                        Text('\$${item['precio']} c/u', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () => FirebaseFirestore.instance.collection('cart').doc(item.id).delete(),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove_circle_outline),
                                            onPressed: () {
                                              if (item['cantidad'] > 1) FirebaseFirestore.instance.collection('cart').doc(item.id).update({'cantidad': item['cantidad'] - 1});
                                            },
                                          ),
                                          Text('${item['cantidad']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                          IconButton(
                                            icon: const Icon(Icons.add_circle, color: AppColors.primary),
                                            onPressed: () => FirebaseFirestore.instance.collection('cart').doc(item.id).update({'cantidad': item['cantidad'] + 1}),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                ),
                
                if (cartItems.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total a pagar:', style: TextStyle(fontSize: 18)),
                        Text('\$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))
                    ),
                    onPressed: () => _showCheckoutConfirmation(context, userId, cartItems, total),
                    icon: const Icon(Icons.payment, color: Colors.white),
                    label: const Text('Seguir con Pago', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                ],
                
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))
                  ),
                  onPressed: () => context.push('/orders'),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Mis Compras', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}