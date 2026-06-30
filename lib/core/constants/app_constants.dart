/// Uygulamada tekrar eden boyutsal ve davranışsal sabitler.
abstract final class AppConstants {
  // ── Maksimum alışkanlık sayısı ───────────────────────────────────────────────
  static const int maxHabits = 5;

  // ── Kenar boşlukları & aralıklar ────────────────────────────────────────────
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // ── Köşe yarıçapları ─────────────────────────────────────────────────────────
  static const double radiusS = 8.0;
  static const double radiusM = 16.0;
  static const double radiusL = 24.0;
  static const double radiusCircle = 100.0;

  // ── İkon boyutları ───────────────────────────────────────────────────────────
  static const double iconS = 18.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;

  // ── Animasyon süreleri ───────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);

  // ── Yükseklik (elevation) ────────────────────────────────────────────────────
  static const double elevationCard = 2.0;
  static const double elevationModal = 8.0;

  // ── Hive box adları ──────────────────────────────────────────────────────────
  static const String habitsBoxName = 'habits';
  static const String settingsBoxName = 'settings';
}
