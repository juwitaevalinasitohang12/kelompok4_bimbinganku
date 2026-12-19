import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_utils.dart';

enum StatusBimbingan {
  diajukan,
  disetujui,
  ditolak,
  diusulkanUlang,
  selesai,
  dibatalkan,
}

extension StatusBimbinganX on StatusBimbingan {
  String get label {
    switch (this) {
      case StatusBimbingan.diajukan:
        return 'Menunggu persetujuan';
      case StatusBimbingan.disetujui:
        return 'Disetujui';
      case StatusBimbingan.ditolak:
        return 'Ditolak';
      case StatusBimbingan.diusulkanUlang:
        return 'Diusulkan ulang';
      case StatusBimbingan.selesai:
        return 'Selesai';
      case StatusBimbingan.dibatalkan:
        return 'Dibatalkan';
    }
  }
}

StatusBimbingan statusDari(Object? s) {
  final nilai = s is String ? s.trim().toLowerCase() : null;
  for (final e in StatusBimbingan.values) {
    if (e.name.toLowerCase() == nilai) return e;
  }
  // Dokumen yang dibuat oleh versi lama hanya menyimpan sebagian field.
  // Nilai umum dari versi lama/terjemahan tetap bisa ditampilkan dengan benar.
  switch (nilai) {
    case 'menunggu':
    case 'pending':
      return StatusBimbingan.diajukan;
    case 'diterima':
    case 'approved':
      return StatusBimbingan.disetujui;
    case 'rejected':
      return StatusBimbingan.ditolak;
    case 'rescheduled':
      return StatusBimbingan.diusulkanUlang;
    case 'completed':
      return StatusBimbingan.selesai;
    case 'cancelled':
    case 'canceled':
      return StatusBimbingan.dibatalkan;
  }
  return StatusBimbingan.diajukan;
}

String _teks(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

DateTime? _tanggalDari(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

class RiwayatStatus {
  final String label;
  final DateTime waktu;
  const RiwayatStatus(this.label, this.waktu);
}

const ruangDefault = 'Ruang dosen lantai 3';

class Bimbingan {
  final String id;
  final String mahasiswaId;
  final String mahasiswaNama;
  final String mahasiswaNim;
  final String mahasiswaProdi;
  final String judulTa;
  final String dosenId;
  final String dosenNama;
  final String topik;
  final DateTime tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String catatan;
  final StatusBimbingan status;
  final String ruang;
  final String alasan; // alasan penolakan
  final String pesanDosen; // pesan saat usul waktu lain
  final DateTime waktuDibuat;
  final List<RiwayatStatus> riwayat;
  final bool menungguKoneksi;

  const Bimbingan({
    required this.id,
    required this.mahasiswaId,
    required this.mahasiswaNama,
    this.mahasiswaNim = '',
    this.mahasiswaProdi = '',
    this.judulTa = '',
    required this.dosenId,
    required this.dosenNama,
    required this.topik,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    this.catatan = '',
    this.status = StatusBimbingan.diajukan,
    this.ruang = ruangDefault,
    this.alasan = '',
    this.pesanDosen = '',
    required this.waktuDibuat,
    this.riwayat = const [],
    this.menungguKoneksi = false,
  });

  String get rentangJam => '$jamMulai–$jamSelesai';
  String get jadwalSingkat => '${formatTanggalSingkat(tanggal)} · $rentangJam';
  DateTime get mulaiAt {
    final t = parseJam(jamMulai);
    return DateTime(tanggal.year, tanggal.month, tanggal.day, t.hour, t.minute);
  }

  static int urutTerbaru(Bimbingan a, Bimbingan b) =>
      b.waktuDibuat.compareTo(a.waktuDibuat);
  static int urutJadwal(Bimbingan a, Bimbingan b) =>
      a.mulaiAt.compareTo(b.mulaiAt);

  factory Bimbingan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Bimbingan.fromData(
      id: doc.id,
      data: doc.data() ?? const <String, dynamic>{},
      menungguKoneksi: doc.metadata.hasPendingWrites,
    );
  }

  /// Membaca dokumen dari koleksi `bimbingan`, termasuk skema lama yang
  /// menyimpan judul di `judulTa` alih-alih `topik`.
  factory Bimbingan.fromData({
    required String id,
    required Map<String, dynamic> data,
    bool menungguKoneksi = false,
  }) {
    final d = data;
    final riw = <RiwayatStatus>[];
    final riwayatData = d['riwayat'];
    if (riwayatData is List) {
      for (final item in riwayatData) {
        if (item is! Map) continue;
        riw.add(
          RiwayatStatus(
            _teks(item['label']),
            _tanggalDari(item['waktu']) ?? DateTime.now(),
          ),
        );
      }
    }
    final judulTa = _teks(d['judulTa']);
    final topik = _teks(d['topik']).trim();
    final tanggal =
        _tanggalDari(d['tanggal']) ??
        _tanggalDari(d['tanggalBimbingan']) ??
        _tanggalDari(d['waktuDibuat']) ??
        DateTime.now();
    return Bimbingan(
      id: id,
      mahasiswaId: _teks(d['mahasiswaId']),
      mahasiswaNama: _teks(d['mahasiswaNama'], _teks(d['namaMahasiswa'])),
      mahasiswaNim: _teks(d['mahasiswaNim'], _teks(d['nim'])),
      mahasiswaProdi: _teks(d['mahasiswaProdi'], _teks(d['prodi'])),
      judulTa: judulTa,
      dosenId: _teks(d['dosenId']),
      dosenNama: _teks(d['dosenNama'], _teks(d['namaDosen'])),
      // Dokumen yang sudah ada pada proyek Firebase memakai judulTa.
      // Data baru menyimpan topik dan judulTa secara terpisah.
      topik: topik.isEmpty ? judulTa : topik,
      tanggal: tanggal,
      jamMulai: _teks(d['jamMulai'], _teks(d['waktuMulai'], '09:00')),
      jamSelesai: _teks(d['jamSelesai'], _teks(d['waktuSelesai'], '09:30')),
      catatan: _teks(d['catatan']),
      status: statusDari(d['status']),
      ruang: _teks(d['ruang'], ruangDefault),
      alasan: _teks(d['alasan']),
      pesanDosen: _teks(d['pesanDosen']),
      waktuDibuat:
          _tanggalDari(d['waktuDibuat']) ??
          _tanggalDari(d['createdAt']) ??
          tanggal,
      riwayat: riw,
      menungguKoneksi: menungguKoneksi,
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'mahasiswaId': mahasiswaId,
    'mahasiswaNama': mahasiswaNama,
    'mahasiswaNim': mahasiswaNim,
    'mahasiswaProdi': mahasiswaProdi,
    'judulTa': judulTa,
    'dosenId': dosenId,
    'dosenNama': dosenNama,
    'topik': topik,
    'tanggal': Timestamp.fromDate(hanyaTanggal(tanggal)),
    'jamMulai': jamMulai,
    'jamSelesai': jamSelesai,
    'catatan': catatan,
    'status': StatusBimbingan.diajukan.name,
    'ruang': ruang,
    'alasan': '',
    'pesanDosen': '',
    'waktuDibuat': FieldValue.serverTimestamp(),
    'riwayat': [
      {'label': 'Pengajuan dikirim', 'waktu': Timestamp.now()},
    ],
  };
}
