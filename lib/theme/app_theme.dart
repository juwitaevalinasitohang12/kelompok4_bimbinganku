import 'package:flutter/material.dart';

import '../models/bimbingan_model.dart';

class AppColors {
  static const primary = Color(0xFF2563EB);
  static const primaryGelap = Color(0xFF1D4ED8);
  static const primaryMuda = Color(0xFF3B82F6);
  static const headerMint = Color(0xFFF1F5FD);
  static const headerMintGelap = Color(0xFFE4ECFC);
  static const headerTeks = Color(0xFF0F172A);
  static const headerTeksRedup = Color(0xFF475569);
  static const biruMuda = Color(0xFFE8F1FF);
  static const mint = Color(0xFFE5F3EC);
  static const mintGelap = Color(0xFF087443);
  static const peach = Color(0xFFFFF1DF);
  static const coral = Color(0xFFFCE8E4);
  static const lavender = Color(0xFFE8F1FF);
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE4ECFC);
  static const borderStrong = Color(0xFFCBD5E1);
  static const surfaceMuted = Color(0xFFF1F5FD);
  static const teksHalus = Color(0xFF64748B);
  static const danger = Color(0xFFB3261E);
  static const teks = Color(0xFF0F172A);
  static const teksRedup = Color(0xFF475569);
  static const putih = Color(0xFFFFFFFF);
  static const abuMuda = Color(0xFF64748B);
  static const gradientAwal = Color(0xFF2563EB);
  static const gradientAkhir = Color(0xFF1D4ED8);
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
  final textTheme = ThemeData.light().textTheme
      .apply(fontFamily: 'Lato')
      .copyWith(
        displayLarge: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        displayMedium: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        displaySmall: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        titleLarge: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w700,
        ),
        titleMedium: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w600,
        ),
        titleSmall: const TextStyle(
          fontFamily: 'Lato',
          fontWeight: FontWeight.w600,
        ),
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
      indicatorColor: Color(0xFFE8F1FF),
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
