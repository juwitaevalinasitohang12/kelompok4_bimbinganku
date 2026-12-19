import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/bimbingan_card.dart';
import '../../widgets/common.dart';
import '../../widgets/dashboard_header.dart';
import '../shared/aksi_dosen.dart';
import 'pengajuan_masuk_screen.dart';

class BerandaDosen extends StatefulWidget {
  const BerandaDosen({super.key, required this.user, required this.onKeJadwal});
  final UserModel user;
  final VoidCallback onKeJadwal;
  @override
  State<BerandaDosen> createState() => _BerandaDosenState();
}

class _BerandaDosenState extends State<BerandaDosen> {
  late final Stream<List<Bimbingan>> _stream = FirestoreService.instance
      .bimbinganUntuk(widget.user);

  Widget _stat(IconData icon, int n, String label, Color bg) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            '$n',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.teksRedup),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            DashboardHeader(
              user: u,
              subtitle: 'Siap mendampingi langkah mahasiswa hari ini?',
              actionTooltip: 'Pengajuan masuk',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PengajuanMasukScreen(user: u),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Bimbingan>>(
                stream: _stream,
                builder: (context, snap) {
                  if (snap.hasError) return const ErrorView();
                  if (!snap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: SkeletonList(count: 2),
                    );
                  }
                  final all = snap.data!;
                  final awal = awalMinggu(DateTime.now());
                  final akhir = awal.add(const Duration(days: 7));
                  final menunggu =
                      all
                          .where((b) => b.status == StatusBimbingan.diajukan)
                          .toList()
                        ..sort(Bimbingan.urutTerbaru);
                  final mingguIni =
                      all
                          .where(
                            (b) =>
                                b.status == StatusBimbingan.disetujui &&
                                !b.tanggal.isBefore(awal) &&
                                b.tanggal.isBefore(akhir),
                          )
                          .toList()
                        ..sort(Bimbingan.urutJadwal);
                  Bimbingan? berikut;
                  for (final b in mingguIni) {
                    if (b.mulaiAt.isAfter(DateTime.now())) {
                      berikut = b;
                      break;
                    }
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                    children: [
                      Row(
                        children: [
                          _stat(
                            Icons.schedule_rounded,
                            menunggu.length,
                            'Menunggu',
                            AppColors.peach,
                          ),
                          const SizedBox(width: 10),
                          _stat(
                            Icons.calendar_today_outlined,
                            mingguIni.length,
                            'Minggu ini',
                            AppColors.mint,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SectionTitle(
                        'Pengajuan masuk',
                        aksi: 'Lihat semua ↗',
                        onAksi: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PengajuanMasukScreen(user: u),
                          ),
                        ),
                      ),
                      if (menunggu.isEmpty)
                        const AppCard(
                          child: Text(
                            'Tidak ada pengajuan yang menunggu.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.teksRedup,
                            ),
                          ),
                        )
                      else
                        ...menunggu
                            .take(3)
                            .map(
                              (b) => BimbinganCard(
                                b: b,
                                user: u,
                                aksi: Row(
                                  children: [
                                    Expanded(
                                      child: TextButton(
                                        onPressed: () => aksiTolak(context, b),
                                        child: const Text(
                                          'Tolak',
                                          style: TextStyle(
                                            color: AppColors.danger,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () => aksiSetujui(b),
                                        child: const Text('Setujui'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      const SizedBox(height: 4),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onKeJadwal,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            child: Text(
                              'Minggu ini: ${formatRentangMinggu(awal)}\n'
                              '${mingguIni.length} sesi dikonfirmasi'
                              '${berikut != null ? '. Berikutnya: ${formatHariTgl(berikut.tanggal)}, ${berikut.jamMulai}' : ''}.',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.teksRedup,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
