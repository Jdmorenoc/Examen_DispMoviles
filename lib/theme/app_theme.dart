import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primario = Color(0xFF6D5DFC);
  static const primario2 = Color(0xFFB06AB3);
  static const primarioSuave = Color(0xFFEFEDFF);
  static const texto = Color(0xFF1F2240);
  static const textoSuave = Color(0xFF7A7F9A);
  static const fondo = Color(0xFFF5F6FB);
  static const borde = Color(0xFFE6E8F2);
  static const peligro = Color(0xFFEF4F6A);
  static const peligroSuave = Color(0xFFFDECEF);
  static const ok = Color(0xFF1FB07A);
  static const okSuave = Color(0xFFE6F8F1);
  static const aviso = Color(0xFFF2A531);
  static const azul = Color(0xFF2F80ED);
  static const azulSuave = Color(0xFFE6F2FF);

  static const degradado = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primario, primario2],
  );
}

class AppTheme {
  static ThemeData get claro {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primario,
        primary: AppColors.primario,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.fondo,
      fontFamily: GoogleFonts.poppins().fontFamily,
    );

    final campoBorde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.transparent, width: 2),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.texto,
        displayColor: AppColors.texto,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.fondo,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: Color(0xFFA5A9C0)),
        prefixIconColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.focused) ? AppColors.primario : AppColors.textoSuave,
        ),
        border: campoBorde,
        enabledBorder: campoBorde,
        focusedBorder: campoBorde.copyWith(
          borderSide: const BorderSide(color: AppColors.primario, width: 2),
        ),
        errorBorder: campoBorde.copyWith(
          borderSide: const BorderSide(color: AppColors.peligro, width: 2),
        ),
        focusedErrorBorder: campoBorde.copyWith(
          borderSide: const BorderSide(color: AppColors.peligro, width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.white),
      ),
    );
  }
}
