import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameshop/core/constants/app_colors.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final CollectionReference products =
      FirebaseFirestore.instance.collection('products');
  final CollectionReference categories =
      FirebaseFirestore.instance.collection('categories');
  final CollectionReference suppliers =
      FirebaseFirestore.instance.collection('suppliers');

  void _showProductDialog([DocumentSnapshot? doc]) async {
    // Obtener listas para los Dropdowns
    var catSnap = await categories.get();
    var supSnap = await suppliers.get();

    if (!mounted) return;

    final nameCtrl = TextEditingController(text: doc?['nombre'] ?? '');
    final descCtrl = TextEditingController(text: doc?['descripcion'] ?? '');
    final priceCtrl =
        TextEditingController(text: doc?['precio']?.toString() ?? '');
    final stockCtrl =
        TextEditingController(text: doc?['stock']?.toString() ?? '');
    final imgCtrl = TextEditingController(text: doc?['imagen_url'] ?? '');
    final genreCtrl = TextEditingController(text: doc?['genero'] ?? '');
    final ratingCtrl =
        TextEditingController(text: doc?['rating']?.toString() ?? '5.0');

    String? selCategory = doc?['id_categoria'];
    String? selSupplier = doc?['id_supplier'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(doc == null ? 'Nuevo Producto' : 'Editar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre')),
                TextField(
                    controller: descCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Descripción')),
                TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Precio (\$)')),
                TextField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stock')),
                TextField(
                    controller: genreCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Género (ej. Terror, Pelea)')),
                TextField(
                    controller: ratingCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Rating (1.0 a 5.0)')),
                TextField(
                    controller: imgCtrl,
                    decoration:
                        const InputDecoration(labelText: 'URL de la Imagen')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selCategory,
                  hint: const Text('Selecciona Categoría'),
                  items: catSnap.docs
                      .map((c) => DropdownMenuItem(
                          value: c.id, child: Text(c['nombre'])))
                      .toList(),
                  onChanged: (val) => setState(() => selCategory = val),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selSupplier,
                  hint: const Text('Selecciona Marca'),
                  items: supSnap.docs
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text(s['nombre_marca'])))
                      .toList(),
                  onChanged: (val) => setState(() => selSupplier = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () async {
                if (nameCtrl.text.isEmpty ||
                    selCategory == null ||
                    selSupplier == null) return;

                final data = {
                  'nombre': nameCtrl.text.trim(),
                  'descripcion': descCtrl.text.trim(),
                  'precio': double.tryParse(priceCtrl.text) ?? 0.0,
                  'stock': int.tryParse(stockCtrl.text) ?? 0,
                  'imagen_url': imgCtrl.text.trim(),
                  'genero': genreCtrl.text.trim(),
                  'rating': double.tryParse(ratingCtrl.text) ?? 5.0,
                  'id_categoria': selCategory,
                  'id_supplier': selSupplier,
                };

                if (doc == null) {
                  var newDoc = products.doc();
                  data['id_producto'] = newDoc.id;
                  await newDoc.set(data);
                } else {
                  await products.doc(doc.id).update(data);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child:
                  const Text('Guardar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Productos')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showProductDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: products.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty)
            return const Center(child: Text('No hay productos registrados.'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var doc = docs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: doc['imagen_url'].toString().isNotEmpty
                      ? Image.network(doc['imagen_url'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) =>
                              const Icon(Icons.image_not_supported))
                      : const Icon(Icons.videogame_asset, size: 40),
                  title: Text(doc['nombre'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('\$${doc['precio']} - Stock: ${doc['stock']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showProductDialog(doc)),
                      IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => products.doc(doc.id).delete()),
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
