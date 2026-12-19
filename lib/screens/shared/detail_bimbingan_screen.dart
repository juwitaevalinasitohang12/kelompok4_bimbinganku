import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../models/pesan_bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';
import '../../widgets/status_badge.dart';
import '../dosen/usulkan_waktu_screen.dart';
import 'aksi_dosen.dart';
import 'chat_bimbingan_screen.dart';

class DetailBimbinganScreen extends StatefulWidget {
  const DetailBimbinganScreen({
    super.key,
    required this.id,
    required this.user,
  });
  final String id;
  final UserModel user;
  @override
  State<DetailBimbinganScreen> createState() => _DetailBimbinganScreenState();
}

class _DetailBimbinganScreenState extends State<DetailBimbinganScreen> {
  late final Stream<Bimbingan?> _stream = FirestoreService.instance.detail(
    widget.id,
  );
  final _svc = FirestoreService.instance;

  bool get _dosen => widget.user.isDosen;

  Future<void> _batalkan(Bimbingan b) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.schedule, color: AppColors.primary),
        title: const Text('Batalkan pengajuan?'),
        content: Text(
          'Pengajuan ${b.topik} akan dibatalkan. Anda dapat mengajukan jadwal baru lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    Navigator.of(context).pop();
    runWrite(_svc.batalkan(b), gagal: 'Gagal membatalkan pengajuan.');
    showSnack('Pengajuan berhasil dibatalkan.');
  }

  Widget _tombolDosen(Bimbingan b) {
    if (b.status == StatusBimbingan.diajukan) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final ok = await aksiTolak(context, b);
                    if (ok && mounted) Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Tolak',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 44,
                  child: FilledButton(
                    onPressed: () {
                      aksiSetujui(b);
                      Navigator.of(context).pop();
                    },
                    child: const Text('Setuju'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => UsulkanWaktuScreen(bimbingan: b),
                ),
              ),
              child: const Text('Usulkan waktu lain'),
            ),
          ),
        ],
      );
    }
    if (b.status == StatusBimbingan.disetujui) {
      return SizedBox(
        width: double.infinity,
        height: 44,
        child: FilledButton(
          onPressed: () {
            runWrite(_svc.tandaiSelesai(b));
            showSnack('Bimbingan ditandai selesai.', warna: warnaSukses);
          },
          child: const Text('Tandai selesai'),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _tombolMahasiswa(Bimbingan b) {
    if (b.status == StatusBimbingan.diajukan) {
      return Center(
        child: TextButton(
          onPressed: () => _batalkan(b),
          child: const Text(
            'Batalkan pengajuan',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      );
    }
    if (b.status == StatusBimbingan.diusulkanUlang) {
      return Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () {
                runWrite(_svc.tolakUsulan(b));
                Navigator.of(context).pop();
                showSnack('Usulan waktu ditolak.');
              },
              child: const Text(
                'Tolak usulan',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: () {
                  runWrite(_svc.terimaUsulan(b));
                  showSnack('Usulan waktu diterima.', warna: warnaSukses);
                },
                child: const Text('Terima usulan'),
              ),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _timeline(List<RiwayatStatus> riwayat) {
    final list = riwayat.toList()..sort((a, b) => b.waktu.compareTo(a.waktu));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < list.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                child: Column(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: i == 0 ? AppColors.primary : AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == 0 ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: i == 0
                          ? const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    if (i < list.length - 1)
                      Container(width: 2, height: 30, color: AppColors.border),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        list[i].label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatWaktuLengkap(list[i].waktu),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.teksRedup,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _judul(String t) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      t,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );

  Widget _panelPesan(Bimbingan b) => StreamBuilder<List<PesanBimbingan>>(
    stream: _svc.pesanUntuk(b.id),
    builder: (context, snap) {
      if (snap.hasError) {
        return const AppCard(
          color: AppColors.coral,
          child: Text(
            'Percakapan gagal dimuat. Periksa aturan Firebase.',
            style: TextStyle(fontSize: 12, color: AppColors.danger),
          ),
        );
      }
      if (!snap.hasData) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: SkeletonList(count: 1),
        );
      }

      final messages = snap.data!;
      final terakhir = messages.isEmpty ? null : messages.first;
      PesanBimbingan? lampiran;
      for (final pesan in messages) {
        if (pesan.memilikiLampiran) {
          lampiran = pesan;
          break;
        }
      }

      return AppCard(
        color: AppColors.lavender,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (terakhir == null)
              const Text(
                'Belum ada pesan. Mulai percakapan tentang bimbingan ini.',
                style: TextStyle(
                  color: AppColors.teksRedup,
                  fontSize: 12,
                  height: 1.4,
                ),
              )
            else ...[
              Text(
                terakhir.senderNama,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                terakhir.text.isEmpty ? 'Mengirim lampiran' : terakhir.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, height: 1.4),
              ),
            ],
            if (lampiran != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      lampiran.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        ChatBimbinganScreen(bimbingan: b, user: widget.user),
                  ),
                ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: Text(_dosen ? 'Hubungi mahasiswa' : 'Hubungi dosen'),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _isi(Bimbingan b) {
    final statusStyle = styleStatus(b.status);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: statusStyle.bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(statusStyle.icon, color: statusStyle.fg, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.status.label,
                      style: TextStyle(
                        color: statusStyle.fg,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      b.topik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.teks,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (b.menungguKoneksi) ...[
          const SizedBox(height: 9),
          StatusBadge(b.status, menungguKoneksi: true),
        ],
        if (_dosen) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.mahasiswaNama,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'NIM ${b.mahasiswaNim} · ${b.mahasiswaProdi}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.teksRedup,
                  ),
                ),
                if (b.judulTa.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      b.judulTa,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          AppCard(
            child: Column(
              children: [
                InfoBaris(Icons.event, formatTanggalSingkat(b.tanggal)),
                InfoBaris(Icons.schedule, '${b.rentangJam} WIB'),
                InfoBaris(Icons.place_outlined, b.ruang),
              ],
            ),
          ),
        ] else
          AppCard(
            child: Column(
              children: [
                InfoBaris(Icons.person_outline, b.dosenNama),
                InfoBaris(Icons.event, formatTanggalSingkat(b.tanggal)),
                InfoBaris(Icons.schedule, '${b.rentangJam} WIB'),
                InfoBaris(Icons.place_outlined, b.ruang),
              ],
            ),
          ),
        _judul(_dosen ? 'Catatan mahasiswa' : 'Catatan'),
        Text(
          b.catatan.isEmpty ? 'Tidak ada catatan.' : b.catatan,
          style: const TextStyle(fontSize: 13, color: AppColors.teksRedup),
        ),
        if (b.status == StatusBimbingan.ditolak && b.alasan.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppCard(
            color: AppColors.coral,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alasan penolakan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(b.alasan, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
        if (b.status == StatusBimbingan.diusulkanUlang &&
            b.pesanDosen.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppCard(
            color: AppColors.biruMuda,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesan dari dosen',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(b.pesanDosen, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
        _judul('Pesan & Catatan'),
        _panelPesan(b),
        _judul('Riwayat status'),
        _timeline(b.riwayat),
        if (_dosen)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Diajukan pada ${formatWaktuLengkap(b.waktuDibuat)}',
              style: const TextStyle(fontSize: 11, color: AppColors.teksRedup),
            ),
          ),
        const SizedBox(height: 8),
        _dosen ? _tombolDosen(b) : _tombolMahasiswa(b),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _dosen ? 'Detail pengajuan' : 'Detail bimbingan',
          style: const TextStyle(fontSize: 18),
        ),
      ),
      body: StreamBuilder<Bimbingan?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasData && snap.data != null) return _isi(snap.data!);
          if (snap.hasError) return const ErrorView();
          if (snap.connectionState == ConnectionState.active) {
            return const EmptyView('Data bimbingan tidak ditemukan.');
          }
          return const Padding(
            padding: EdgeInsets.all(16),
            child: SkeletonList(count: 2),
          );
        },
      ),
    );
  }
}
