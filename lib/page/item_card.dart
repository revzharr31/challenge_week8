
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatelessWidget {
  final String descTask;
  final String dateCreate;
  final String dueDate;
  final String priority;
  final String documentId;

  ItemCard(
    this.descTask,
    this.dateCreate,
    this.dueDate,
    this.priority,
    this.documentId, {
    super.key,
  });

  final CollectionReference<Map<String, dynamic>> mahasiswa =
      FirebaseFirestore.instance.collection('todo');

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFF6F35A5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  descTask,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                Text(
                  "Date Create: $dateCreate",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Due Date: $dueDate",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Priority: $priority",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Tombol Edit
          SizedBox(
            height: 40,
            width: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6F35A5),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  'update_mhs',
                  arguments: {
                    'desc_task': descTask,
                    'date_create': dateCreate,
                    'due_date': dueDate,
                    'priority': priority,
                    'documentId': documentId,
                  },
                );
              },
              child: const Icon(
                Icons.edit,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Tombol Delete
          SizedBox(
            height: 40,
            width: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6F35A5),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text("Warning"),
                      content: const Text("Remove this data?"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
                          child: const Text('CANCEL'),
                        ),
                        TextButton(
                          onPressed: () async {
                            try {
                              await mahasiswa
                                  .doc(documentId)
                                  .delete();

                              if (!context.mounted) return;

                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Data berhasil dihapus.',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;

                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Gagal menghapus data.',
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text('REMOVE'),
                        ),
                      ],
                    );
                  },
                );
              },
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}