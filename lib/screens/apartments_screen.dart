import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'add_apartment_screen.dart';

class ApartmentsScreen extends StatefulWidget {
  const ApartmentsScreen({super.key});

  @override
  State<ApartmentsScreen> createState() => _ApartmentsScreenState();
}

class _ApartmentsScreenState extends State<ApartmentsScreen> {
  List apartments = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchApartments();
  }

  Future<void> fetchApartments() async {
    final data = await ApiService.getApartments();

    setState(() {
      apartments = data;
      loading = false;
    });
  }

  Future<void> deleteApartment(int id) async {
    final result = await ApiService.deleteApartment(id);

    if (result['success'] == true) {
      fetchApartments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),
      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),
        foregroundColor: Colors.white,
        title: const Text('Daireler'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddApartmentScreen()),
              );

              if (result == true) {
                fetchApartments();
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
              itemCount: apartments.length,
              itemBuilder: (context, index) {
                final apartment = apartments[index];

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
                          Icons.home_rounded,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daire ${apartment['apartment_number']}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff0f172a),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Blok: ${apartment['block_name']}',
                              style: const TextStyle(color: Color(0xff64748b)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kat: ${apartment['floor']}',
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
                                  AddApartmentScreen(apartment: apartment),
                            ),
                          );

                          if (result == true) {
                            fetchApartments();
                          }
                        },
                        icon: const Icon(Icons.edit, color: Color(0xff2563eb)),
                      ),

                      IconButton(
                        onPressed: () {
                          deleteApartment(apartment['id']);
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
