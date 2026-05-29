import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gameshop/core/constants/app_colors.dart';
import 'package:gameshop/presentation/screens/admin/admin_categories_screen.dart';
import 'package:gameshop/presentation/screens/admin/admin_suppliers_screen.dart';
import 'package:gameshop/presentation/screens/admin/admin_products_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('Gestión de Tienda (CRUD)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildAdminCard(
            context, 
            'Categorías', 
            Icons.category, 
            'Añadir y editar categorías',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCategoriesScreen())),
          ),
          _buildAdminCard(
            context, 
            'Marcas (Proveedores)', 
            Icons.business, 
            'Añadir Nintendo, Sony, etc.', 
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminSuppliersScreen())),
          ),
          _buildAdminCard(
            context, 
            'Productos (Catálogo)', 
            Icons.videogame_asset, 
            'Añadir juegos, precios e imágenes', 
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminProductsScreen())),
          ),
          _buildAdminCard(
            context, 
            'Usuarios y Órdenes', 
            Icons.people, 
            'Ver clientes y detalles de compras', 
            () => context.push('/admin/users'), // <-- Botón conectado a la nueva pantalla
          ),
        ],
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, String title, IconData icon, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16.0),
        leading: Icon(icon, size: 40, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}