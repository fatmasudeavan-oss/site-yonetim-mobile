import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AddBlockScreen extends StatefulWidget {
  final Map? block;

  const AddBlockScreen({super.key, this.block});

  @override
  State<AddBlockScreen> createState() => _AddBlockScreenState();
}

class _AddBlockScreenState extends State<AddBlockScreen> {
  final nameController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.block != null) {
      nameController.text = widget.block!['name'] ?? '';
    }
  }

  Future<void> saveBlock() async {
    setState(() {
      loading = true;
    });

    try {
      if (widget.block == null) {
        await ApiService.addBlock(nameController.text);
      } else {
        await ApiService.updateBlock(widget.block!['id'], nameController.text);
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
        title: Text(widget.block == null ? 'Yeni Blok' : 'Blok Düzenle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Blok Adı',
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
                  onPressed: loading ? null : saveBlock,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.block == null ? 'Blok Kaydet' : 'Güncelle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
