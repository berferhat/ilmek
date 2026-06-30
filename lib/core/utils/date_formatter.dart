import 'package:intl/intl.dart';

/// Uygulama genelinde tutarlı Türkçe tarih/saat formatları.
abstract final class DateFormatter {
  // ── Tarih ────────────────────────────────────────────────────────────────────

  /// "30 Haziran 2026"
  static String longDate(DateTime dt) =>
      DateFormat('d MMMM yyyy', 'tr_TR').format(dt);

  /// "30 Haz 2026"
  static String shortDate(DateTime dt) =>
      DateFormat('d MMM yyyy', 'tr_TR').format(dt);

  /// "30 Haz"
  static String dayMonth(DateTime dt) =>
      DateFormat('d MMM', 'tr_TR').format(dt);

  /// "Pazartesi, 30 Haziran"
  static String weekdayLong(DateTime dt) =>
      DateFormat('EEEE, d MMMM', 'tr_TR').format(dt);

  /// "Pzt"
  static String weekdayShort(DateTime dt) =>
      DateFormat('E', 'tr_TR').format(dt);

  /// "Haz"
  static String monthShort(DateTime dt) =>
      DateFormat('MMM', 'tr_TR').format(dt);

  // ── Saat ─────────────────────────────────────────────────────────────────────

  /// "09:30"
  static String time(DateTime dt) =>
      DateFormat('HH:mm', 'tr_TR').format(dt);

  /// TimeOfDay → "09:30"
  static String timeOfDay(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  // ── Göreceli ─────────────────────────────────────────────────────────────────

  /// Bugün / Dün / "X gün önce" / longDate
  static String relative(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;

    if (diff == 0) return 'Bugün';
    if (diff == 1) return 'Dün';
    if (diff < 7) return '$diff gün önce';
    return shortDate(dt);
  }

  // ── Periyot etiketi ──────────────────────────────────────────────────────────

  /// ISO hafta günü → kısa ad (1=Pzt … 7=Paz)
  static String weekdayName(int isoWeekday) {
    const names = ['', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    if (isoWeekday < 1 || isoWeekday > 7) return '';
    return names[isoWeekday];
  }

  /// ISO hafta günü → tam ad
  static String weekdayFullName(int isoWeekday) {
    const names = [
      '',
      'Pazartesi', 'Salı', 'Çarşamba',
      'Perşembe', 'Cuma', 'Cumartesi', 'Pazar',
    ];
    if (isoWeekday < 1 || isoWeekday > 7) return '';
    return names[isoWeekday];
  }
}
