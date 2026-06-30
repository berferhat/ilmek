import '../../data/models/habit.dart';
import '../../data/models/period_type.dart';

/// Bir alışkanlığın mevcut periyot slotunu, tamamlanma durumunu
/// ve zincir (streak) bilgisini hesaplar.
///
/// "Slot" → bir periyodun takip edilen zaman dilimidir.
///   - Günlük  : gün başlangıcı (00:00)
///   - Saatlik : her N saatin başlangıcı
///   - Haftalık: hedef günün gün başlangıcı
abstract final class StreakCalculator {
  // ── Slot Hesaplama ───────────────────────────────────────────────────────────

  /// [now] anı için alışkanlığın aktif slot başlangıcını döner.
  /// Slot henüz başlamamışsa (startDate gelecekte) null döner.
  static DateTime? currentSlot(Habit habit, DateTime now) {
    if (now.isBefore(habit.startDate)) return null;

    return switch (habit.periodType) {
      PeriodType.daily => _dailySlot(now),
      PeriodType.hourly => _hourlySlot(habit, now),
      PeriodType.weekly => _weeklySlot(habit, now),
    };
  }

  /// Mevcut slottan önceki slotu döner (zincir kırılma kontrolü için).
  static DateTime? previousSlot(Habit habit, DateTime now) {
    final current = currentSlot(habit, now);
    if (current == null) return null;

    return switch (habit.periodType) {
      PeriodType.daily => current.subtract(const Duration(days: 1)),
      PeriodType.hourly => current.subtract(
          Duration(hours: habit.intervalHours ?? 1),
        ),
      PeriodType.weekly => _prevWeeklySlot(habit, current),
    };
  }

  // ── Günlük ──────────────────────────────────────────────────────────────────

  static DateTime _dailySlot(DateTime now) =>
      DateTime(now.year, now.month, now.day);

  // ── Saatlik ─────────────────────────────────────────────────────────────────

  static DateTime _hourlySlot(Habit habit, DateTime now) {
    final interval = habit.intervalHours ?? 1;
    final start = habit.startDate;

    // startDate'den bu yana kaç slot geçti?
    final elapsedHours = now.difference(start).inHours;
    final slotIndex = (elapsedHours / interval).floor();

    return start.add(Duration(hours: slotIndex * interval));
  }

  // ── Haftalık ─────────────────────────────────────────────────────────────────

  static DateTime _weeklySlot(Habit habit, DateTime now) {
    final today = _dailySlot(now);
    final days = habit.weeklyDays.isEmpty
        ? [now.weekday] // hedef gün tanımlanmamışsa bugün
        : habit.weeklyDays;

    // Bugün veya geriye doğru en yakın hedef günü bul
    for (int offset = 0; offset <= 7; offset++) {
      final candidate = today.subtract(Duration(days: offset));
      if (days.contains(candidate.weekday)) return candidate;
    }
    return today;
  }

  static DateTime? _prevWeeklySlot(Habit habit, DateTime currentSlot) {
    final days = habit.weeklyDays.isEmpty ? null : habit.weeklyDays;
    if (days == null) return currentSlot.subtract(const Duration(days: 7));

    // currentSlot'tan geriye doğru bir önceki hedef günü bul
    for (int offset = 1; offset <= 7; offset++) {
      final candidate = currentSlot.subtract(Duration(days: offset));
      if (days.contains(candidate.weekday)) return candidate;
    }
    return null;
  }

  // ── Tamamlanma Kontrolü ──────────────────────────────────────────────────────

  /// [slot] slotunun [habit.completionDates] içinde kayıtlı olup olmadığını kontrol eder.
  static bool isSlotCompleted(Habit habit, DateTime slot) {
    return habit.completionDates.any((d) => _sameSlot(d, slot, habit));
  }

  static bool _sameSlot(DateTime a, DateTime b, Habit habit) {
    switch (habit.periodType) {
      case PeriodType.daily:
      case PeriodType.weekly:
        return a.year == b.year && a.month == b.month && a.day == b.day;
      case PeriodType.hourly:
        final interval = habit.intervalHours ?? 1;
        final aDiff = a.difference(habit.startDate).inHours;
        final bDiff = b.difference(habit.startDate).inHours;
        return (aDiff / interval).floor() == (bDiff / interval).floor();
    }
  }

  // ── Zincir Durumu ────────────────────────────────────────────────────────────

  /// Şu anda zincirin kırık olup olmadığını döner.
  ///
  /// Kırık koşulu: önceki slot tamamlanmamış VE o slot artık geçmişte.
  static bool isChainBroken(Habit habit, DateTime now) {
    final prev = previousSlot(habit, now);
    if (prev == null) return false;

    // startDate'den önce oluşan önceki slot → kırık sayılmaz
    if (prev.isBefore(habit.startDate)) return false;

    return !isSlotCompleted(habit, prev);
  }

  // ── Streak Hesaplama ─────────────────────────────────────────────────────────

  /// [habit.completionDates] listesinden geriye doğru sayarak
  /// kesintisiz tamamlanan slot sayısını hesaplar.
  static int computeStreak(Habit habit, DateTime now) {
    if (habit.completionDates.isEmpty) return 0;

    int streak = 0;
    DateTime? slotToCheck = currentSlot(habit, now);
    if (slotToCheck == null) return 0;

    // Şimdiki slot tamamlanmamışsa bir öncekinden başla
    if (!isSlotCompleted(habit, slotToCheck)) {
      slotToCheck = previousSlot(habit, now);
      if (slotToCheck == null) return 0;
    }

    // Geriye doğru sayıkla
    while (slotToCheck != null &&
        !slotToCheck.isBefore(habit.startDate) &&
        isSlotCompleted(habit, slotToCheck)) {
      streak++;
      final prev = _previousSlotFrom(habit, slotToCheck);
      if (prev == null || prev == slotToCheck) break;
      slotToCheck = prev;
    }

    return streak;
  }

  static DateTime? _previousSlotFrom(Habit habit, DateTime slot) {
    return switch (habit.periodType) {
      PeriodType.daily => slot.subtract(const Duration(days: 1)),
      PeriodType.hourly => slot.subtract(
          Duration(hours: habit.intervalHours ?? 1),
        ),
      PeriodType.weekly => _prevWeeklySlot(habit, slot),
    };
  }
}
