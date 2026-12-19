import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';
import '../../widgets/jam_picker.dart';

class UsulkanWaktuScreen extends StatefulWidget {
  const UsulkanWaktuScreen({super.key, required this.bimbingan});
  final Bimbingan bimbingan;
  @override
  State<UsulkanWaktuScreen> createState() => _UsulkanWaktuScreenState();
}

class _UsulkanWaktuScreenState extends State<UsulkanWaktuScreen> {
  final _pesan = TextEditingController();
  late DateTime _tanggal;
  String? _jam;

  @override
  void initState() {
    super.initState();
    final today = hanyaTanggal(DateTime.now());
    _tanggal = widget.bimbingan.tanggal.isBefore(today)
        ? today
        : widget.bimbingan.tanggal;
  }

  @override
  void dispose() {
    _pesan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final t = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: hanyaTanggal(now),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (t != null) {
      setState(() {
        _tanggal = hanyaTanggal(t);
        _jam = null;
      });
    }
  }

  Future<void> _kirim() async {
    final b = widget.bimbingan;
    try {
      await FirestoreService.instance
          .usulkanWaktuLain(b, _tanggal, _jam!, _pesan.text.trim());
    } catch (e) {
      if (!mounted) return;
      showSnack(
        e is StateError
            ? e.toString().replaceFirst('Bad state: ', '')
            : 'Usulan gagal dikirim. Periksa koneksi.',
        warna: warnaGagal,
      );
      return;
    }
    if (!mounted) return;
    // Kembali ke daftar pengajuan setelah transaksi berhasil.
    Navigator.of(context).pop();
    Navigator.of(context).pop();
    showSnack('Usulan waktu dikirim kepada mahasiswa.');
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bimbingan;
    return Scaffold(
      appBar: AppBar(
          title: const Text('Usulkan waktu lain', style: TextStyle(fontSize: 18))),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.topik,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text('${b.mahasiswaNama} · ${b.mahasiswaNim}',
                    style: const TextStyle(fontSize: 12, color: AppColors.teksRedup)),
                const SizedBox(height: 4),
                Text('Jadwal awal: ${b.jadwalSingkat}',
                    style: const TextStyle(fontSize: 11, color: AppColors.teksRedup)),
              ]),
            ),
            const Text('Tanggal baru',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 18)),
                child: Text(formatTanggal(_tanggal)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Pilih jam baru',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            JamPicker(
              dosenId: b.dosenId,
              tanggal: _tanggal,
              terpilih: _jam,
              onPilih: (j) => setState(() => _jam = j),
            ),
            const SizedBox(height: 16),
            const Text('Pesan untuk mahasiswa',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _pesan,
              maxLines: 4,
              maxLength: 300,
              decoration: const InputDecoration(
                  hintText: 'mis. Mohon pindah ke jam lain karena ada rapat.'),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
                onPressed: _jam == null ? null : _kirim,
                child: const Text('Kirim usulan')),
          ),
        ),
      ]),
    );
  }
}
