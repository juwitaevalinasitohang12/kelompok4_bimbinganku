import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';

void aksiSetujui(Bimbingan b) {
  runWrite(FirestoreService.instance.setujui(b),
      gagal: 'Gagal menyetujui pengajuan.');
  showSnack('Pengajuan ${b.topik} disetujui.', warna: warnaSukses);
}

/// Dialog "Tolak pengajuan?" dengan alasan opsional. true bila jadi ditolak.
Future<bool> aksiTolak(BuildContext context, Bimbingan b) async {
  final ctrl = TextEditingController();
  final alasan = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Tolak pengajuan?'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text(
            'Beri alasan agar mahasiswa dapat menyesuaikan pengajuan berikutnya.',
            style: TextStyle(fontSize: 13, color: AppColors.teksRedup)),
        const SizedBox(height: 12),
        Align(
            alignment: Alignment.centerLeft,
            child: Text('Alasan penolakan (opsional)',
                style: Theme.of(c).textTheme.labelMedium)),
        const SizedBox(height: 4),
        TextField(controller: ctrl, maxLines: 3),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: TextButton(
              onPressed: () => Navigator.pop(c, ctrl.text.trim()),
              child: const Text('Tolak pengajuan',
                  style: TextStyle(color: AppColors.danger))),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Kembali')),
        ),
      ]),
    ),
  );
  ctrl.dispose();
  if (alasan == null) return false;
  runWrite(FirestoreService.instance.tolak(b, alasan),
      gagal: 'Gagal menolak pengajuan.');
  showSnack('Pengajuan ${b.topik} ditolak.', warna: warnaGagal);
  return true;
}
