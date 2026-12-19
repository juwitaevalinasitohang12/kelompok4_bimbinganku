import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'auth/welcome_screen.dart';
import 'main_shell.dart';

class SplashView extends StatelessWidget {
  const SplashView({
    super.key,
    this.pesan = 'Memuat aplikasi...',
    this.keluar = false,
    this.onKeluar,
  });
  final String pesan;
  final bool keluar;
  final VoidCallback? onKeluar;

  @override
  Widget build(BuildContext context) {
    return SplashLoader(
      pesan: pesan,
      keluar: keluar,
      onKeluar: onKeluar,
      logoSize: 220,
    );
  }
}

/// Menentukan layar awal: Splash -> Welcome (belum login) -> MainShell.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.initialUser});
  final User? initialUser;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _stream = AuthService.instance.authState;
  late final User? _initialUser = widget.initialUser;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _stream,
      builder: (context, snap) {
        // Saat inisialisasi pertama, gunakan initialUser yang sudah
        // disiapkan oleh AppStartupScreen agar tidak ada SplashView
        // yang muncul berkali-kali (kedip).
        final u = _initialUser ?? snap.data;
        if (u == null) {
          if (snap.connectionState == ConnectionState.waiting &&
              _initialUser == null) {
            return const SplashView();
          }
          return const WelcomeScreen();
        }
        return _ProfilGate(key: ValueKey(u.uid), uid: u.uid);
      },
    );
  }
}

class _ProfilGate extends StatefulWidget {
  const _ProfilGate({super.key, required this.uid});
  final String uid;
  @override
  State<_ProfilGate> createState() => _ProfilGateState();
}

class _ProfilGateState extends State<_ProfilGate> {
  late final Stream<UserModel?> _stream = AuthService.instance.profil(
    widget.uid,
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasData && snap.data != null) {
          return MainShell(user: snap.data!);
        }
        return SplashView(
          pesan: snap.hasError
              ? 'Gagal memuat profil. Periksa koneksi.'
              : 'Menyiapkan akun...',
          keluar:
              snap.hasError || snap.connectionState == ConnectionState.active,
          onKeluar: () => AuthService.instance.logout(),
        );
      },
    );
  }
}
