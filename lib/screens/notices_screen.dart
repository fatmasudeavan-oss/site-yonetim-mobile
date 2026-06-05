import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'add_notice_screen.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  List notices = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchNotices();
  }

  Future<void> fetchNotices() async {
    final data = await ApiService.getNotices();

    setState(() {
      notices = data;
      loading = false;
    });
  }

  Future<void> deleteNotice(int id) async {
    final result = await ApiService.deleteNotice(id);

    if (result['success'] == true) {
      fetchNotices();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),
      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),
        foregroundColor: Colors.white,
        title: const Text('Duyurular'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddNoticeScreen()),
              );

              if (result == true) {
                fetchNotices();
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
              itemCount: notices.length,
              itemBuilder: (context, index) {
                final notice = notices[index];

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            colors: [Color(0xff2563eb), Color(0xff4f46e5)],
                          ),
                        ),
                        child: const Icon(
                          Icons.campaign_rounded,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice['title'] ?? '',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff0f172a),
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              notice['content'] ?? '',
                              style: const TextStyle(
                                color: Color(0xff64748b),
                                height: 1.4,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                IconButton(
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AddNoticeScreen(notice: notice),
                                      ),
                                    );

                                    if (result == true) {
                                      fetchNotices();
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Color(0xff2563eb),
                                  ),
                                ),

                                IconButton(
                                  onPressed: () {
                                    deleteNotice(notice['id']);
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
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
