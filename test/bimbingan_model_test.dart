import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:bimbinganku/models/bimbingan_model.dart';

void main() {
  test('reads the existing Firestore bimbingan document schema', () {
    final tanggal = DateTime(2026, 12, 20);
    final bimbingan = Bimbingan.fromData(
      id: 'dokumen-1',
      data: {
        'alasan': '',
        'catatan': 'bingung',
        'dosenId': 'dosen-1',
        'dosenNama': 'Nadya Sianturi',
        'jamMulai': '09:00',
        'jamSelesai': '09:30',
        'judulTa': 'analisis perbandingan metode linear',
        'mahasiswaId': 'mahasiswa-1',
        'tanggal': Timestamp.fromDate(tanggal),
      },
    );

    expect(bimbingan.id, 'dokumen-1');
    expect(bimbingan.topik, 'analisis perbandingan metode linear');
    expect(bimbingan.catatan, 'bingung');
    expect(bimbingan.dosenId, 'dosen-1');
    expect(bimbingan.status, StatusBimbingan.diajukan);
    expect(bimbingan.tanggal, tanggal);
  });
}
