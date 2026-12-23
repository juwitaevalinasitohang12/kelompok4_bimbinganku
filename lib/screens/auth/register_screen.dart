import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';
import 'register_success_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.peran, this.initialNomor});
  final Peran peran;
  final String? initialNomor;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nomor = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _judul = TextEditingController();
  final _prodi = TextEditingController(text: 'Informatika');
  late final Stream<List<UserModel>> _dosenStream = FirestoreService.instance
      .daftarDosen();
  final _kampusCtrl = TextEditingController();
  String? _dosenId;
  List<UserModel> _dosenList = [];
  bool _lihat = false;
  bool _loading = false;

  bool get _dosen => widget.peran == Peran.dosen;

  @override
  void initState() {
    super.initState();
    _nomor.text = widget.initialNomor ?? '';
  }

  @override
  void dispose() {
    _nama.dispose();
    _nomor.dispose();
    _email.dispose();
    _sandi.dispose();
    _judul.dispose();
    _kampusCtrl.dispose();
    super.dispose();
  }

  String? _wajib(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi.' : null;

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Wajib diisi.';
    if (!v.contains('@') || !v.contains('.')) {
      return 'Masukkan email yang valid.';
    }
    return null;
  }

  Future<void> _daftar() async {
    if (!_form.currentState!.validate()) return;
    if (_kampusCtrl.text.trim().isEmpty) {
      showSnack('Kampus wajib diisi.', warna: warnaGagal);
      return;
    }
    setState(() => _loading = true);
    UserModel? dosen;
    for (final d in _dosenList) {
      if (d.uid == _dosenId) dosen = d;
    }
    try {
      await AuthService.instance.daftar(
        peran: widget.peran,
        nama: _nama.text,
        nomorInduk: _nomor.text,
        email: _email.text,
        sandi: _sandi.text,
        kampus: _kampusCtrl.text.trim(),
        prodi: _prodi.text.trim().isEmpty ? 'Informatika' : _prodi.text.trim(),
        judulTa: _dosen ? null : _judul.text,
        dosen: dosen,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => RegisterSuccessScreen(
            peran: widget.peran,
            nama: _nama.text.trim(),
            nomor: _nomor.text.trim(),
            email: _email.text.trim(),
            kampus: _kampusCtrl.text.trim(),
          ),
        ),
      );
    } on AuthGagal catch (e) {
      showSnack(e.pesan, warna: warnaGagal);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildDosenPembimbing() {
    if (_kampusCtrl.text.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Dosen pembimbing (opsional)'),
        const SizedBox(height: 8),
        StreamBuilder<List<UserModel>>(
          stream: _dosenStream,
          builder: (context, snap) {
            _dosenList = (snap.data ?? [])
                .where(
                  (dosen) => satuKampus(dosen.kampus, _kampusCtrl.text.trim()),
                )
                .toList();
            if (snap.hasError || !snap.hasData || _dosenList.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'Belum ada dosen dari kampus ini. Anda tetap bisa daftar dan pilih dosen nanti.',
                  style: TextStyle(
                    color: AppColors.teksRedup,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              );
            }
            return DropdownButtonFormField<String>(
              initialValue: _dosenList.any((d) => d.uid == _dosenId)
                  ? _dosenId
                  : null,
              isExpanded: true,
              hint: const Text('Pilih dosen pembimbing'),
              items: _dosenList
                  .map(
                    (d) => DropdownMenuItem(
                      value: d.uid,
                      child: Text(d.nama, style: const TextStyle(fontSize: 14)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _dosenId = v),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final judul = _dosen ? 'Daftar Dosen' : 'Daftar Mahasiswa';
    final subJudul = _dosen
        ? 'Gabung sebagai pembimbing skripsi'
        : 'Daftar akun untuk mengajukan bimbingan';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              GradientHeader(judul: judul, subjudul: subJudul, tinggi: 200),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ModernCard(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lengkapi data akun ${_dosen ? 'dosen' : 'mahasiswa'} Anda.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.teksRedup,
                          ),
                        ),
                        const SizedBox(height: 16),
                        InputField(
                          label: 'Nama lengkap',
                          controller: _nama,
                          hint: 'Masukkan nama lengkap',
                          icon: Icons.person_outline,
                          validator: _wajib,
                        ),
                        const SizedBox(height: 16),
                        InputField(
                          label: _dosen ? 'NIP' : 'NIM',
                          controller: _nomor,
                          hint: 'Masukkan ${_dosen ? 'NIP' : 'NIM'}',
                          icon: Icons.badge_outlined,
                          keyboardType: TextInputType.number,
                          validator: _wajib,
                        ),
                        const SizedBox(height: 16),
                        InputField(
                          label: 'Email akun',
                          controller: _email,
                          hint: 'nama@email.com',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: _emailValidator,
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text(
                            'Mahasiswa dan dosen memakai email masing-masing. Nama kampus yang sama menghubungkan mereka untuk bimbingan.',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: AppColors.teksRedup,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InputField(
                          label: 'Kampus',
                          controller: _kampusCtrl,
                          hint: 'Contoh: Untag',
                          icon: Icons.school_outlined,
                          validator: _wajib,
                          onChanged: (_) => setState(() {
                            if (!_dosenList.any(
                              (d) =>
                                  d.uid == _dosenId &&
                                  satuKampus(d.kampus, _kampusCtrl.text),
                            )) {
                              _dosenId = null;
                            }
                          }),
                        ),
                        const SizedBox(height: 16),
                        InputField(
                          label: 'Kata sandi',
                          controller: _sandi,
                          hint: 'Minimal 8 karakter',
                          icon: Icons.lock_outline,
                          obscureText: !_lihat,
                          validator: (v) => (v == null || v.length < 8)
                              ? 'Minimal 8 karakter.'
                              : null,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _lihat ? Icons.visibility : Icons.visibility_off,
                              size: 20,
                              color: AppColors.abuMuda,
                            ),
                            onPressed: () => setState(() => _lihat = !_lihat),
                          ),
                        ),
                        if (_dosen) ...[
                          const SizedBox(height: 16),
                          InputField(
                            label: 'Program studi',
                            controller: _prodi,
                            hint: 'Contoh: Informatika',
                            icon: Icons.school_outlined,
                            validator: _wajib,
                          ),
                        ] else ...[
                          const SizedBox(height: 16),
                          InputField(
                            label: 'Judul tugas akhir',
                            controller: _judul,
                            hint: 'Contoh: Analisis sistem informasi',
                            icon: Icons.article_outlined,
                            validator: _wajib,
                          ),
                          const SizedBox(height: 16),
                          _buildDosenPembimbing(),
                        ],
                        const SizedBox(height: 24),
                        PrimaryButton(
                          label: 'Daftar',
                          loading: _loading,
                          onPressed: _daftar,
                          icon: Icons.person_add_outlined,
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Sudah punya akun? Masuk',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
