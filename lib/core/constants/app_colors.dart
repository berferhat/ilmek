import 'package:flutter/material.dart';

/// İlmek uygulamasının tüm renk sabitlerini barındırır.
///
/// Tasarım ilkesi:
///   • Light mod → krem/fildişi zemin, soft yeşil & mavi aksan
///   • Dark mod  → derin koyu zemin, aynı aksanların mat versiyonu
abstract final class AppColors {
  // ── Marka Renkleri ──────────────────────────────────────────────────────────

  /// Ana aksan: yumuşak çay yeşili
  static const Color green = Color(0xFF7BAE7F);

  /// İkincil aksan: sakin slate mavisi
  static const Color blue = Color(0xFF7EA8BE);

  /// Uyarı / kırık zincir: yumuşak kavun rengi
  static const Color warning = Color(0xFFE8956D);

  /// Başarı tamamlama rengi (yeşilin açık tonu)
  static const Color success = Color(0xFFA8C5AB);

  // ── Light Mod Zemin ─────────────────────────────────────────────────────────

  /// Sayfa arka planı — sıcak krem
  static const Color lightBackground = Color(0xFFF5F0E8);

  /// Yüzey (Card, BottomSheet) — fildişi
  static const Color lightSurface = Color(0xFFFFFBF3);

  /// İkincil yüzey (chip, input doldurması)
  static const Color lightSurface2 = Color(0xFFEDE8DF);

  /// Kenarlık / ayraç
  static const Color lightDivider = Color(0xFFDDD8CF);

  // ── Light Mod Metin ─────────────────────────────────────────────────────────

  /// Birincil metin — koyu kahverengi gri (saf siyah değil)
  static const Color lightTextPrimary = Color(0xFF2C2C2C);

  /// İkincil metin — orta gri
  static const Color lightTextSecondary = Color(0xFF7A7572);

  /// Yer tutucu metin
  static const Color lightTextHint = Color(0xFFB0ABA6);

  // ── Dark Mod Zemin ──────────────────────────────────────────────────────────

  /// Sayfa arka planı — derin gece koyu
  static const Color darkBackground = Color(0xFF1A1A1F);

  /// Yüzey (Card, BottomSheet) — bir ton açık koyu
  static const Color darkSurface = Color(0xFF252530);

  /// İkincil yüzey
  static const Color darkSurface2 = Color(0xFF2F2F3C);

  /// Kenarlık / ayraç
  static const Color darkDivider = Color(0xFF3A3A48);

  // ── Dark Mod Metin ───────────────────────────────────────────────────────────

  /// Birincil metin — kırık beyaz
  static const Color darkTextPrimary = Color(0xFFECE8E1);

  /// İkincil metin — soluk lila gri
  static const Color darkTextSecondary = Color(0xFF9896A4);

  /// Yer tutucu metin
  static const Color darkTextHint = Color(0xFF5C5C6E);

  // ── Dark Mod Aksan (mat/doygun ton) ─────────────────────────────────────────

  static const Color darkGreen = Color(0xFF5F9163);
  static const Color darkBlue = Color(0xFF5D8FA8);
  static const Color darkWarning = Color(0xFFCC7052);

  // ── Gölge ───────────────────────────────────────────────────────────────────

  static const Color shadowLight = Color(0x14000000); // %8 siyah
  static const Color shadowDark = Color(0x33000000);  // %20 siyah
}
