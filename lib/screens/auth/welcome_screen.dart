import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  )..forward();

  late final CurvedAnimation _brandEntry = _entryAnimation(0, 0.62);
  late final CurvedAnimation _welcomeEntry = _entryAnimation(0.12, 0.72);
  late final CurvedAnimation _actionsEntry = _entryAnimation(0.24, 0.88);
  late final CurvedAnimation _footerEntry = _entryAnimation(0.4, 1);

  void _masuk(BuildContext c, Peran p) =>
      Navigator.of(c)
          .push(MaterialPageRoute(builder: (_) => LoginScreen(peran: p)));

  CurvedAnimation _entryAnimation(double mulai, double selesai) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(mulai, selesai, curve: Curves.easeOutCubic),
      );

  Widget _muncul(Widget child, Animation<double> animasi) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return FadeTransition(
      opacity: animasi,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(animasi),
        child: child,
      ),
    );
  }

  Widget _hero() => Container(
    height: 282,
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primaryGelap],
      ),
      borderRadius: BorderRadius.circular(30),
      boxShadow: const [
        BoxShadow(
          color: Color(0x262459D3),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          top: -50,
          right: -25,
          child: Container(
            width: 190,
            height: 190,
            decoration: const BoxDecoration(
              color: Color(0x16FFFFFF),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          top: 28,
          right: 28,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0x40FFFFFF)),
            ),
            child: const Icon(
              Icons.school_rounded,
              size: 54,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          top: 42,
          left: 28,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'BIMBINGANKU',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const Positioned(
          left: 24,
          right: 24,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bimbingan skripsi,\nlebih terarah.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Atur jadwal, ajukan topik, dan ikuti kabar bimbingan dalam satu tempat.',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  void dispose() {
    _brandEntry.dispose();
    _welcomeEntry.dispose();
    _actionsEntry.dispose();
    _footerEntry.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: _muncul(const BrandLogo(width: 190), _brandEntry),
                    ),
                    const SizedBox(height: 12),
                    _muncul(_hero(), _welcomeEntry),
                    const SizedBox(height: 22),
                    _muncul(
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Selamat datang',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Pilih peran untuk melanjutkan.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.teksRedup,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_downward_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ],
                      ),
                      _welcomeEntry,
                    ),
                    const SizedBox(height: 14),
                    _muncul(
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton.icon(
                              onPressed: () => _masuk(context, Peran.mahasiswa),
                              icon: const Icon(Icons.school_outlined),
                              label: const Text('Masuk sebagai mahasiswa'),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: () => _masuk(context, Peran.dosen),
                              icon: const Icon(Icons.person_outline),
                              label: const Text('Masuk sebagai dosen'),
                            ),
                          ),
                        ],
                      ),
                      _actionsEntry,
                    ),
                    const SizedBox(height: 18),
                    _muncul(
                      const Text(
                        'BIMBINGANKU  ·  BIMBINGAN TUGAS AKHIR',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 0.9,
                          color: AppColors.teksRedup,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _footerEntry,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
