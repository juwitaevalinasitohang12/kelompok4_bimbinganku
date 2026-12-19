import 'package:cloud_firestore/cloud_firestore.dart';

class Ketersediaan {
  final String dosenId;
  final int hari; // 1 = Senin ... 7 = Minggu
  final String jamMulai; // "09:00"
  final String jamSelesai; // "12:00"
  final bool aktif;

  const Ketersediaan({
    required this.dosenId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.aktif,
  });

  String get id => '${dosenId}_$hari';

  factory Ketersediaan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Ketersediaan(
      dosenId: d['dosenId'] ?? '',
      hari: (d['hari'] as num?)?.toInt() ?? 1,
      jamMulai: d['jamMulai'] ?? '09:00',
      jamSelesai: d['jamSelesai'] ?? '12:00',
      aktif: d['aktif'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'dosenId': dosenId,
        'hari': hari,
        'jamMulai': jamMulai,
        'jamSelesai': jamSelesai,
        'aktif': aktif,
      };
}
