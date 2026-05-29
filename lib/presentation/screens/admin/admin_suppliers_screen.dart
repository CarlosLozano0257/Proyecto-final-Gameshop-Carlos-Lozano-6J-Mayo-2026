import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameshop/core/constants/app_colors.dart';

class AdminSuppliersScreen extends StatelessWidget {
  const AdminSuppliersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference suppliers =
        FirebaseFirestore.instance.collection('suppliers');

    void showSupplierDialog([DocumentSnapshot? doc]) {
      final TextEditingController nameCtrl =
          TextEditingController(text: doc?['nombre_marca'] ?? '');
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(doc == null ? 'Nueva Marca' : 'Editar Marca'),
          content: TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nombre de la marca',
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
                  var newDoc = suppliers.doc();
                  await newDoc.set({
                    'id_supplier': newDoc.id,
                    'nombre_marca': nameCtrl.text.trim()
                  });
                } else {
                  await suppliers
                      .doc(doc.id)
                      .update({'nombre_marca': nameCtrl.text.trim()});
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
      appBar: AppBar(title: const Text('Gestión de Marcas')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => showSupplierDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: suppliers.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty)
            return const Center(child: Text('No hay marcas registradas.'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var doc = docs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.business),
                  title: Text(doc['nombre_marca'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showSupplierDialog(doc)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => suppliers.doc(doc.id).delete(),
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
