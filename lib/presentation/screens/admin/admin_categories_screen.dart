import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameshop/core/constants/app_colors.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference categories =
        FirebaseFirestore.instance.collection('categories');

    void showCategoryDialog([DocumentSnapshot? doc]) {
      final TextEditingController nameCtrl =
          TextEditingController(text: doc?['nombre'] ?? '');
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(doc == null ? 'Nueva Categoría' : 'Editar Categoría'),
          content: TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nombre de categoría',
                  border: OutlineInputBorder())),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                if (doc == null) {
                  var newDoc = categories.doc();
                  await newDoc.set({
                    'id_categoria': newDoc.id,
                    'nombre': nameCtrl.text.trim()
                  });
                } else {
                  await categories
                      .doc(doc.id)
                      .update({'nombre': nameCtrl.text.trim()});
                }
                if (context.mounted) Navigator.pop(context);
              },
              child:
                  const Text('Guardar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Categorías')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => showCategoryDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: categories.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty)
            return const Center(child: Text('No hay categorías registradas.'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var doc = docs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(doc['nombre'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showCategoryDialog(doc)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => categories.doc(doc.id).delete(),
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
