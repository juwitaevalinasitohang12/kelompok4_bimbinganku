import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/bimbingan_card.dart';
import '../../widgets/common.dart';

class DaftarBimbinganScreen extends StatefulWidget {
  const DaftarBimbinganScreen({super.key, required this.user});
  final UserModel user;

  @override
  State<DaftarBimbinganScreen> createState() => _DaftarBimbinganScreenState();
}

class _DaftarBimbinganScreenState extends State<DaftarBimbinganScreen> {
  late final Stream<List<Bimbingan>> _stream = FirestoreService.instance
      .bimbinganUntuk(widget.user);
  DateTime _tanggalDipilih = hanyaTanggal(DateTime.now());

  void _geserMinggu(int jumlah) => setState(() {
    _tanggalDipilih = _tanggalDipilih.add(Duration(days: jumlah * 7));
  });

  Widget _pilihHari(DateTime tanggal) {
    final dipilih = tanggalKey(tanggal) == tanggalKey(_tanggalDipilih);
    final hariIni = tanggalKey(tanggal) == tanggalKey(DateTime.now());
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      selected: dipilih,
      label: formatTanggalSingkat(tanggal),
      child: GestureDetector(
        onTap: () => setState(() => _tanggalDipilih = tanggal),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 150),
          width: 48,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: dipilih
                ? AppColors.primary
                : hariIni
                ? AppColors.mint
                : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: dipilih ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('EEE', 'id_ID').format(tanggal).toUpperCase(),
                style: TextStyle(
                  color: dipilih ? Colors.white : AppColors.teksRedup,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${tanggal.day}',
                style: TextStyle(
                  color: dipilih ? Colors.white : AppColors.teks,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kosong(String pesan, {IconData icon = Icons.event_busy_outlined}) =>
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 19, color: AppColors.mintGelap),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                pesan,
                style: const TextStyle(
                  color: AppColors.teksRedup,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _isi(List<Bimbingan> semua) {
    final awalMingguIni = awalMinggu(_tanggalDipilih);
    final jadwal =
        semua
            .where(
              (b) =>
                  b.status == StatusBimbingan.disetujui &&
                  tanggalKey(b.tanggal) == tanggalKey(_tanggalDipilih),
            )
            .toList()
          ..sort(Bimbingan.urutJadwal);
    final menunggu =
        semua
            .where(
              (b) =>
                  b.status == StatusBimbingan.diajukan ||
                  b.status == StatusBimbingan.diusulkanUlang,
            )
            .toList()
          ..sort(Bimbingan.urutTerbaru);
    final riwayat =
        semua
            .where(
              (b) =>
                  b.status == StatusBimbingan.selesai ||
                  b.status == StatusBimbingan.ditolak ||
                  b.status == StatusBimbingan.dibatalkan,
            )
            .toList()
          ..sort(Bimbingan.urutTerbaru);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Text(
          'Jadwal dan kabar bimbinganmu.',
          style: const TextStyle(color: AppColors.teksRedup, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pilih tanggal',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: 'Minggu sebelumnya',
              visualDensity: VisualDensity.compact,
              onPressed: () => _geserMinggu(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              DateFormat('MMMM y', 'id_ID').format(awalMingguIni),
              style: const TextStyle(
                color: AppColors.teksRedup,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              tooltip: 'Minggu berikutnya',
              visualDensity: VisualDensity.compact,
              onPressed: () => _geserMinggu(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 66,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var hari = 0; hari < 7; hari++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _pilihHari(awalMingguIni.add(Duration(days: hari))),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Jadwal mendatang'),
        if (jadwal.isEmpty)
          _kosong(
            'Tidak ada bimbingan terjadwal pada ${formatTanggalSingkat(_tanggalDipilih)}.',
          )
        else
          ...jadwal.map(
            (b) => BimbinganCard(b: b, user: widget.user, sorot: true),
          ),
        SectionTitle('Menunggu respons'),
        if (menunggu.isEmpty)
          _kosong(
            'Pengajuan baru akan muncul di sini setelah dikirim.',
            icon: Icons.mark_email_read_outlined,
          )
        else
          ...menunggu.map((b) => BimbinganCard(b: b, user: widget.user)),
        SectionTitle('Riwayat bimbingan'),
        if (riwayat.isEmpty)
          _kosong(
            'Sesi yang selesai atau dibatalkan akan tersimpan di sini.',
            icon: Icons.history_rounded,
          )
        else
          ...riwayat.map((b) => BimbinganCard(b: b, user: widget.user)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Jadwal bimbingan'),
      actions: [
        IconButton(
          tooltip: 'Kembali ke hari ini',
          onPressed: () =>
              setState(() => _tanggalDipilih = hanyaTanggal(DateTime.now())),
          icon: const Icon(Icons.today_rounded),
        ),
      ],
    ),
    body: StreamBuilder<List<Bimbingan>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const ErrorView(
            text: 'Jadwal gagal dimuat dari Firebase. Periksa koneksi.',
          );
        }
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: SkeletonList(count: 3),
          );
        }
        return _isi(snap.data!);
      },
    ),
  );
}
