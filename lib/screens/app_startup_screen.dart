import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'auth_gate.dart';

class AppStartupScreen extends StatefulWidget {
  const AppStartupScreen({super.key});

  @override
  State<AppStartupScreen> createState() => _AppStartupScreenState();
}

class _AppStartupScreenState extends State<AppStartupScreen> {
  late final Stream<User?> _authStream = AuthService.instance.authState;
  User? _user;
  bool _authReady = false;

  @override
  void initState() {
    super.initState();
    _authStream.listen((user) {
      if (!mounted) return;
      setState(() {
        _user = user;
        _authReady = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan splash minimal terlebih dahulu agar tidak tiba-tiba,
    // baru pindah ke AuthGate setelah auth state siap.
    if (!_authReady) {
      return const SplashLoader(
        key: ValueKey('splash-loader'),
        pesan: 'Memuat BimbinganKu...',
        logoSize: 240,
      );
    }
    return AuthGate(initialUser: _user, key: const ValueKey('auth-gate'));
  }
}
