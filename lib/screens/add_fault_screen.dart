import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

class AddFaultScreen extends StatefulWidget {
  final Map? fault;

  const AddFaultScreen({super.key, this.fault});

  @override
  State<AddFaultScreen> createState() => _AddFaultScreenState();
}

class _AddFaultScreenState extends State<AddFaultScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  File? selectedImage;

  List apartments = [];

  int? selectedApartment;

  String status = 'bekliyor';

  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchApartments();

    if (widget.fault != null) {
      titleController.text = widget.fault!['title'] ?? '';
      descriptionController.text = widget.fault!['description'] ?? '';
      selectedApartment = widget.fault!['apartment'];
      status = widget.fault!['status'] ?? 'bekliyor';
    }
  }

  Future<void> fetchApartments() async {
    final data = await ApiService.getApartments();

    if (!mounted) return;

    setState(() {
      apartments = data;
    });
  }

  Future<void> pickImageFromCamera() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (image == null) return;

    setState(() {
      selectedImage = File(image.path);
    });
  }

  Future<void> pickImageFromGallery() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image == null) return;

    setState(() {
      selectedImage = File(image.path);
    });
  }

  Future<void> saveFault() async {
    if (titleController.text.trim().isEmpty) {
      showMessage('Lütfen arıza başlığı girin');
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      showMessage('Lütfen arıza açıklaması girin');
      return;
    }

    if (selectedApartment == null) {
      showMessage('Lütfen daire seçin');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      if (widget.fault == null) {
        await ApiService.addFault(
          titleController.text.trim(),
          descriptionController.text.trim(),
          selectedApartment!,
        );
      } else {
        await ApiService.updateFault(
          widget.fault!['id'],
          titleController.text.trim(),
          descriptionController.text.trim(),
          selectedApartment!,
          status,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      showMessage('İşlem başarısız');
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xff003B8E),
        foregroundColor: Colors.white,
        title: Text(widget.fault == null ? 'Arıza Bildir' : 'Arıza Düzenle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              formCard(
                child: Column(
                  children: [
                    modernInput(
                      controller: titleController,
                      label: 'Arıza Başlığı',
                      icon: Icons.report_problem_rounded,
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<int>(
                      value: selectedApartment,
                      decoration: inputDecoration(
                        'Daire Seç',
                        Icons.home_work_rounded,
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

                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: inputDecoration(
                        'Durum',
                        Icons.info_outline_rounded,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'bekliyor',
                          child: Text('Bekliyor'),
                        ),
                        DropdownMenuItem(
                          value: 'çözüldü',
                          child: Text('Çözüldü'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          status = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: descriptionController,
                      maxLines: 6,
                      decoration: inputDecoration(
                        'Arıza Açıklaması',
                        Icons.description_rounded,
                      ).copyWith(alignLabelWithHint: true),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              imageCard(),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : saveFault,
                  icon: const Icon(Icons.send_rounded),
                  label: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.fault == null ? 'Arıza Gönder' : 'Güncelle',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff003B8E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget formCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }

  Widget imageCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Arıza Fotoğrafı',
            style: TextStyle(
              color: Color(0xff0F172A),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 12),

          if (selectedImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                selectedImage!,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xffF1F5F9),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xffE2E8F0)),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_rounded,
                    color: Color(0xff64748B),
                    size: 42,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Fotoğraf eklenmedi',
                    style: TextStyle(
                      color: Color(0xff64748B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: pickImageFromCamera,
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: pickImageFromGallery,
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget modernInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: inputDecoration(label, icon),
    );
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xff003B8E)),
      filled: true,
      fillColor: const Color(0xffF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xffE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xffE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xff003B8E), width: 1.4),
      ),
    );
  }
}
