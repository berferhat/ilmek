import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Uygulamada kullanılan tipografi skalası.
///
/// Flutter'ın Material 3 TextTheme'ini temel alır; sadece
/// sıkça kullanılan stil'ler burada sabitlenmiştir.
abstract final class AppTextStyles {
  static const String _fontFamily = 'Nunito'; // pubspec.yaml'a ileride eklenecek

  // ── Başlıklar ────────────────────────────────────────────────────────────────

  static const TextStyle displayLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  // ── Gövde ────────────────────────────────────────────────────────────────────

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // ── Etiket / Küçük ───────────────────────────────────────────────────────────

  static const TextStyle labelLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  // ── Seri (streak) sayacı ─────────────────────────────────────────────────────

  static const TextStyle streakCounter = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 42,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    height: 1.0,
  );

  // ── Renk uygulama yardımcıları ───────────────────────────────────────────────

  static TextStyle withColor(TextStyle style, Color color) =>
      style.copyWith(color: color);

  static TextStyle primaryLight(TextStyle style) =>
      style.copyWith(color: AppColors.lightTextPrimary);

  static TextStyle primaryDark(TextStyle style) =>
      style.copyWith(color: AppColors.darkTextPrimary);
}
