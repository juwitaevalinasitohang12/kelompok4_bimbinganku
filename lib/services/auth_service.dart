import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthGagal implements Exception {
  final String pesan;
  AuthGagal(this.pesan);
  @override
  String toString() => pesan;
}

String pesanAuth(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'Email ini sudah memiliki akun. Gunakan email pribadi yang berbeda '
          'untuk tiap akun, atau masuk dengan email ini jika akun Anda sudah ada.';
    case 'weak-password':
      return 'Kata sandi minimal 8 karakter.';
    case 'invalid-email':
      return 'Format email tidak valid.';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet.';
    case 'user-not-found':
      return 'Akun belum terdaftar. Silakan daftar terlebih dahulu.';
    case 'wrong-password':
      return 'Kata sandi tidak sesuai.';
    case 'invalid-credential':
      return 'Email atau kata sandi tidak sesuai.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
    case 'user-disabled':
      return 'Akun ini dinonaktifkan. Hubungi pengelola aplikasi.';
    case 'admin-restricted-operation':
    case 'operation-not-allowed':
      return 'Firebase menolak pendaftaran karena provider Email/Password '
          'belum diaktifkan. Aktifkan di Firebase Console: Authentication > '
          'Sign-in method > Email/Password.';
    case 'app-not-authorized':
    case 'invalid-api-key':
      return 'Konfigurasi aplikasi Android tidak cocok dengan Firebase '
          '(kode: $code). Periksa konfigurasi aplikasi di Firebase Console.';
    case 'quota-exceeded':
      return 'Batas penggunaan Firebase Auth tercapai. Coba lagi nanti.';
    default:
      return 'Firebase Auth gagal dengan kode "$code". Kirim kode ini agar '
          'penyebabnya bisa diperiksa.';
  }
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> get authState => _auth.authStateChanges();

  Stream<UserModel?> profil(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? UserModel.fromDoc(d) : null);

  Map<String, dynamic> _dataDirektoriDosen(UserModel user) => {
    'uid': user.uid,
    'nama': user.nama,
    'kampus': user.kampus,
    'prodi': user.prodi,
    'ruang': user.ruang,
  };

  /// Login dengan email kampus (tidak membatasi peran).
  Future<void> login({required String id, required String sandi}) async {
    const salah = 'Email atau kata sandi tidak sesuai.';
    final email = id.trim();
    User? penggunaMasuk;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: sandi,
      );
      penggunaMasuk = cred.user!;
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      if (!doc.exists) {
        try {
          await _auth.signOut();
        } on FirebaseAuthException catch (e) {
          throw AuthGagal(
            'Profil pengguna tidak ditemukan dan sesi gagal ditutup '
            '(${e.code}). Keluar dari aplikasi lalu coba lagi.',
          );
        }
        throw AuthGagal('Profil pengguna tidak ditemukan.');
      }
      final user = UserModel.fromDoc(doc);
      if (user.isDosen) {
        await _db
            .collection('direktori_dosen')
            .doc(user.uid)
            .set(_dataDirektoriDosen(user));
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        throw AuthGagal('Tidak ada koneksi internet.');
      }
      throw AuthGagal(pesanAuth(e.code));
    } on FirebaseException catch (e) {
      if (penggunaMasuk != null) {
        try {
          await _auth.signOut();
        } on FirebaseAuthException catch (keluarError) {
          throw AuthGagal(
            'Login terhenti karena Firestore gagal diakses (${e.code}), dan '
            'sesi gagal ditutup (${keluarError.code}). Keluar dari aplikasi '
            'lalu coba lagi.',
          );
        }
      }
      if (e.code == 'unavailable') {
        throw AuthGagal('Firestore tidak dapat dijangkau. Periksa koneksi.');
      }
      if (e.code == 'permission-denied') {
        throw AuthGagal(
          'Akses profil Firebase ditolak. Pastikan aturan Firestore terbaru '
          'sudah diterbitkan.',
        );
      }
      throw AuthGagal(salah);
    }
  }

  /// Mendaftar lalu keluar lagi, supaya pengguna masuk lewat layar login
  /// (sesuai alur "Pendaftaran berhasil" di prototype).
  Future<void> daftar({
    required Peran peran,
    required String nama,
    required String nomorInduk,
    required String email,
    required String sandi,
    required String kampus,
    String prodi = 'Informatika',
    String? judulTa,
    UserModel? dosen,
  }) async {
    User? akunBaru;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: sandi,
      );
      akunBaru = cred.user!;
      final uid = akunBaru.uid;
      final user = UserModel(
        uid: uid,
        nama: nama.trim(),
        email: akunBaru.email ?? email.trim(),
        peran: peran,
        nomorInduk: nomorInduk.trim(),
        kampus: kampus.trim(),
        prodi: dosen?.prodi ?? prodi,
        judulTa: judulTa?.trim(),
        dosenPembimbingId: dosen?.uid,
        dosenPembimbingNama: dosen?.nama,
      );
      final batch = _db.batch();
      batch.set(_db.collection('users').doc(uid), user.toMap());
      batch.set(_db.collection('nomor_induk').doc(user.nomorInduk), {
        'email': user.email,
        'uid': uid,
      });
      if (user.isDosen) {
        batch.set(
          _db.collection('direktori_dosen').doc(uid),
          _dataDirektoriDosen(user),
        );
      }
      await batch.commit();
    } on FirebaseAuthException catch (e) {
      throw AuthGagal(pesanAuth(e.code));
    } on FirebaseException catch (e) {
      if (akunBaru != null) {
        try {
          await akunBaru.delete();
        } on FirebaseAuthException catch (hapusError) {
          String? gagalKeluar;
          try {
            await _auth.signOut();
          } on FirebaseAuthException catch (keluarError) {
            gagalKeluar = keluarError.code;
          }
          final detailKeluar = gagalKeluar == null
              ? ''
              : ' Sesi Firebase juga gagal ditutup ($gagalKeluar).';
          throw AuthGagal(
            '${_pesanGagalSimpanProfil(e)} Akun sementara tidak dapat '
            'dihapus (${hapusError.code}). Hubungi pengelola.$detailKeluar',
          );
        }
      }
      throw AuthGagal(_pesanGagalSimpanProfil(e));
    }

    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthGagal(
        'Akun berhasil dibuat, tetapi sesi tidak dapat ditutup. '
        'Keluar lalu masuk kembali. ${pesanAuth(e.code)}',
      );
    }
  }

  String _pesanGagalSimpanProfil(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Firebase menolak penyimpanan profil atau NIM/NIP. '
            'Pastikan aturan Firestore proyek sudah dipublikasikan.';
      case 'unavailable':
        return 'Firestore tidak dapat dijangkau. Periksa koneksi internet.';
      default:
        return 'Data akun gagal disimpan ke Firestore (${e.code}). Coba lagi.';
    }
  }

  Future<void> kirimResetSandi(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthGagal(pesanAuth(e.code));
    }
  }

  Future<void> perbaruiKampus(String kampus) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw AuthGagal('Sesi berakhir. Masuk kembali untuk mengubah profil.');
    }
    try {
      final userRef = _db.collection('users').doc(uid);
      final userDoc = await userRef.get();
      if (!userDoc.exists) {
        throw AuthGagal('Profil pengguna tidak ditemukan. Masuk kembali.');
      }
      final user = UserModel.fromDoc(userDoc);
      final updated = UserModel(
        uid: user.uid,
        nama: user.nama,
        email: user.email,
        peran: user.peran,
        roles: user.roles,
        nomorInduk: user.nomorInduk,
        kampus: kampus.trim(),
        prodi: user.prodi,
        judulTa: user.judulTa,
        dosenPembimbingId: user.dosenPembimbingId,
        dosenPembimbingNama: user.dosenPembimbingNama,
        ruang: user.ruang,
      );
      final batch = _db.batch();
      batch.update(userRef, {'kampus': kampus.trim()});
      if (user.isDosen) {
        batch.set(
          _db.collection('direktori_dosen').doc(uid),
          _dataDirektoriDosen(updated),
        );
      }
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw AuthGagal(
          'Firebase menolak perubahan profil. Periksa aturan Firestore.',
        );
      }
      throw AuthGagal('Kampus gagal disimpan ke Firebase (${e.code}).');
    }
  }

  Future<void> logout() => _auth.signOut();
}
