import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({
    super.key,
    required this.peran,
    required this.nama,
    required this.nomor,
    required this.email,
    required this.kampus,
  });
  final Peran peran;
  final String nama;
  final String nomor;
  final String email;
  final String kampus;

  Widget _baris(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(
          l,
          style: const TextStyle(fontSize: 12, color: AppColors.teksRedup),
        ),
        const Spacer(),
        Text(
          v,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final dosen = peran == Peran.dosen;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Pendaftaran berhasil',
          style: TextStyle(fontSize: 16),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.biruMuda,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pendaftaran berhasil',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'Akun Anda telah berhasil dibuat. Silakan masuk untuk mulai mengelola bimbingan.',
                style: TextStyle(fontSize: 12, color: AppColors.teksRedup),
              ),
              const SizedBox(height: 12),
              _baris('Nama lengkap', nama),
              _baris(dosen ? 'NIP' : 'NIM', nomor),
              _baris('Email kampus', email),
              _baris('Kampus', kampus),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => LoginScreen(peran: peran),
                    ),
                    (r) => r.isFirst,
                  ),
                  child: const Text('Masuk sekarang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
