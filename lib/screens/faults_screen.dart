import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'add_fault_screen.dart';

class FaultsScreen extends StatefulWidget {
  const FaultsScreen({super.key});

  @override
  State<FaultsScreen> createState() => _FaultsScreenState();
}

class _FaultsScreenState extends State<FaultsScreen> {
  List faults = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchFaults();
  }

  Future<void> fetchFaults() async {
    final data = await ApiService.getFaults();

    setState(() {
      faults = data;
      loading = false;
    });
  }

  Future<void> deleteFault(int id) async {
    final result = await ApiService.deleteFault(id);

    if (result['success'] == true) {
      fetchFaults();
    }
  }

  String statusText(String status) {
    if (status == 'cozuldu') return 'Çözüldü';
    if (status == 'çözüldü') return 'Çözüldü';
    if (status == 'inceleniyor') return 'İnceleniyor';
    return 'Bekliyor';
  }

  Color statusBg(String status) {
    if (status == 'cozuldu' || status == 'çözüldü') {
      return const Color(0xffdcfce7);
    }

    if (status == 'inceleniyor') {
      return const Color(0xffdbeafe);
    }

    return const Color(0xffffedd5);
  }

  Color statusColor(String status) {
    if (status == 'cozuldu' || status == 'çözüldü') {
      return const Color(0xff166534);
    }

    if (status == 'inceleniyor') {
      return const Color(0xff2563eb);
    }

    return const Color(0xffc2410c);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),

      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),
        foregroundColor: Colors.white,
        title: const Text('Arıza Bildirimleri'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddFaultScreen()),
              );

              if (result == true) {
                fetchFaults();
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
              itemCount: faults.length,
              itemBuilder: (context, index) {
                final fault = faults[index];
                final status = fault['status'] ?? 'bekliyor';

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

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: const LinearGradient(
                                colors: [Color(0xffdc2626), Color(0xffef4444)],
                              ),
                            ),
                            child: const Icon(
                              Icons.build_rounded,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fault['title'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff0f172a),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  '${fault['block_name']} - ${fault['apartment_number']} Nolu Daire',
                                  style: const TextStyle(
                                    color: Color(0xff64748b),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  fault['description'] ?? '',
                                  style: const TextStyle(
                                    color: Color(0xff64748b),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg(status),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              statusText(status),
                              style: TextStyle(
                                color: statusColor(status),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddFaultScreen(fault: fault),
                                ),
                              );

                              if (result == true) {
                                fetchFaults();
                              }
                            },
                            icon: const Icon(
                              Icons.edit,
                              color: Color(0xff2563eb),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              deleteFault(fault['id']);
                            },
                            icon: const Icon(
                              Icons.delete,
                              color: Color(0xffdc2626),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
