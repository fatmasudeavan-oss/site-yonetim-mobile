import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'add_resident_screen.dart';

class ResidentsScreen extends StatefulWidget {
  const ResidentsScreen({super.key});

  @override
  State<ResidentsScreen> createState() => _ResidentsScreenState();
}

class _ResidentsScreenState extends State<ResidentsScreen> {
  List residents = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchResidents();
  }

  Future<void> fetchResidents() async {
    final data = await ApiService.getResidents();

    setState(() {
      residents = data;
      loading = false;
    });
  }

  Future<void> deleteResident(int id) async {
    final result = await ApiService.deleteResident(id);

    if (result['success'] == true) {
      fetchResidents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),

      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),

        foregroundColor: Colors.white,

        title: const Text('Sakinler'),

        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,

                MaterialPageRoute(builder: (_) => const AddResidentScreen()),
              );

              if (result == true) {
                fetchResidents();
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

              itemCount: residents.length,

              itemBuilder: (context, index) {
                final resident = residents[index];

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

                        child: const Icon(Icons.person, color: Colors.white),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              resident['full_name'] ?? '',

                              style: const TextStyle(
                                fontSize: 18,

                                fontWeight: FontWeight.bold,

                                color: Color(0xff0f172a),
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              '${resident['block_name']} - ${resident['apartment_number']} Nolu Daire',

                              style: const TextStyle(color: Color(0xff64748b)),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              resident['phone'] ?? '',

                              style: const TextStyle(color: Color(0xff64748b)),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) =>
                                  AddResidentScreen(resident: resident),
                            ),
                          );

                          if (result == true) {
                            fetchResidents();
                          }
                        },

                        icon: const Icon(Icons.edit, color: Color(0xff2563eb)),
                      ),

                      IconButton(
                        onPressed: () {
                          deleteResident(resident['id']);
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
