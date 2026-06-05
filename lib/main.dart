import 'package:flutter/material.dart';
import 'package:mobile/services/api_service.dart';

import 'screens/register_screen.dart';
import 'screens/blocks_screen.dart';
import 'screens/apartments_screen.dart';
import 'screens/residents_screen.dart';
import 'screens/notices_screen.dart';
import 'screens/payments_screen.dart';
import 'screens/faults_screen.dart';
import 'services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin notifications =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const android = AndroidInitializationSettings('@mipmap/ic_launcher');

  await notifications.initialize(
    const InitializationSettings(android: android),
  );

  await notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();

  runApp(const SiteYonetimApp());
}

class SiteYonetimApp extends StatelessWidget {
  const SiteYonetimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Site Yönetim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xffF6F8FC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff003B8E)),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  String loginType = 'sakin';
  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanıcı adı ve şifre boş olamaz.')),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final result = await AuthService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
        loginType,
      );

      if (!mounted) return;

      if ((result['role'] ?? loginType) == 'sakin') {
        final payments = await ApiService.getPayments();

        final unpaidPayments = payments.where((payment) {
          return payment['paid'] == false;
        }).toList();

        if (unpaidPayments.isNotEmpty) {
          await notifications.show(
            2,
            'Aidat Hatırlatma',
            '${unpaidPayments.length} adet bekleyen aidatınız var.',
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'site_yonetim_channel',
                'Site Yönetim Bildirimleri',
                importance: Importance.max,
                priority: Priority.high,
              ),
            ),
          );
        }
      }

      if (result['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainNavigationScreen(
              role: result['role'] ?? loginType,
              username: result['username'] ?? '',
              email: result['email'] ?? '',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Giriş başarısız.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sunucu bağlantı hatası.')));
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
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
              const SizedBox(height: 20),
              Container(
                height: 260,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  gradient: const LinearGradient(
                    colors: [Color(0xff0B4EA2), Color(0xff062D63)],
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'SITE YÖNETİM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      'SİSTEMİ',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -34),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 32,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Hoş Geldiniz',
                        style: TextStyle(
                          color: Color(0xff0F172A),
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Site yönetimini kolaylaştırın, tüm işlemlerinizi tek yerden takip edin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xff64748B), height: 1.5),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xffEEF3FA),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            roleButton('Yönetici', 'yonetici'),
                            roleButton('Sakin', 'sakin'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      modernInput(
                        controller: emailController,
                        hint: 'Kullanıcı Adı',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 14),
                      modernInput(
                        controller: passwordController,
                        hint: 'Şifre',
                        icon: Icons.lock_outline,
                        obscure: true,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Checkbox(
                            value: true,
                            onChanged: (_) {},
                            activeColor: const Color(0xff003B8E),
                          ),
                          const Text(
                            'Beni hatırla',
                            style: TextStyle(
                              color: Color(0xff64748B),
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              final emailController = TextEditingController();

                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text('Şifremi Unuttum'),
                                    content: TextField(
                                      controller: emailController,
                                      decoration: const InputDecoration(
                                        hintText: 'E-posta adresiniz',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Text('İptal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () async {
                                          try {
                                            final result =
                                                await ApiService.forgotPassword(
                                                  emailController.text.trim(),
                                                );

                                            if (!context.mounted) return;

                                            Navigator.pop(context);

                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  result['message'] ??
                                                      'Mail gönderildi',
                                                ),
                                              ),
                                            );
                                          } catch (e) {
                                            if (!context.mounted) return;

                                            Navigator.pop(context);

                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Mail gönderilemedi',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        child: const Text('Gönder'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            child: const Text('Şifremi Unuttum?'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: loading ? null : login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff003B8E),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'Giriş Yap',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Kayıt Ol',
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

  Widget roleButton(String text, String value) {
    final active = loginType == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            loginType = value;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active ? const Color(0xff003B8E) : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xff64748B),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget modernInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xffF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffE2E8F0)),
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final String role;
  final String username;
  final String email;

  const MainNavigationScreen({
    super.key,
    required this.role,
    required this.username,
    required this.email,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int currentIndex = 0;

  bool get isAdmin => widget.role == 'yonetici';

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboard(role: widget.role),
      const PaymentsScreen(),
      const FaultsScreen(),
      const NoticesScreen(),
      ProfileScreen(
        username: widget.username,
        email: widget.email,
        role: widget.role,
      ),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xff003B8E),
          unselectedItemColor: const Color(0xff94A3B8),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Ana Sayfa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Aidatlar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.build_rounded),
              label: 'Arızalar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.campaign_rounded),
              label: 'Duyurular',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboard extends StatelessWidget {
  final String role;

  const HomeDashboard({super.key, required this.role});

  bool get isAdmin => role == 'yonetici';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              topHeader(context),
              const SizedBox(height: 22),
              announcementBanner(),
              const SizedBox(height: 26),
              const Text(
                'Hızlı İşlemler',
                style: TextStyle(
                  color: Color(0xff0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.15,
                children: [
                  if (isAdmin)
                    quickAction(
                      context,
                      title: 'Bloklar',
                      icon: Icons.apartment_rounded,
                      color: const Color(0xff2563EB),
                      page: const BlocksScreen(),
                    ),
                  if (isAdmin)
                    quickAction(
                      context,
                      title: 'Daireler',
                      icon: Icons.home_work_rounded,
                      color: const Color(0xff22C55E),
                      page: const ApartmentsScreen(),
                    ),
                  if (isAdmin)
                    quickAction(
                      context,
                      title: 'Sakinler',
                      icon: Icons.groups_rounded,
                      color: const Color(0xffF59E0B),
                      page: const ResidentsScreen(),
                    ),
                  quickAction(
                    context,
                    title: isAdmin ? 'Aidatlar' : 'Aidatlarım',
                    icon: Icons.account_balance_wallet_rounded,
                    color: const Color(0xff10B981),
                    page: const PaymentsScreen(),
                  ),
                  quickAction(
                    context,
                    title: isAdmin ? 'Arızalar' : 'Arızalarım',
                    icon: Icons.build_rounded,
                    color: const Color(0xffF97316),
                    page: const FaultsScreen(),
                  ),
                  quickAction(
                    context,
                    title: 'Arıza Bildir',
                    icon: Icons.add_circle_rounded,
                    color: const Color(0xffEF4444),
                    page: const FaultsScreen(),
                  ),
                  quickAction(
                    context,
                    title: 'Duyurular',
                    icon: Icons.campaign_rounded,
                    color: const Color(0xff8B5CF6),
                    page: const NoticesScreen(),
                  ),
                  if (isAdmin)
                    quickAction(
                      context,
                      title: 'Raporlar',
                      icon: Icons.analytics_rounded,
                      color: const Color(0xff0EA5E9),
                      page: const ReportsScreen(),
                    ),
                ],
              ),
              const SizedBox(height: 28),

              const SizedBox(height: 24),
              sectionTitle('Son Duyurular'),
              const SizedBox(height: 12),
              noticeItem(
                title: 'Site bakım çalışması',
                date: '2 Haziran 2026',
                icon: Icons.campaign_rounded,
              ),
              noticeItem(
                title: 'Aidat ödeme hatırlatması',
                date: '30 Mayıs 2026',
                icon: Icons.notifications_active_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget topHeader(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: Color(0xffE8F0FF),
          child: Icon(Icons.person_rounded, color: Color(0xff003B8E)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Merhaba',
                style: TextStyle(color: Color(0xff64748B), fontSize: 13),
              ),
              Text(
                isAdmin ? 'Yönetici Hesabı' : 'Sakin Hesabı',
                style: const TextStyle(
                  color: Color(0xff0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () async {
                await notifications.show(
                  1,
                  'Site Yönetim',
                  'Bekleyen aidat sayısı 3 veya daha fazla!',
                  const NotificationDetails(
                    android: AndroidNotificationDetails(
                      'site_yonetim_channel',
                      'Site Yönetim Bildirimleri',
                      importance: Importance.max,
                      priority: Priority.high,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          },
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
    );
  }

  Widget announcementBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xff003B8E), Color(0xff0057C2)],
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Duyurular\nAsansör bakım çalışması yapılacaktır.\n2 Haziran 2026 Pazartesi - 10:00',
              style: TextStyle(
                color: Colors.white,
                height: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
        ],
      ),
    );
  }

  Widget quickAction(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                color: Color(0xff0F172A),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xff0F172A),
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget noticeItem({
    required String title,
    required String date,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xffE0F2FE),
            child: Icon(icon, color: const Color(0xff0284C7)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              '$title\n$date',
              style: const TextStyle(
                color: Color(0xff0F172A),
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xff94A3B8)),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final String username;
  final String email;
  final String role;

  const ProfileScreen({
    super.key,
    required this.username,
    required this.email,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FC),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),

                  gradient: const LinearGradient(
                    colors: [Color(0xff003B8E), Color(0xff0057C2)],
                  ),
                ),

                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.white,

                      child: Icon(
                        Icons.person,
                        size: 46,
                        color: Color(0xff003B8E),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      username.isEmpty ? 'Kullanıcı' : username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      role == 'yonetici' ? 'Yönetici Hesabı' : 'Sakin Hesabı',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              profileCard(
                Icons.person_outline_rounded,
                'Kullanıcı Adı',
                username,
              ),

              profileCard(Icons.email_outlined, 'E-Posta', email),

              profileCard(
                Icons.shield_rounded,
                'Rol',
                role == 'yonetici' ? 'Yönetici' : 'Sakin',
              ),

              const SizedBox(height: 20),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 56,

                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },

                  icon: const Icon(Icons.logout_rounded),

                  label: const Text(
                    'Çıkış Yap',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffDC2626),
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

  Widget profileCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),

      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xffE8F0FF),

            child: Icon(icon, color: const Color(0xff003B8E)),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xff64748B),
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xff0F172A),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool loading = true;

  String selectedFilter = 'Tümü';
  String selectedDateFilter = 'Tümü';

  List<dynamic> allBlocks = [];
  List<dynamic> allApartments = [];
  List<dynamic> allResidents = [];
  List<dynamic> allNotices = [];
  List<dynamic> allPayments = [];
  List<dynamic> allFaults = [];

  int blockCount = 0;
  int apartmentCount = 0;
  int residentCount = 0;
  int noticeCount = 0;

  int paidCount = 0;
  int unpaidCount = 0;

  int openFaultCount = 0;
  int solvedFaultCount = 0;

  @override
  void initState() {
    super.initState();
    fetchReportData();
  }

  Future<void> fetchReportData() async {
    try {
      final blocks = await ApiService.getBlocks();
      final apartments = await ApiService.getApartments();
      final residents = await ApiService.getResidents();
      final notices = await ApiService.getNotices();
      final payments = await ApiService.getPayments();
      final faults = await ApiService.getFaults();

      allBlocks = blocks;
      allApartments = apartments;
      allResidents = residents;
      allNotices = notices;
      allPayments = payments;
      allFaults = faults;

      applyFilters();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rapor verileri alınamadı.')),
      );
    }
  }

  void applyFilters() {
    final filteredNotices = allNotices.where((item) {
      return isDateAllowed(item['created_at']?.toString());
    }).toList();

    final filteredPayments = allPayments.where((item) {
      return isDateAllowed(item['created_at']?.toString());
    }).toList();

    final filteredFaults = allFaults.where((item) {
      return isDateAllowed(item['created_at']?.toString());
    }).toList();

    int paid = 0;
    int unpaid = 0;

    for (final payment in filteredPayments) {
      if (payment['paid'] == true) {
        paid++;
      } else {
        unpaid++;
      }
    }

    int openFaults = 0;
    int solvedFaults = 0;

    for (final fault in filteredFaults) {
      final status = fault['status']?.toString() ?? '';

      if (status == 'cozuldu' || status == 'çözüldü') {
        solvedFaults++;
      } else {
        openFaults++;
      }
    }

    setState(() {
      blockCount = allBlocks.length;
      apartmentCount = allApartments.length;
      residentCount = allResidents.length;
      noticeCount = filteredNotices.length;

      paidCount = paid;
      unpaidCount = unpaid;

      openFaultCount = openFaults;
      solvedFaultCount = solvedFaults;

      loading = false;
    });
  }

  bool isDateAllowed(String? dateText) {
    if (selectedDateFilter == 'Tümü') {
      return true;
    }

    if (dateText == null || dateText.isEmpty) {
      return false;
    }

    DateTime? itemDate;

    try {
      itemDate = DateTime.parse(dateText);
    } catch (e) {
      return false;
    }

    final now = DateTime.now();

    if (selectedDateFilter == 'Son 7 Gün') {
      return itemDate.isAfter(now.subtract(const Duration(days: 7)));
    }

    if (selectedDateFilter == 'Son 30 Gün') {
      return itemDate.isAfter(now.subtract(const Duration(days: 30)));
    }

    if (selectedDateFilter == 'Bu Ay') {
      return itemDate.year == now.year && itemDate.month == now.month;
    }

    return true;
  }

  double get paidRate {
    final total = paidCount + unpaidCount;

    if (total == 0) {
      return 0;
    }

    return paidCount / total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FC),
      appBar: AppBar(
        title: const Text('Raporlar'),
        backgroundColor: const Color(0xff003B8E),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchReportData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    headerCard(),

                    const SizedBox(height: 16),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          filterChip('Tümü'),
                          filterChip('Sistem'),
                          filterChip('Aidat'),
                          filterChip('Arıza'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          dateFilterChip('Tümü'),
                          dateFilterChip('Son 7 Gün'),
                          dateFilterChip('Son 30 Gün'),
                          dateFilterChip('Bu Ay'),
                        ],
                      ),
                    ),

                    if (selectedFilter == 'Tümü' ||
                        selectedFilter == 'Sistem') ...[
                      const SizedBox(height: 22),
                      const Text(
                        'Sistem Özeti',
                        style: TextStyle(
                          color: Color(0xff0F172A),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.95,
                        children: [
                          statCard(
                            title: 'Blok',
                            value: blockCount.toString(),
                            icon: Icons.apartment_rounded,
                            color: const Color(0xff2563EB),
                          ),
                          statCard(
                            title: 'Daire',
                            value: apartmentCount.toString(),
                            icon: Icons.home_work_rounded,
                            color: const Color(0xff22C55E),
                          ),
                          statCard(
                            title: 'Sakin',
                            value: residentCount.toString(),
                            icon: Icons.groups_rounded,
                            color: const Color(0xffF59E0B),
                          ),
                          statCard(
                            title: 'Duyuru',
                            value: noticeCount.toString(),
                            icon: Icons.campaign_rounded,
                            color: const Color(0xff8B5CF6),
                          ),
                        ],
                      ),
                    ],

                    if (selectedFilter == 'Tümü' ||
                        selectedFilter == 'Aidat') ...[
                      const SizedBox(height: 24),
                      paymentReportCard(),
                    ],

                    if (selectedFilter == 'Tümü' ||
                        selectedFilter == 'Arıza') ...[
                      const SizedBox(height: 18),
                      faultReportCard(),
                    ],

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget filterChip(String title) {
    final active = selectedFilter == title;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(title),
        selected: active,
        onSelected: (_) {
          setState(() {
            selectedFilter = title;
          });
        },
        selectedColor: const Color(0xff003B8E),
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: active ? Colors.white : const Color(0xff0F172A),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget dateFilterChip(String title) {
    final active = selectedDateFilter == title;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(title),
        selected: active,
        onSelected: (_) {
          setState(() {
            selectedDateFilter = title;
          });

          applyFilters();
        },
        selectedColor: const Color(0xff10B981),
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: active ? Colors.white : const Color(0xff0F172A),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xff003B8E), Color(0xff0057C2)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Genel Rapor Paneli\nSistem durumunu ve özet verileri buradan takip edebilirsin.',
                  style: TextStyle(
                    color: Colors.white,
                    height: 1.5,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.analytics_rounded,
                color: Colors.white,
                size: 48,
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: openPdf,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text(
                'PDF Raporunu İndir',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xff003B8E),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(.12),
            child: Icon(icon, color: color),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xff0F172A),
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xff64748B),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget paymentReportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          reportTitle(
            title: 'Aidat Raporu',
            icon: Icons.account_balance_wallet_rounded,
            color: const Color(0xff10B981),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: paidRate,
              minHeight: 12,
              backgroundColor: const Color(0xffE2E8F0),
              color: const Color(0xff10B981),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: smallInfo(
                  title: 'Ödenen',
                  value: paidCount.toString(),
                  color: const Color(0xff10B981),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: smallInfo(
                  title: 'Bekleyen',
                  value: unpaidCount.toString(),
                  color: const Color(0xffEF4444),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget faultReportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          reportTitle(
            title: 'Arıza Raporu',
            icon: Icons.build_rounded,
            color: const Color(0xffF97316),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: smallInfo(
                  title: 'Açık',
                  value: openFaultCount.toString(),
                  color: const Color(0xffF97316),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: smallInfo(
                  title: 'Çözülen',
                  value: solvedFaultCount.toString(),
                  color: const Color(0xff22C55E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget reportTitle({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(.12),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xff0F172A),
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget smallInfo({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xff64748B),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> openPdf() async {
    final uri = Uri.parse(
      'https://www.fatmasudeavan.com.tr/raporlar/raporlar-pdf/',
    );

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
