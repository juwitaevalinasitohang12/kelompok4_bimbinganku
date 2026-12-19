import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';

class LupaSandiScreen extends StatefulWidget {
  const LupaSandiScreen({super.key});
  @override
  State<LupaSandiScreen> createState() => _LupaSandiScreenState();
}

class _LupaSandiScreenState extends State<LupaSandiScreen> {
  final _email = TextEditingController();
  bool _loading = false;
  bool _terkirim = false;

  Future<void> _kirim() async {
    if (!_email.text.contains('@')) {
      showSnack('Masukkan email kampus yang valid.', warna: warnaGagal);
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.instance.kirimResetSandi(_email.text);
      if (mounted) setState(() => _terkirim = true);
    } on AuthGagal catch (e) {
      showSnack(e.pesan, warna: warnaGagal);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_terkirim ? 'Tautan berhasil dikirim' : 'Lupa kata sandi',
              style: const TextStyle(fontSize: 18))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _terkirim ? _sukses() : _form(),
      ),
    );
  }

  Widget _form() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.key_outlined, color: AppColors.primary, size: 32),
        const SizedBox(height: 10),
        const Text('Atur ulang kata sandi Anda',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text(
            'Masukkan email kampus yang terdaftar. Kami akan mengirimkan tautan untuk membuat kata sandi baru.',
            style: TextStyle(fontSize: 12, color: AppColors.teksRedup)),
        const SizedBox(height: 16),
        const Text('Email kampus', style: TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        TextField(
            controller: _email, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
              onPressed: _loading ? null : _kirim,
              child: const Text('Kirim tautan')),
        ),
        Center(
            child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kembali ke login'))),
      ]);

  Widget _sukses() => AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                    color: AppColors.biruMuda, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              const Text('Tautan berhasil dikirim',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              const Text('Tautan pengaturan ulang kata sandi telah dikirim ke',
                  style: TextStyle(fontSize: 12, color: AppColors.teksRedup)),
              Text(_email.text.trim(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text(
                  'Silakan periksa kotak masuk atau folder spam Anda. Tautan berlaku untuk waktu terbatas.',
                  style: TextStyle(fontSize: 12, color: AppColors.teksRedup)),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Kembali ke login')),
              ),
            ]),
      );
}
