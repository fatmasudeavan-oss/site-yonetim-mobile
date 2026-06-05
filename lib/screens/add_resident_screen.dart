import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AddResidentScreen extends StatefulWidget {
  final Map? resident;

  const AddResidentScreen({super.key, this.resident});

  @override
  State<AddResidentScreen> createState() => _AddResidentScreenState();
}

class _AddResidentScreenState extends State<AddResidentScreen> {
  final fullNameController = TextEditingController();

  final phoneController = TextEditingController();

  List apartments = [];

  int? selectedApartment;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    fetchApartments();

    if (widget.resident != null) {
      fullNameController.text = widget.resident!['full_name'] ?? '';

      phoneController.text = widget.resident!['phone'] ?? '';

      selectedApartment = widget.resident!['apartment'];
    }
  }

  Future<void> fetchApartments() async {
    final data = await ApiService.getApartments();

    setState(() {
      apartments = data;
    });
  }

  Future<void> saveResident() async {
    if (selectedApartment == null ||
        fullNameController.text.isEmpty ||
        phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun')),
      );

      return;
    }

    setState(() {
      loading = true;
    });

    try {
      if (widget.resident == null) {
        await ApiService.addResident(
          selectedApartment!,
          fullNameController.text,
          phoneController.text,
        );
      } else {
        await ApiService.updateResident(
          widget.resident!['id'],
          selectedApartment!,
          fullNameController.text,
          phoneController.text,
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

        title: Text(widget.resident == null ? 'Yeni Sakin' : 'Sakin Düzenle'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
              DropdownButtonFormField<int>(
                value: selectedApartment,

                decoration: InputDecoration(
                  labelText: 'Daire Seç',

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),

                items: apartments.map((apartment) {
                  return DropdownMenuItem<int>(
                    value: apartment['id'],

                    child: Text(
                      '${apartment['block_name']} - ${apartment['apartment_number']}',
                    ),
                  );
                }).toList(),

                onChanged: (value) {
                  setState(() {
                    selectedApartment = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextField(
                controller: fullNameController,

                decoration: InputDecoration(
                  labelText: 'Ad Soyad',

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: phoneController,

                keyboardType: TextInputType.phone,

                decoration: InputDecoration(
                  labelText: 'Telefon',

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
                  onPressed: loading ? null : saveResident,

                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.resident == null ? 'Sakin Kaydet' : 'Güncelle',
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
