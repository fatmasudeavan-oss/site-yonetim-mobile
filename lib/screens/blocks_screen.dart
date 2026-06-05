import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'add_block_screen.dart';

class BlocksScreen extends StatefulWidget {
  const BlocksScreen({super.key});

  @override
  State<BlocksScreen> createState() => _BlocksScreenState();
}

class _BlocksScreenState extends State<BlocksScreen> {
  List blocks = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchBlocks();
  }

  Future<void> fetchBlocks() async {
    final data = await ApiService.getBlocks();

    setState(() {
      blocks = data;
      loading = false;
    });
  }

  Future<void> deleteBlock(int id) async {
    final result = await ApiService.deleteBlock(id);

    if (result['success'] == true) {
      fetchBlocks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),

      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),
        foregroundColor: Colors.white,
        title: const Text('Bloklar'),

        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddBlockScreen()),
              );

              if (result == true) {
                fetchBlocks();
              }
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: blocks.length,
              itemBuilder: (context, index) {
                final block = blocks[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),

                          gradient: const LinearGradient(
                            colors: [Color(0xff2563eb), Color(0xff4f46e5)],
                          ),
                        ),

                        child: const Icon(
                          Icons.location_city_rounded,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              block['name'] ?? '',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff0f172a),
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Site bloğu',
                              style: TextStyle(color: Color(0xff64748b)),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddBlockScreen(block: block),
                            ),
                          );

                          if (result == true) {
                            fetchBlocks();
                          }
                        },
                        icon: const Icon(Icons.edit, color: Color(0xff2563eb)),
                      ),

                      IconButton(
                        onPressed: () {
                          deleteBlock(block['id']);
                        },
                        icon: const Icon(
                          Icons.delete,
                          color: Color(0xffdc2626),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
