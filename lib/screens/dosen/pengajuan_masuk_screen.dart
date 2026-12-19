import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/bimbingan_tabs.dart';

class PengajuanMasukScreen extends StatefulWidget {
  const PengajuanMasukScreen({super.key, required this.user});
  final UserModel user;
  @override
  State<PengajuanMasukScreen> createState() => _PengajuanMasukScreenState();
}

class _PengajuanMasukScreenState extends State<PengajuanMasukScreen> {
  late final Stream<List<Bimbingan>> _stream =
      FirestoreService.instance.bimbinganUntuk(widget.user);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Pengajuan masuk', style: TextStyle(fontSize: 18))),
      body: BimbinganTabs(
        stream: _stream,
        user: widget.user,
        ringkasan: (all) {
          final m = all.where((b) => b.status == StatusBimbingan.diajukan).length;
          return '${all.length} pengajuan · $m menunggu respons';
        },
        tabs: [
          TabSpec('Semua', (b) => true, 'Belum ada pengajuan masuk.'),
          TabSpec('Menunggu', (b) => b.status == StatusBimbingan.diajukan,
              'Tidak Ada Menunggu Persetujuan Bimbingan'),
          TabSpec('Diusulkan ulang',
              (b) => b.status == StatusBimbingan.diusulkanUlang,
              'Tidak Ada Diusulkan Ulang'),
        ],
      ),
    );
  }
}
