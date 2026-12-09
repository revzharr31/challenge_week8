import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:latihan_week8/page/item_card.dart';
import 'package:latihan_week8/services/auth_service.dart';

class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhs();
}

class _DataMhs extends State<DataMhs> {
  @override
  Widget build(BuildContext context) {
    final currentUid = AuthService.instance.currentUser?.uid;
    final Query todoQuery = FirebaseFirestore.instance
        .collection('todo')
        .where('uid', isEqualTo: currentUid);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushNamed(context, 'home_screen');
          },
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, 'add_todo');
              },
              child: const Icon(Icons.add, size: 26.0, color: Colors.white),
            ),
          ),
        ],
        title: const Text('To-Do-List', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6F35A5),
        onPressed: () {
          Navigator.pushNamed(context, 'add_todo');
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: currentUid == null
            ? const Center(child: Text('Silakan login terlebih dahulu'))
            : StreamBuilder(
                stream: todoQuery.snapshots(),
                builder: (_, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Text('Loading'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('Belum ada data To-Do'));
                  }
                  return ListView(
                    children: snapshot.data!.docs
                        .map(
                          (e) => ItemCard(
                            (e.data() as dynamic)['desc_task'] ?? 'N/A',
                            (e.data() as dynamic)['date_create'] ?? 'N/A',
                            (e.data() as dynamic)['due_date'] ?? 'N/A',
                            (e.data() as dynamic)['priority'] ?? 'N/A',
                            e.id,
                          ),
                        )
                        .toList(),
                  );
                },
              ),
      ),
    );
  }
}