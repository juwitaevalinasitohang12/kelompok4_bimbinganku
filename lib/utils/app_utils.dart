import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Snackbar global (tetap muncul walau layar sudah berpindah).
void showSnack(String pesan, {Color? warna}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(pesan),
      backgroundColor: warna,
      behavior: SnackBarBehavior.floating,
    ));
}

const warnaSukses = Color(0xFF2E7D32);
const warnaGagal = Color(0xFFB3261E);

/// Operasi tulis Firestore tanpa menunggu server. Saat offline, Firestore
/// menaruhnya di antrean lokal (status "menunggu koneksi"). Bila server
/// akhirnya menolak, pesan gagal ditampilkan.
void runWrite(Future<void> f, {String gagal = 'Perubahan gagal disimpan.'}) {
  f.catchError((e) {
    showSnack(gagal, warna: warnaGagal);
  });
}

const hariNama = [
  '',
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu'
];

String formatTanggal(DateTime d) =>
    DateFormat('EEEE, d MMMM y', 'id_ID').format(d);
String formatTanggalSingkat(DateTime d) =>
    DateFormat('EEEE, d MMM y', 'id_ID').format(d);
String formatHariTgl(DateTime d) => DateFormat('EEEE, d MMM', 'id_ID').format(d);
String formatWaktuLengkap(DateTime d) =>
    DateFormat('d MMM y · HH:mm', 'id_ID').format(d);
String tanggalKey(DateTime d) => DateFormat('yyyyMMdd').format(d);
DateTime hanyaTanggal(DateTime d) => DateTime(d.year, d.month, d.day);

String formatJam(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseJam(String s) {
  final p = s.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

int menitDariJam(String s) {
  final p = s.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String jamDariMenit(int m) =>
    '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

/// Durasi satu sesi bimbingan: 30 menit (sesuai prototype).
const durasiBimbingan = 30;

String jamSelesaiSlot(String mulai) =>
    jamDariMenit(menitDariJam(mulai) + durasiBimbingan);

/// Memecah rentang ketersediaan dosen menjadi slot 30 menit.
List<String> buatSlot(String mulai, String selesai) {
  final out = <String>[];
  var m = menitDariJam(mulai);
  final akhir = menitDariJam(selesai);
  while (m + durasiBimbingan <= akhir) {
    out.add(jamDariMenit(m));
    m += durasiBimbingan;
  }
  return out;
}

String sapaan() {
  final h = DateTime.now().hour;
  if (h < 11) return 'Selamat pagi';
  if (h < 15) return 'Selamat siang';
  if (h < 18) return 'Selamat sore';
  return 'Selamat malam';
}

String inisial(String nama) {
  final p = nama
      .replaceAll(RegExp(r'^(Dr\.|Prof\.|Ir\.)\s*'), '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toList();
  if (p.isEmpty) return '?';
  if (p.length == 1) return p[0][0].toUpperCase();
  return (p[0][0] + p[1][0]).toUpperCase();
}

/// "Dr. Rina Pratama" -> "Dr. Rina", "Andi Saputra" -> "Andi"
String namaPendek(String nama) {
  final p = nama.trim().split(RegExp(r'\s+'));
  if (p.length > 1 && p[0].endsWith('.')) return '${p[0]} ${p[1]}';
  return p.isEmpty ? nama : p[0];
}

DateTime awalMinggu(DateTime d) {
  final x = hanyaTanggal(d);
  return x.subtract(Duration(days: x.weekday - 1));
}

String formatRentangMinggu(DateTime awal) {
  final akhir = awal.add(const Duration(days: 6));
  return '${DateFormat('d MMM', 'id_ID').format(awal)}–${DateFormat('d MMM y', 'id_ID').format(akhir)}';
}
