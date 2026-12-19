import 'package:flutter/material.dart';

import '../models/ketersediaan_model.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import 'common.dart';

/// Chip jam (sesi 30 menit) berdasarkan ketersediaan dosen pada tanggal tertentu.
/// Jam yang sudah terisi tidak bisa dipilih.
class JamPicker extends StatefulWidget {
  const JamPicker({
    super.key,
    required this.dosenId,
    required this.tanggal,
    required this.terpilih,
    required this.onPilih,
  });
  final String dosenId;
  final DateTime tanggal;
  final String? terpilih;
  final ValueChanged<String> onPilih;

  @override
  State<JamPicker> createState() => _JamPickerState();
}

class _JamPickerState extends State<JamPicker> {
  late Stream<List<Ketersediaan>> _ks;
  late Stream<Set<String>> _terisi;

  void _init() {
    _ks = FirestoreService.instance.ketersediaan(widget.dosenId);
    _terisi = FirestoreService.instance.slotTerisi(
      widget.dosenId,
      widget.tanggal,
    );
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(JamPicker old) {
    super.didUpdateWidget(old);
    if (old.dosenId != widget.dosenId ||
        tanggalKey(old.tanggal) != tanggalKey(widget.tanggal)) {
      _init();
    }
  }

  Widget _legend(Color c, String t, {bool border = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(3),
          border: border ? Border.all(color: AppColors.borderStrong) : null,
        ),
      ),
      const SizedBox(width: 5),
      Text(
        t,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.teksRedup,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Ketersediaan>>(
      stream: _ks,
      builder: (context, ks) {
        if (!ks.hasData) {
          return ks.hasError ? const ErrorView() : const SkeletonList(count: 1);
        }
        final hari = ks.data!
            .where((k) => k.aktif && k.hari == widget.tanggal.weekday)
            .toList();
        if (hari.isEmpty) {
          return AppCard(
            color: AppColors.surfaceMuted,
            child: Text(
              'Dosen belum membuka jadwal pada hari ${hariNama[widget.tanggal.weekday]}.',
              style: const TextStyle(color: AppColors.teksRedup, fontSize: 13),
            ),
          );
        }
        return StreamBuilder<Set<String>>(
          stream: _terisi,
          builder: (context, ts) {
            if (!ts.hasData && !ts.hasError) {
              return const SkeletonList(count: 1);
            }
            final terisi = ts.data ?? <String>{};
            final slots = <String>[];
            for (final k in hari) {
              slots.addAll(buatSlot(k.jamMulai, k.jamSelesai));
            }
            slots.sort();
            final now = DateTime.now();
            final hariIni = tanggalKey(widget.tanggal) == tanggalKey(now);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((j) {
                    final penuh = terisi.contains(j);
                    final lewat =
                        hariIni &&
                        menitDariJam(j) <= now.hour * 60 + now.minute;
                    final bisa = !penuh && !lewat;
                    final selected = widget.terpilih == j;
                    return ChoiceChip(
                      label: Text(
                        '$j–${jamSelesaiSlot(j)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: !bisa
                              ? AppColors.teksHalus
                              : selected
                              ? Colors.white
                              : AppColors.teks,
                        ),
                      ),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: bisa
                          ? AppColors.surface
                          : AppColors.surfaceMuted,
                      side: BorderSide(
                        color: selected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      onSelected: bisa ? (_) => widget.onPilih(j) : null,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _legend(AppColors.surface, 'Tersedia', border: true),
                    const SizedBox(width: 14),
                    _legend(AppColors.primary, 'Dipilih'),
                    const SizedBox(width: 14),
                    _legend(AppColors.surfaceMuted, 'Penuh', border: true),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}
