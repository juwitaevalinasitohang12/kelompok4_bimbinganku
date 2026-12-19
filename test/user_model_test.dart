import 'package:flutter_test/flutter_test.dart';

import 'package:bimbinganku/models/user_model.dart';

void main() {
  test('matches campus names regardless of case and extra spaces', () {
    expect(
      satuKampus('Universitas Contoh', '  UNIVERSITAS   CONTOH  '),
      isTrue,
    );
  });

  test('does not match empty or different campus names', () {
    expect(satuKampus('', 'Universitas Contoh'), isFalse);
    expect(satuKampus('Universitas Contoh', 'Institut Contoh'), isFalse);
  });
}
