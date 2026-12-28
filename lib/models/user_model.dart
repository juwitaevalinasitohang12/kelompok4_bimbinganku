import 'package:cloud_firestore/cloud_firestore.dart';

enum Peran { mahasiswa, dosen }

class UserModel {
  final String uid;
  final String nama;
  final String email;
  final Peran peran; // peran utama (untuk kompatibilitas lama)
  final List<String> roles; // daftar role: ['mahasiswa'], ['dosen'], atau ['mahasiswa', 'dosen']
  final String nomorInduk; // NIM (mahasiswa) / NIP (dosen)
  final String kampus;
  final String prodi;
  final String? judulTa;
  final String? dosenPembimbingId;
  final String? dosenPembimbingNama;
  final String ruang;

  const UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.peran,
    this.roles = const <String>[],
    required this.nomorInduk,
    this.kampus = '',
    this.prodi = 'Informatika',
    this.judulTa,
    this.dosenPembimbingId,
    this.dosenPembimbingNama,
    this.ruang = 'Ruang dosen lantai 3',
  });

  bool get isDosen => roles.contains('dosen') || peran == Peran.dosen;
  bool get isMahasiswa => roles.contains('mahasiswa') || peran == Peran.mahasiswa;
  bool get isDualRole => roles.contains('dosen') && roles.contains('mahasiswa');

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final rolesList = (d['roles'] as List<dynamic>?)
        ?.cast<String>()
        .toList()
        ?? <String>[];
    final peranStr = d['peran'] as String?;
    return UserModel(
      uid: doc.id,
      nama: d['nama'] ?? '',
      email: d['email'] ?? '',
      peran: peranStr == 'dosen' ? Peran.dosen : Peran.mahasiswa,
      roles: rolesList.isNotEmpty ? rolesList : (peranStr == 'dosen' ? <String>['dosen'] : <String>['mahasiswa']),
      nomorInduk: d['nomorInduk'] ?? '',
      kampus: d['kampus'] ?? '',
      prodi: d['prodi'] ?? 'Informatika',
      judulTa: d['judulTa'],
      dosenPembimbingId: d['dosenPembimbingId'],
      dosenPembimbingNama: d['dosenPembimbingNama'],
      ruang: d['ruang'] ?? 'Ruang dosen lantai 3',
    );
  }

  /// Public fields shown in the signed-in lecturer directory.
  factory UserModel.fromDosenDirectory(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const <String, dynamic>{};
    return UserModel(
      uid: doc.id,
      nama: d['nama'] as String? ?? '',
      email: '',
      peran: Peran.dosen,
      roles: const ['dosen'],
      nomorInduk: '',
      kampus: d['kampus'] as String? ?? '',
      prodi: d['prodi'] as String? ?? 'Informatika',
      ruang: d['ruang'] as String? ?? 'Ruang dosen lantai 3',
    );
  }

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'email': email,
    'peran': peran.name,
    'roles': roles,
    'nomorInduk': nomorInduk,
    'kampus': kampus,
    'prodi': prodi,
    'judulTa': judulTa,
    'dosenPembimbingId': dosenPembimbingId,
    'dosenPembimbingNama': dosenPembimbingNama,
    'ruang': ruang,
  };
}

String normalisasiKampus(String kampus) =>
    kampus.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

bool satuKampus(String kampusPertama, String kampusKedua) {
  final pertama = normalisasiKampus(kampusPertama);
  return pertama.isNotEmpty && pertama == normalisasiKampus(kampusKedua);
}
