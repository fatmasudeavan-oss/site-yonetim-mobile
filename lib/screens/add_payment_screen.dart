import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AddPaymentScreen extends StatefulWidget {
  final Map? payment;

  const AddPaymentScreen({super.key, this.payment});

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final amountController = TextEditingController();

  List apartments = [];
  int? selectedApartment;
  bool paid = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchApartments();

    if (widget.payment != null) {
      amountController.text = widget.payment!['amount'].toString();
      selectedApartment = widget.payment!['apartment'];
      paid = widget.payment!['paid'] ?? false;
    }
  }

  Future<void> fetchApartments() async {
    final data = await ApiService.getApartments();

    setState(() {
      apartments = data;
    });
  }

  Future<void> savePayment() async {
    if (selectedApartment == null || amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen daire ve tutar girin')),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      if (widget.payment == null) {
        await ApiService.addPayment(
          selectedApartment!,
          amountController.text,
          paid,
        );
      } else {
        await ApiService.updatePayment(
          widget.payment!['id'],
          selectedApartment!,
          amountController.text,
          paid,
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
        title: Text(widget.payment == null ? 'Yeni Aidat' : 'Aidat Düzenle'),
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
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Aidat Tutarı',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SwitchListTile(
                value: paid,
                title: const Text('Ödendi mi?'),
                activeColor: const Color(0xff16a34a),
                onChanged: (value) {
                  setState(() {
                    paid = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: loading ? null : savePayment,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.payment == null ? 'Aidat Kaydet' : 'Güncelle',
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
