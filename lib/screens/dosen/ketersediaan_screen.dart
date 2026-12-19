import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/ketersediaan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';

class _Hari {
  bool aktif = false;
  String mulai = '09:00';
  String selesai = '12:00';
}

/// "Atur ketersediaan": hari & jam rutin dosen bisa dibimbing.
class KetersediaanScreen extends StatefulWidget {
  const KetersediaanScreen({super.key, required this.user});
  final UserModel user;
  @override
  State<KetersediaanScreen> createState() => _KetersediaanScreenState();
}

class _KetersediaanScreenState extends State<KetersediaanScreen> {
  final Map<int, _Hari> _data = {for (var h = 1; h <= 7; h++) h: _Hari()};
  bool _siap = false;
  bool _menyimpan = false;
  String? _gagalMuat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _siap = false;
      _gagalMuat = null;
    });
    try {
      final list = await FirestoreService.instance
          .ketersediaan(widget.user.uid)
          .first
          .timeout(const Duration(seconds: 5));
      for (final k in list) {
        final h = _data[k.hari];
        if (h != null) {
          h.aktif = k.aktif;
          h.mulai = k.jamMulai;
          h.selesai = k.jamSelesai;
        }
      }
    } on TimeoutException {
      _gagalMuat = 'Memuat ketersediaan terlalu lama. Periksa koneksi Anda.';
    } on FirebaseException catch (e) {
      _gagalMuat =
          'Ketersediaan gagal dimuat (${e.code}). Periksa akses Firebase Anda.';
    }
    if (mounted) setState(() => _siap = true);
  }

  Future<void> _ubah(int hari) async {
    final h = _data[hari]!;
    final mulai = await showTimePicker(
      context: context,
      initialTime: parseJam(h.mulai),
      helpText: 'Jam mulai ${hariNama[hari]}',
    );
    if (mulai == null || !mounted) return;
    final selesai = await showTimePicker(
      context: context,
      initialTime: parseJam(h.selesai),
      helpText: 'Jam selesai ${hariNama[hari]}',
    );
    if (selesai == null) return;
    setState(() {
      h.mulai = formatJam(mulai);
      h.selesai = formatJam(selesai);
    });
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final list = <Ketersediaan>[];
    for (final e in _data.entries) {
      final h = e.value;
      if (h.aktif &&
          menitDariJam(h.selesai) - menitDariJam(h.mulai) < durasiBimbingan) {
        showSnack(
          'Jam ${hariNama[e.key]} minimal $durasiBimbingan menit.',
          warna: warnaGagal,
        );
        return;
      }
      list.add(
        Ketersediaan(
          dosenId: widget.user.uid,
          hari: e.key,
          jamMulai: h.mulai,
          jamSelesai: h.selesai,
          aktif: h.aktif,
        ),
      );
    }
    setState(() => _menyimpan = true);
    try {
      await FirestoreService.instance.simpanKetersediaan(list);
      if (mounted) showSnack('Ketersediaan berhasil disimpan.');
    } on FirebaseException catch (e) {
      if (mounted) {
        showSnack(
          'Ketersediaan gagal disimpan (${e.code}). Periksa koneksi dan aturan Firebase.',
          warna: warnaGagal,
        );
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atur ketersediaan')),
      body: !_siap
          ? const Padding(padding: EdgeInsets.all(16), child: SkeletonList())
          : _gagalMuat != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ErrorView(text: _gagalMuat!),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _muat,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Atur jam bimbingan rutin setiap minggu. Durasi setiap sesi adalah $durasiBimbingan menit.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.teksRedup,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var hari = 1; hari <= 7; hari++) _baris(hari),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _menyimpan ? null : _simpan,
                      child: _menyimpan
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Simpan'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _baris(int hari) {
    final h = _data[hari]!;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hariNama[hari],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  h.aktif ? '${h.mulai} – ${h.selesai}' : 'Tidak tersedia',
                  style: TextStyle(
                    fontSize: 12,
                    color: h.aktif ? AppColors.primary : AppColors.teksRedup,
                  ),
                ),
              ],
            ),
          ),
          if (h.aktif)
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: () => _ubah(hari),
            ),
          Switch(value: h.aktif, onChanged: (v) => setState(() => h.aktif = v)),
        ],
      ),
    );
  }
}
