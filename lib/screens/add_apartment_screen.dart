import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AddApartmentScreen extends StatefulWidget {
  final Map? apartment;

  const AddApartmentScreen({super.key, this.apartment});

  @override
  State<AddApartmentScreen> createState() => _AddApartmentScreenState();
}

class _AddApartmentScreenState extends State<AddApartmentScreen> {
  final apartmentNumberController = TextEditingController();
  final floorController = TextEditingController();

  List blocks = [];
  int? selectedBlock;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchBlocks();

    if (widget.apartment != null) {
      apartmentNumberController.text = widget.apartment!['apartment_number']
          .toString();
      floorController.text = widget.apartment!['floor'].toString();
      selectedBlock = widget.apartment!['block'];
    }
  }

  Future<void> fetchBlocks() async {
    final data = await ApiService.getBlocks();

    setState(() {
      blocks = data;
    });
  }

  Future<void> saveApartment() async {
    if (selectedBlock == null ||
        apartmentNumberController.text.isEmpty ||
        floorController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun')),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      if (widget.apartment == null) {
        await ApiService.addApartment(
          selectedBlock!,
          apartmentNumberController.text,
          floorController.text,
        );
      } else {
        await ApiService.updateApartment(
          widget.apartment!['id'],
          selectedBlock!,
          apartmentNumberController.text,
          floorController.text,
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
        title: Text(widget.apartment == null ? 'Yeni Daire' : 'Daire Düzenle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                value: selectedBlock,
                decoration: InputDecoration(
                  labelText: 'Blok Seç',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                items: blocks.map((block) {
                  return DropdownMenuItem<int>(
                    value: block['id'],
                    child: Text(block['name']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedBlock = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextField(
                controller: apartmentNumberController,
                decoration: InputDecoration(
                  labelText: 'Daire Numarası',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: floorController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Kat',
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
                  onPressed: loading ? null : saveApartment,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.apartment == null
                              ? 'Daire Kaydet'
                              : 'Güncelle',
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
