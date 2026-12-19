import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/bimbingan_model.dart';

class AppColors {
  static const primary = Color(0xFF176B63);
  static const primaryGelap = Color(0xFF104C48);
  static const primaryMuda = Color(0xFF4D9A8F);
  static const headerMint = Color(0xFFE4F3EF);
  static const headerMintGelap = Color(0xFFCBE7E0);
  static const headerTeks = Color(0xFF172F35);
  static const headerTeksRedup = Color(0xFF4E696B);
  static const biruMuda = Color(0xFFE8EFF7);
  static const mint = Color(0xFFE5F3F0);
  static const mintGelap = Color(0xFF26745B);
  static const peach = Color(0xFFFFF1DF);
  static const coral = Color(0xFFFCE8E4);
  static const lavender = Color(0xFFE7EBF4);
  static const background = Color(0xFFF5F7F6);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE1E9E6);
  static const borderStrong = Color(0xFFC9D2DA);
  static const surfaceMuted = Color(0xFFEDF1F4);
  static const teksHalus = Color(0xFF9AA5AF);
  static const danger = Color(0xFFB3261E);
  static const teks = Color(0xFF1B3035);
  static const teksRedup = Color(0xFF627477);
  static const putih = Color(0xFFFFFFFF);
  static const abuMuda = Color(0xFF8E9A9F);
  static const gradientAwal = Color(0xFF176B63);
  static const gradientAkhir = Color(0xFF104C48);
}

class StatusStyle {
  final Color bg;
  final Color fg;
  final IconData icon;
  const StatusStyle(this.bg, this.fg, this.icon);
}

StatusStyle styleStatus(StatusBimbingan s) {
  switch (s) {
    case StatusBimbingan.diajukan:
      return const StatusStyle(
        AppColors.peach,
        Color(0xFF8A5300),
        Icons.schedule,
      );
    case StatusBimbingan.disetujui:
      return const StatusStyle(
        AppColors.mint,
        AppColors.mintGelap,
        Icons.check,
      );
    case StatusBimbingan.ditolak:
      return const StatusStyle(AppColors.coral, AppColors.danger, Icons.close);
    case StatusBimbingan.diusulkanUlang:
      return const StatusStyle(
        AppColors.biruMuda,
        AppColors.primary,
        Icons.event,
      );
    case StatusBimbingan.selesai:
      return const StatusStyle(
        Color(0xFFF0F2F1),
        Color(0xFF444441),
        Icons.done_all,
      );
    case StatusBimbingan.dibatalkan:
      return const StatusStyle(
        Color(0xFFF0F2F1),
        Color(0xFF6B6B66),
        Icons.block,
      );
  }
}

const styleOffline = StatusStyle(
  AppColors.peach,
  Color(0xFF8A5300),
  Icons.wifi_off,
);

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    surface: AppColors.surface,
  ).copyWith(primary: AppColors.primary);
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.border),
  );
  final textTheme = GoogleFonts.openSansTextTheme().copyWith(
    displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700),
    displayMedium: GoogleFonts.poppins(fontWeight: FontWeight.w700),
    displaySmall: GoogleFonts.poppins(fontWeight: FontWeight.w600),
    headlineLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700),
    headlineMedium: GoogleFonts.poppins(fontWeight: FontWeight.w600),
    headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.w600),
    titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w600),
    titleMedium: GoogleFonts.poppins(fontWeight: FontWeight.w600),
    titleSmall: GoogleFonts.poppins(fontWeight: FontWeight.w600),
  );
  return ThemeData(
    useMaterial3: true,
    textTheme: textTheme,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    cardColor: AppColors.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.teks,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: IconThemeData(color: AppColors.teks),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: const BorderSide(color: AppColors.border),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.biruMuda,
      labelStyle: const TextStyle(fontSize: 12, color: AppColors.teks),
      secondaryLabelStyle: const TextStyle(
        fontSize: 12,
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFDCEFEA),
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primaryGelap
              : AppColors.teksRedup,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? AppColors.primaryGelap
              : AppColors.teksRedup,
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.teks,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
