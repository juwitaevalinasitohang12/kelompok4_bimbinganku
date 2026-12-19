import 'package:cloud_firestore/cloud_firestore.dart';

enum StatusBab { belumDimulai, dikerjakan, revisi, selesai }

extension StatusBabLabel on StatusBab {
  String get label => switch (this) {
    StatusBab.belumDimulai => 'Belum dimulai',
    StatusBab.dikerjakan => 'Dikerjakan',
    StatusBab.revisi => 'Dalam revisi',
    StatusBab.selesai => 'Selesai',
  };
}

StatusBab statusBabDari(Object? value) {
  for (final status in StatusBab.values) {
    if (status.name == value) return status;
  }
  return StatusBab.belumDimulai;
}

class ProgresSkripsi {
  const ProgresSkripsi({
    required this.uid,
    required this.bab,
    this.targetSelesai,
  });

  final String uid;
  final Map<int, StatusBab> bab;
  final DateTime? targetSelesai;

  int get jumlahSelesai =>
      bab.values.where((status) => status == StatusBab.selesai).length;

  double get persentase => jumlahSelesai / 3;

  factory ProgresSkripsi.baru(String uid) => ProgresSkripsi(
    uid: uid,
    bab: {
      for (var nomor = 1; nomor <= 3; nomor++) nomor: StatusBab.belumDimulai,
    },
  );

  factory ProgresSkripsi.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final target = data['targetSelesai'];
    return ProgresSkripsi(
      uid: doc.id,
      bab: {
        for (var nomor = 1; nomor <= 3; nomor++)
          nomor: statusBabDari(data['bab$nomor']),
      },
      targetSelesai: target is Timestamp ? target.toDate() : null,
    );
  }
}
