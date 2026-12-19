import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/progres_skripsi_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key, required this.user});
  final UserModel user;

  Widget _baris(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l,
          style: const TextStyle(fontSize: 11, color: AppColors.teksRedup),
        ),
        Text(
          v.isEmpty ? '-' : v,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );

  Future<void> _keluar(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ya == true) await AuthService.instance.logout();
  }

  Future<void> _ubahKampus(BuildContext context) async {
    final controller = TextEditingController(text: user.kampus);
    final formKey = GlobalKey<FormState>();
    try {
      final kampus = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ubah kampus'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama kampus wajib diisi.'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Nama kampus',
                hintText: 'Contoh: Universitas ...',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, controller.text.trim());
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      );
      if (kampus == null) return;
      await AuthService.instance.perbaruiKampus(kampus);
      if (context.mounted) showSnack('Kampus berhasil diperbarui.');
    } on AuthGagal catch (e) {
      if (context.mounted) showSnack(e.pesan, warna: warnaGagal);
    } finally {
      controller.dispose();
    }
  }

  Future<void> _simpanStatusBab(
    BuildContext context,
    int bab,
    StatusBab status,
  ) async {
    try {
      await FirestoreService.instance.simpanStatusBab(user.uid, bab, status);
      if (context.mounted) showSnack('Progres Bab $bab diperbarui.');
    } on FirebaseException catch (e) {
      if (context.mounted) {
        showSnack(
          'Progres gagal disimpan ke Firebase (${e.code}).',
          warna: warnaGagal,
        );
      }
    }
  }

  Future<void> _ubahTarget(BuildContext context, DateTime? saatIni) async {
    final hariIni = hanyaTanggal(DateTime.now());
    final target = await showDatePicker(
      context: context,
      initialDate: saatIni ?? hariIni,
      firstDate: hariIni,
      lastDate: DateTime(hariIni.year + 5),
      helpText: 'Pilih target selesai skripsi',
    );
    if (target == null || !context.mounted) return;
    try {
      await FirestoreService.instance.simpanTargetSelesai(user.uid, target);
      if (context.mounted) showSnack('Target selesai diperbarui.');
    } on FirebaseException catch (e) {
      if (context.mounted) {
        showSnack(
          'Target gagal disimpan ke Firebase (${e.code}).',
          warna: warnaGagal,
        );
      }
    }
  }

  Color _warnaStatusBab(StatusBab status) => switch (status) {
    StatusBab.belumDimulai => AppColors.border,
    StatusBab.dikerjakan => AppColors.biruMuda,
    StatusBab.revisi => AppColors.peach,
    StatusBab.selesai => AppColors.mint,
  };

  IconData _ikonStatusBab(StatusBab status) => switch (status) {
    StatusBab.belumDimulai => Icons.radio_button_unchecked_rounded,
    StatusBab.dikerjakan => Icons.edit_outlined,
    StatusBab.revisi => Icons.refresh_rounded,
    StatusBab.selesai => Icons.check_rounded,
  };

  Widget _barisBab(BuildContext context, ProgresSkripsi progres, int bab) {
    final status = progres.bab[bab] ?? StatusBab.belumDimulai;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _warnaStatusBab(status),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _ikonStatusBab(status),
              size: 17,
              color: AppColors.teks,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bab $bab',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          PopupMenuButton<StatusBab>(
            tooltip: 'Ubah status Bab $bab',
            onSelected: (value) => _simpanStatusBab(context, bab, value),
            itemBuilder: (context) => StatusBab.values
                .map(
                  (value) => PopupMenuItem(
                    value: value,
                    child: Row(
                      children: [
                        Icon(
                          _ikonStatusBab(value),
                          size: 17,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 9),
                        Text(value.label),
                      ],
                    ),
                  ),
                )
                .toList(),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 148),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: _warnaStatusBab(status),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      status.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.expand_more_rounded, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panelProgres(BuildContext context) => StreamBuilder<ProgresSkripsi?>(
    stream: FirestoreService.instance.progresSkripsi(user.uid),
    builder: (context, snap) {
      if (snap.hasError) {
        return const ErrorView(
          text: 'Progres skripsi gagal dimuat dari Firebase.',
        );
      }
      if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: SkeletonList(count: 1),
        );
      }
      final progres = snap.data ?? ProgresSkripsi.baru(user.uid);
      final persen = (progres.persentase * 100).round();
      return AppCard(
        color: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Bab tugas akhir',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '$persen%',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${progres.jumlahSelesai} dari 3 bab selesai',
              style: const TextStyle(color: AppColors.teksRedup, fontSize: 11),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progres.persentase,
                minHeight: 7,
                color: AppColors.mintGelap,
                backgroundColor: AppColors.border,
              ),
            ),
            for (var bab = 1; bab <= 3; bab++) _barisBab(context, progres, bab),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            Row(
              children: [
                const Icon(
                  Icons.flag_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    progres.targetSelesai == null
                        ? 'Target selesai belum diatur'
                        : 'Target: ${formatTanggalSingkat(progres.targetSelesai!)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.teksRedup,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _ubahTarget(context, progres.targetSelesai),
                  child: Text(progres.targetSelesai == null ? 'Atur' : 'Ubah'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final dosen = user.isDosen;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Avatar(inisial(user.nama), size: 62),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.nama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                dosen ? 'Dosen pembimbing' : 'Mahasiswa',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              user.kampus.isEmpty
                                  ? 'Kampus belum diatur'
                                  : user.kampus,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.teksRedup,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionTitle('Data akademik'),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _baris(dosen ? 'NIP' : 'NIM', user.nomorInduk),
                      _baris('Email kampus', user.email),
                      _baris('Kampus', user.kampus),
                      _baris('Program studi', user.prodi),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _ubahKampus(context),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Ubah kampus'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!dosen) ...[
                  const SectionTitle('Progres skripsi'),
                  _panelProgres(context),
                  const SectionTitle('Tugas akhir'),
                  AppCard(
                    color: AppColors.peach,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _baris('Judul skripsi', user.judulTa ?? ''),
                        _baris(
                          'Dosen pembimbing',
                          user.dosenPembimbingNama ?? '',
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextButton.icon(
              onPressed: () => _keluar(context),
              icon: const Icon(Icons.logout, color: AppColors.danger, size: 18),
              label: const Text(
                'Keluar',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
