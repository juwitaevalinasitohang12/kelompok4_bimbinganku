import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'lupa_sandi_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.peran});
  final Peran peran;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _id = TextEditingController();
  final _sandi = TextEditingController();
  bool _lihat = false;
  bool _loading = false;
  String? _errId;
  String? _errSandi;
  String? _pesanLogin;
  bool _idBelumTerdaftar = false;

  late final AnimationController _animasi = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  )..forward();
  late final CurvedAnimation _logoMasuk = _entryAnimation(0, 0.58);
  late final CurvedAnimation _judulMasuk = _entryAnimation(0.08, 0.62);
  late final CurvedAnimation _formMasuk = _entryAnimation(0.18, 0.78);
  late final CurvedAnimation _aksiMasuk = _entryAnimation(0.3, 0.9);
  late final CurvedAnimation _footerMasuk = _entryAnimation(0.42, 1);

  bool get _dosen => widget.peran == Peran.dosen;

  CurvedAnimation _entryAnimation(double mulai, double selesai) =>
      CurvedAnimation(
        parent: _animasi,
        curve: Interval(mulai, selesai, curve: Curves.easeOutCubic),
      );

  @override
  void dispose() {
    _logoMasuk.dispose();
    _judulMasuk.dispose();
    _formMasuk.dispose();
    _aksiMasuk.dispose();
    _footerMasuk.dispose();
    _animasi.dispose();
    _id.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final id = _id.text.trim();
    final sandi = _sandi.text;
    setState(() {
      _errId = id.isEmpty
          ? 'Periksa kembali ${_dosen ? 'NIP' : 'NIM'} atau email Anda.'
          : null;
      _errSandi = sandi.isEmpty ? 'Kata sandi wajib diisi.' : null;
      _pesanLogin = null;
      _idBelumTerdaftar = false;
    });
    if (_errId != null || _errSandi != null) return;

    setState(() => _loading = true);
    try {
      await AuthService.instance.login(
        id: id,
        sandi: sandi,
      );
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthGagal catch (e) {
      if (mounted) {
        setState(() {
          _pesanLogin = e.pesan;
          _idBelumTerdaftar =
              e.pesan.contains('belum terdaftar') && !id.contains('@');
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _bukaDaftar() {
    final id = _id.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          peran: widget.peran,
          initialNomor: id.contains('@') ? null : id,
        ),
      ),
    );
  }

  Widget _muncul(Widget child, Animation<double> animation) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  InputDecoration _dekorasiInput({
    required String hint,
    required IconData ikon,
    Widget? suffixIcon,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      prefixIcon: Icon(ikon, size: 20, color: AppColors.teksRedup),
      suffixIcon: suffixIcon,
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }

  Widget _form(BuildContext context, String idLabel) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            idLabel,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: _id,
            enabled: !_loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username],
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
            onChanged: (value) => setState(() {
              if (value.trim().isNotEmpty) _errId = null;
              _pesanLogin = null;
              _idBelumTerdaftar = false;
            }),
            decoration: _dekorasiInput(
              hint: 'Masukkan $idLabel',
              ikon: Icons.person_outline,
            ).copyWith(errorText: _errId),
          ),
          const SizedBox(height: 18),
          const Text(
            'Kata sandi',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: _sandi,
            enabled: !_loading,
            obscureText: !_lihat,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _masuk(),
            onChanged: (value) => setState(() {
              if (value.isNotEmpty) _errSandi = null;
              _pesanLogin = null;
            }),
            decoration: _dekorasiInput(
              hint: 'Masukkan kata sandi',
              ikon: Icons.lock_outline,
              suffixIcon: IconButton(
                tooltip: _lihat ? 'Sembunyikan kata sandi' : 'Lihat kata sandi',
                icon: Icon(
                  _lihat
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: _loading
                    ? null
                    : () => setState(() => _lihat = !_lihat),
              ),
            ).copyWith(errorText: _errSandi),
          ),
          AnimatedSwitcher(
            duration: MediaQuery.of(context).disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: _pesanLogin == null
                ? const SizedBox(key: ValueKey('login-message-empty'))
                : Container(
                    key: ValueKey(_pesanLogin),
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBEAEA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEACACA)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 18,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _pesanLogin!,
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_idBelumTerdaftar)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _loading ? null : _bukaDaftar,
                              icon: const Icon(
                                Icons.person_add_alt_1,
                                size: 17,
                              ),
                              label: Text(
                                'Daftarkan ${_dosen ? 'NIP' : 'NIM'} ini',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lain = _dosen ? Peran.mahasiswa : Peran.dosen;
    final idLabel = _dosen ? 'NIP atau email kampus' : 'NIM atau email kampus';
    final deskripsi = _dosen
        ? 'Masuk untuk mengelola jadwal dan pengajuan bimbingan.'
        : 'Masuk untuk mengajukan bimbingan dan memantau statusnya.';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: 'Kembali',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _muncul(
                      const Center(child: BrandLogo(width: 184)),
                      _logoMasuk,
                    ),
                    const SizedBox(height: 26),
                    _muncul(
                      Column(
                        children: [
                          Text(
                            _dosen ? 'Akun dosen' : 'Akun mahasiswa',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Selamat datang kembali',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w600,
                              color: AppColors.teks,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            deskripsi,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.teksRedup,
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                      _judulMasuk,
                    ),
                    const SizedBox(height: 28),
                    _muncul(_form(context, idLabel), _formMasuk),
                    const SizedBox(height: 8),
                    _muncul(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _loading
                                  ? null
                                  : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const LupaSandiScreen(),
                                      ),
                                    ),
                              child: const Text('Lupa kata sandi?'),
                            ),
                          ),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _loading ? null : _masuk,
                              child: _loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Masuk'),
                            ),
                          ),
                        ],
                      ),
                      _aksiMasuk,
                    ),
                    const SizedBox(height: 18),
                    _muncul(
                      Column(
                        children: [
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Belum punya akun?',
                                style: TextStyle(
                                  color: AppColors.teksRedup,
                                  fontSize: 14,
                                ),
                              ),
                              TextButton(
                                onPressed: _loading ? null : _bukaDaftar,
                                child: const Text('Daftar'),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: _loading
                                ? null
                                : () => Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => LoginScreen(peran: lain),
                                    ),
                                  ),
                            icon: const Icon(Icons.swap_horiz, size: 18),
                            label: Text('Masuk sebagai ${lain.name}'),
                          ),
                        ],
                      ),
                      _footerMasuk,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
