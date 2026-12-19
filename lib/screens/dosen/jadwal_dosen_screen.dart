import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/bimbingan_card.dart';
import '../../widgets/common.dart';

/// "Jadwal saya": tampilan mingguan bimbingan yang sudah disetujui.
class JadwalDosenScreen extends StatefulWidget {
  const JadwalDosenScreen({super.key, required this.user});
  final UserModel user;
  @override
  State<JadwalDosenScreen> createState() => _JadwalDosenScreenState();
}

class _JadwalDosenScreenState extends State<JadwalDosenScreen> {
  late final Stream<List<Bimbingan>> _stream =
      FirestoreService.instance.bimbinganUntuk(widget.user);
  DateTime _awal = awalMinggu(DateTime.now());

  void _geser(int minggu) =>
      setState(() => _awal = _awal.add(Duration(days: 7 * minggu)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal saya')),
      body: Column(children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            IconButton(
                icon: const Icon(Icons.chevron_left), onPressed: () => _geser(-1)),
            Expanded(
                child: Center(
                    child: Text(formatRentangMinggu(_awal),
                        style: const TextStyle(fontWeight: FontWeight.w600)))),
            IconButton(
                icon: const Icon(Icons.chevron_right), onPressed: () => _geser(1)),
          ]),
        ),
        Expanded(
          child: StreamBuilder<List<Bimbingan>>(
            stream: _stream,
            builder: (context, snap) {
              if (!snap.hasData) {
                return snap.hasError
                    ? const ErrorView()
                    : const SingleChildScrollView(
                        padding: EdgeInsets.all(16), child: SkeletonList());
              }
              final akhir = _awal.add(const Duration(days: 7));
              final minggu = snap.data!
                  .where((b) =>
                      (b.status == StatusBimbingan.disetujui ||
                          b.status == StatusBimbingan.selesai) &&
                      !b.tanggal.isBefore(_awal) &&
                      b.tanggal.isBefore(akhir))
                  .toList()
                ..sort(Bimbingan.urutJadwal);
              final hariIni = hanyaTanggal(DateTime.now());
              return ListView(padding: const EdgeInsets.all(16), children: [
                Text('${minggu.length} bimbingan dijadwalkan minggu ini',
                    style: const TextStyle(fontSize: 12, color: AppColors.teksRedup)),
                const SizedBox(height: 8),
                for (var i = 0; i < 7; i++) ..._hari(
                    _awal.add(Duration(days: i)),
                    minggu
                        .where((b) =>
                            tanggalKey(b.tanggal) ==
                            tanggalKey(_awal.add(Duration(days: i))))
                        .toList(),
                    hariIni),
              ]);
            },
          ),
        ),
      ]),
    );
  }

  List<Widget> _hari(DateTime tgl, List<Bimbingan> items, DateTime hariIni) {
    final ini = tanggalKey(tgl) == tanggalKey(hariIni);
    final label = Text(formatHariTgl(tgl),
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ini ? AppColors.primary : AppColors.teks));
    if (items.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            SizedBox(width: 120, child: label),
            const Text('Tidak ada bimbingan',
                style: TextStyle(fontSize: 12, color: AppColors.teksRedup)),
          ]),
        ),
        const Divider(height: 1),
      ];
    }
    return [
      Padding(padding: const EdgeInsets.only(top: 10, bottom: 6), child: label),
      ...items.map((b) => BimbinganCard(b: b, user: widget.user, sorot: true)),
    ];
  }
}
