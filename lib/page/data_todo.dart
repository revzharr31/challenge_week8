import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:latihan_week8/page/item_card.dart';

class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhsState();
}

class _DataMhsState extends State<DataMhs> {
  final CollectionReference<Map<String, dynamic>> mahasiswa =
      FirebaseFirestore.instance.collection('todo');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('To-Do-List'),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: mahasiswa.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                        ),
                      );
                    }

                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.docs.isEmpty) {
                      return const Text(
                        'Belum ada data To-Do List.',
                      );
                    }

                    return Column(
                      children: snapshot.data!.docs.map((doc) {
                        final data = doc.data();

                        return ItemCard(
                          data['desc_task'] ?? 'N/A',
                          data['date_create'] ?? 'N/A',
                          data['due_date'] ?? 'N/A',
                          data['priority'] ?? 'N/A',
                          doc.id,
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}