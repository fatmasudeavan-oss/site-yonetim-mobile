import 'package:flutter/material.dart';
import 'package:mobile/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final siteNameController = TextEditingController();

  bool loading = false;
  bool isManager = false;

  Future<void> register() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    final siteName = siteNameController.text.trim();

    if (username.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showError('Tüm alanları doldurmalısın.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showError('Geçerli bir Gmail/e-posta adresi gir.');
      return;
    }

    if (password.length < 6) {
      showError('Şifre en az 6 karakter olmalı.');
      return;
    }

    if (password != confirmPassword) {
      showError('Şifreler eşleşmiyor.');
      return;
    }

    if (isManager && siteName.isEmpty) {
      showError('Yönetici hesabı için site adı gerekli.');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final result = await AuthService.register(
        username,
        email,
        password,
        isManager,
        siteName,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Kayıt başarılı.'),
            backgroundColor: const Color(0xff16A34A),
          ),
        );

        Navigator.pop(context);
      } else {
        showError(result['message'] ?? 'Kayıt başarısız.');
      }
    } catch (e) {
      showError('Sunucu bağlantı hatası.');
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  void showError(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: const Color(0xffDC2626)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 18),

              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Spacer(),
                ],
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  gradient: const LinearGradient(
                    colors: [Color(0xff0B4EA2), Color(0xff062D63)],
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.person_add_alt_1_rounded,
                      color: Colors.white,
                      size: 58,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Yeni Hesap',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Site yönetim sistemine katıl',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),

              Transform.translate(
                offset: const Offset(0, -28),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 30,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kayıt Ol',
                        style: TextStyle(
                          color: Color(0xff0F172A),
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Kullanıcı bilgilerini girerek hesabını oluştur.',
                        style: TextStyle(color: Color(0xff64748B), height: 1.4),
                      ),

                      const SizedBox(height: 24),

                      modernInput(
                        controller: usernameController,
                        hint: 'Kullanıcı Adı',
                        icon: Icons.person_outline_rounded,
                      ),

                      const SizedBox(height: 14),

                      modernInput(
                        controller: emailController,
                        hint: 'Gmail / E-posta',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 14),

                      modernInput(
                        controller: passwordController,
                        hint: 'Şifre',
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                      ),

                      const SizedBox(height: 14),

                      modernInput(
                        controller: confirmPasswordController,
                        hint: 'Şifre Tekrar',
                        icon: Icons.lock_reset_rounded,
                        obscure: true,
                      ),

                      const SizedBox(height: 18),

                      managerBox(),

                      if (isManager) ...[
                        const SizedBox(height: 14),
                        modernInput(
                          controller: siteNameController,
                          hint: 'Site Adı',
                          icon: Icons.apartment_rounded,
                        ),
                      ],

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: loading ? null : register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff003B8E),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 0,
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'Hesap Oluştur',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Zaten hesabın var mı? Giriş Yap',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget managerBox() {
    return GestureDetector(
      onTap: () {
        setState(() {
          isManager = !isManager;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isManager ? const Color(0xffE8F0FF) : const Color(0xffF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isManager
                ? const Color(0xff003B8E)
                : const Color(0xffE2E8F0),
            width: 1.4,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: isManager
                  ? const Color(0xff003B8E)
                  : const Color(0xffE2E8F0),
              child: Icon(
                Icons.shield_rounded,
                color: isManager ? Colors.white : const Color(0xff64748B),
              ),
            ),

            const SizedBox(width: 14),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yönetici Hesabı',
                    style: TextStyle(
                      color: Color(0xff0F172A),
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Site oluştur ve yönetici paneline eriş.',
                    style: TextStyle(color: Color(0xff64748B), fontSize: 12),
                  ),
                ],
              ),
            ),

            Switch(
              value: isManager,
              activeColor: const Color(0xff003B8E),
              onChanged: (value) {
                setState(() {
                  isManager = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget modernInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xff003B8E)),
        filled: true,
        fillColor: const Color(0xffF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xff003B8E), width: 1.5),
        ),
      ),
    );
  }
}
