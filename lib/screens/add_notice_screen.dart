import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AddNoticeScreen extends StatefulWidget {
  final Map? notice;

  const AddNoticeScreen({super.key, this.notice});

  @override
  State<AddNoticeScreen> createState() => _AddNoticeScreenState();
}

class _AddNoticeScreenState extends State<AddNoticeScreen> {
  final titleController = TextEditingController();

  final contentController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.notice != null) {
      titleController.text = widget.notice!['title'] ?? '';

      contentController.text = widget.notice!['content'] ?? '';
    }
  }

  Future<void> saveNotice() async {
    setState(() {
      loading = true;
    });

    try {
      if (widget.notice == null) {
        await ApiService.addNotice(
          titleController.text,
          contentController.text,
        );
      } else {
        await ApiService.updateNotice(
          widget.notice!['id'],
          titleController.text,
          contentController.text,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İşlem başarısız')));
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),

      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),

        foregroundColor: Colors.white,

        title: Text(widget.notice == null ? 'Yeni Duyuru' : 'Duyuru Düzenle'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
              TextField(
                controller: titleController,

                decoration: InputDecoration(
                  labelText: 'Duyuru Başlığı',

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: contentController,

                maxLines: 6,

                decoration: InputDecoration(
                  labelText: 'Duyuru İçeriği',

                  alignLabelWithHint: true,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,

                height: 52,

                child: FilledButton(
                  onPressed: loading ? null : saveNotice,

                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.notice == null ? 'Duyuru Kaydet' : 'Güncelle',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
