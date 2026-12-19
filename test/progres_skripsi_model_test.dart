import 'package:flutter_test/flutter_test.dart';

import 'package:bimbinganku/models/progres_skripsi_model.dart';

void main() {
  test('starts at zero and counts only completed chapters', () {
    final awal = ProgresSkripsi.baru('mahasiswa-1');
    expect(awal.persentase, 0);

    final progres = ProgresSkripsi(
      uid: awal.uid,
      bab: {
        1: StatusBab.selesai,
        2: StatusBab.revisi,
        3: StatusBab.belumDimulai,
      },
    );
    expect(progres.jumlahSelesai, 1);
    expect(progres.persentase, closeTo(1 / 3, 0.001));
  });
}
