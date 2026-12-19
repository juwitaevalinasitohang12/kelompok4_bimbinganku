import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';
import '../../widgets/jam_picker.dart';

/// Wizard 4 langkah: dosen -> tanggal & jam -> topik & catatan -> ringkasan.
class AjukanBimbinganScreen extends StatefulWidget {
  const AjukanBimbinganScreen({super.key, required this.user});
  final UserModel user;
  @override
  State<AjukanBimbinganScreen> createState() => _AjukanBimbinganScreenState();
}

class _AjukanBimbinganScreenState extends State<AjukanBimbinganScreen> {
  static const _judulLangkah = [
    'Dosen pembimbing',
    'Tanggal & waktu',
    'Topik & catatan',
    'Pengajuan',
  ];
  static const _pesanKonflik = 'Jadwal sudah terisi. Silakan pilih jam lain.';

  late final Stream<List<UserModel>> _dosenStream = FirestoreService.instance
      .daftarDosen();
  List<UserModel> _dosenList = [];
  final _topik = TextEditingController();
  final _catatan = TextEditingController();

  int _langkah = 1;
  String? _dosenId;
  DateTime _tanggal = hanyaTanggal(DateTime.now());
  String? _jam;
  bool _kirim = false;
  String? _konflik;

  @override
  void initState() {
    super.initState();
    _dosenId = widget.user.dosenPembimbingId;
  }

  @override
  void dispose() {
    _topik.dispose();
    _catatan.dispose();
    super.dispose();
  }

  UserModel? get _dosen {
    for (final d in _dosenList) {
      if (d.uid == _dosenId) return d;
    }
    return null;
  }

  String get _namaDosen =>
      _dosen?.nama ?? widget.user.dosenPembimbingNama ?? '';

  bool get _bisaLanjut {
    switch (_langkah) {
      case 1:
        return _dosen != null;
      case 2:
        return _jam != null && _konflik == null;
      case 3:
        return _topik.text.trim().isNotEmpty;
      default:
        return !_kirim;
    }
  }

  void _lanjut() {
    if (_langkah < 4) {
      setState(() => _langkah++);
    } else {
      _kirimPengajuan();
    }
  }

  void _kembali() {
    if (_langkah > 1) {
      setState(() => _langkah--);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _kirimPengajuan() async {
    final u = widget.user;
    final b = Bimbingan(
      id: '',
      mahasiswaId: u.uid,
      mahasiswaNama: u.nama,
      mahasiswaNim: u.nomorInduk,
      mahasiswaProdi: u.prodi,
      judulTa: u.judulTa ?? '',
      dosenId: _dosenId!,
      dosenNama: _namaDosen,
      topik: _topik.text.trim(),
      tanggal: _tanggal,
      jamMulai: _jam!,
      jamSelesai: jamSelesaiSlot(_jam!),
      catatan: _catatan.text.trim(),
      ruang: _dosen?.ruang ?? ruangDefault,
      waktuDibuat: DateTime.now(),
    );
    setState(() => _kirim = true);
    final fut = FirestoreService.instance.ajukan(b);
    try {
      // Online: server membalas cepat. Offline: future baru selesai saat
      // terhubung, jadi kita lanjut dan pengajuan tampil "Menunggu koneksi".
      await fut.timeout(const Duration(seconds: 3));
    } on TimeoutException {
      fut.catchError((e) {
        final detail = e is FirebaseException
            ? 'Firebase menolak pengajuan (${e.code}). Periksa aturan Firebase '
                  'atau pilih slot lain.'
            : 'Pengajuan gagal diproses (${e.runtimeType}). Coba lagi.';
        showSnack(detail, warna: warnaGagal);
      });
    } on FirebaseException catch (e) {
      if (!mounted) return;
      if (e.code == 'permission-denied' || e.code == 'already-exists') {
        setState(() {
          _kirim = false;
          _jam = null;
          _konflik = _pesanKonflik;
          _langkah = 2;
        });
        showSnack(
          'Jadwal mungkin baru saja terisi. Jika terus gagal, periksa aturan '
          'Firestore (${e.code}).',
          warna: warnaGagal,
        );
      } else {
        setState(() => _kirim = false);
        showSnack(
          'Pengajuan gagal disimpan ke Firebase (${e.code}). Periksa koneksi '
          'lalu coba lagi.',
          warna: warnaGagal,
        );
      }
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
    showSnack('Pengajuan terkirim. Menunggu persetujuan dosen.');
  }

  Widget _kartuDosen(UserModel d) {
    final dipilih = d.uid == _dosenId;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dipilih ? AppColors.mint : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dipilih ? AppColors.primary : AppColors.border,
          width: dipilih ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _dosenId = d.uid),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.lavender,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      if (d.uid == widget.user.dosenPembimbingId)
                        const Text(
                          'Dosen pembimbing Anda',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                          ),
                        ),
                      Text(
                        d.prodi,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.teksRedup,
                        ),
                      ),
                      Text(
                        d.kampus,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.teksRedup,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  dipilih ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: dipilih ? AppColors.primary : AppColors.teksRedup,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    switch (_langkah) {
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dengan siapa Anda ingin bimbingan?',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              widget.user.kampus.trim().isEmpty
                  ? 'Isi kampus Anda di Profil agar dosen satu kampus dapat ditampilkan.'
                  : 'Pilih dosen dari ${widget.user.kampus}.',
              style: TextStyle(fontSize: 12, color: AppColors.teksRedup),
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<UserModel>>(
              stream: _dosenStream,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return snap.hasError
                      ? const ErrorView(
                          text: 'Daftar dosen gagal dimuat. Periksa koneksi Anda.',
                        )
                      : const SkeletonList(count: 2);
                }
                final daftarDosen = snap.data!
                    .where((d) => satuKampus(d.kampus, widget.user.kampus))
                    .toList();
                if (!identical(_dosenList, daftarDosen)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    setState(() {
                      _dosenList = daftarDosen;
                      if (_dosenId != null &&
                          !daftarDosen.any((d) => d.uid == _dosenId)) {
                        _dosenId = null;
                      }
                    });
                  });
                }
                return AnimatedSwitcher(
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: daftarDosen.isEmpty
                      ? _DosenKosong(
                          key: const ValueKey('dosen-kosong'),
                          pesan: widget.user.kampus.trim().isEmpty
                              ? 'Lengkapi nama kampus di halaman Profil terlebih '
                                    'dahulu. Dosen dengan kampus yang sama akan '
                                    'muncul setelah profilnya dilengkapi.'
                              : 'Belum ada dosen terdaftar dari kampus '
                                    '${widget.user.kampus}. Minta dosen mendaftar '
                                    'dengan nama kampus yang sama.',
                        )
                      : Column(
                          key: const ValueKey('daftar-dosen'),
                          children: daftarDosen.map(_kartuDosen).toList(),
                        ),
                );
              },
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bimbingan bersama $_namaDosen',
              style: const TextStyle(fontSize: 12, color: AppColors.teksRedup),
            ),
            const SizedBox(height: 8),
            AppCard(
              padding: EdgeInsets.zero,
              child: CalendarDatePicker(
                initialDate: _tanggal,
                firstDate: hanyaTanggal(DateTime.now()),
                lastDate: DateTime.now().add(const Duration(days: 90)),
                onDateChanged: (d) => setState(() {
                  _tanggal = hanyaTanggal(d);
                  _jam = null;
                  _konflik = null;
                }),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              formatTanggal(_tanggal),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Text(
              'Sesi $durasiBimbingan menit · WIB · ${_dosen?.ruang ?? ruangDefault}',
              style: const TextStyle(fontSize: 11, color: AppColors.teksRedup),
            ),
            const SizedBox(height: 10),
            if (_dosenId != null)
              JamPicker(
                dosenId: _dosenId!,
                tanggal: _tanggal,
                terpilih: _jam,
                onPilih: (j) => setState(() {
                  _jam = j;
                  _konflik = null;
                }),
              ),
            if (_konflik != null)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 16,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _konflik!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apa yang ingin Anda diskusikan?',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tuliskan topik agar dosen dapat mempersiapkan diri.',
              style: TextStyle(fontSize: 12, color: AppColors.teksRedup),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  InfoBaris(Icons.person_outline, _namaDosen),
                  InfoBaris(
                    Icons.event,
                    '${formatHariTgl(_tanggal)} · ${_jam ?? ''}–${_jam == null ? '' : jamSelesaiSlot(_jam!)}',
                  ),
                ],
              ),
            ),
            const Text('Topik bimbingan', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            TextField(
              controller: _topik,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'mis. Bab 3 metodologi',
              ),
            ),
            const SizedBox(height: 14),
            const Text('Catatan (opsional)', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            TextField(
              controller: _catatan,
              maxLines: 4,
              maxLength: 300,
              decoration: const InputDecoration(
                hintText: 'Tuliskan hal yang ingin dibahas...',
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Periksa sebelum mengirim',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pastikan semua informasi sudah benar.',
              style: TextStyle(fontSize: 12, color: AppColors.teksRedup),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Topik bimbingan',
                    style: TextStyle(fontSize: 11, color: AppColors.teksRedup),
                  ),
                  Text(
                    _topik.text.trim(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            AppCard(
              child: Column(
                children: [
                  InfoBaris(Icons.person_outline, _namaDosen),
                  InfoBaris(Icons.event, formatHariTgl(_tanggal)),
                  InfoBaris(
                    Icons.schedule,
                    '$_jam–${jamSelesaiSlot(_jam!)} WIB',
                  ),
                  InfoBaris(
                    Icons.place_outlined,
                    _dosen?.ruang ?? ruangDefault,
                  ),
                ],
              ),
            ),
            if (_catatan.text.trim().isNotEmpty)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catatan',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.teksRedup,
                      ),
                    ),
                    Text(
                      _catatan.text.trim(),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            const Text(
              'Dosen akan menerima pengajuan Anda dan memberi keputusan. Status dapat dipantau di tab Bimbingan.',
              style: TextStyle(fontSize: 11, color: AppColors.teksRedup),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _kembali,
        ),
        title: const Text('Ajukan bimbingan', style: TextStyle(fontSize: 18)),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'LANGKAH $_langkah / 4',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _judulLangkah[_langkah - 1],
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.teksRedup,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(
                    4,
                    (i) => Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsets.only(right: i < 3 ? 5 : 0),
                        decoration: BoxDecoration(
                          color: i < _langkah
                              ? AppColors.primary
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
              child: AnimatedSwitcher(
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.015, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(key: ValueKey(_langkah), child: _isi()),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _bisaLanjut ? _lanjut : null,
                child: _kirim
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_langkah == 4 ? 'Kirim pengajuan' : 'Lanjut'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DosenKosong extends StatelessWidget {
  const _DosenKosong({super.key, required this.pesan});
  final String pesan;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 18),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: AppColors.biruMuda,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.people_outline,
            color: AppColors.primary,
            size: 25,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Belum ada dosen tersedia',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          pesan,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.teksRedup,
            height: 1.45,
          ),
        ),
      ],
    ),
  );
}
