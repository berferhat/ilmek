import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../models/habit.dart';

/// Hive üzerinde alışkanlık CRUD işlemlerini yürüten repository.
///
/// Tüm okuma/yazma işlemleri bu sınıf üzerinden geçer;
/// provider katmanı bu sınıfa bağımlıdır.
class HabitRepository {
  HabitRepository(this._box);

  final Box<Habit> _box;

  // ── Fabrika ──────────────────────────────────────────────────────────────────

  /// Hive box zaten açıksa doğrudan kullanır.
  factory HabitRepository.fromHive() =>
      HabitRepository(Hive.box<Habit>(AppConstants.habitsBoxName));

  // ── Okuma ────────────────────────────────────────────────────────────────────

  /// Tüm alışkanlıkları başlangıç tarihine göre sıralı döner.
  List<Habit> getAll() {
    final habits = _box.values.toList();
    habits.sort((a, b) => a.startDate.compareTo(b.startDate));
    return habits;
  }

  /// Yalnızca aktif alışkanlıkları döner.
  List<Habit> getActive() => getAll().where((h) => h.isActive).toList();

  /// Verilen [id]'ye sahip alışkanlığı döner; bulunamazsa null.
  Habit? getById(String id) {
    try {
      return _box.values.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Box değişikliklerini dinleyen reaktif stream.
  Stream<List<Habit>> watch() => _box
      .watch()
      .map((_) => getAll());

  // ── Yazma ────────────────────────────────────────────────────────────────────

  /// Yeni alışkanlık ekler. Aktif sınır aşılırsa hata fırlatır.
  Future<void> add(Habit habit) async {
    if (getActive().length >= AppConstants.maxHabits) {
      throw HabitLimitException(
        'En fazla ${AppConstants.maxHabits} aktif alışkanlık ekleyebilirsiniz.',
      );
    }
    await _box.put(habit.id, habit);
  }

  /// Mevcut alışkanlığı günceller. Kayıt yoksa hata fırlatır.
  Future<void> update(Habit habit) async {
    if (!_box.containsKey(habit.id)) {
      throw HabitNotFoundException('Alışkanlık bulunamadı: ${habit.id}');
    }
    await _box.put(habit.id, habit);
  }

  /// Alışkanlığı kalıcı olarak siler.
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  /// Alışkanlığı silmek yerine pasif hâle getirir (soft delete).
  Future<void> deactivate(String id) async {
    final habit = getById(id);
    if (habit == null) return;
    final updated = habit.copyWith(isActive: false);
    await _box.put(id, updated);
  }

  /// Alışkanlığı pasiften aktife döndürür; limit kontrolü yapar.
  Future<void> reactivate(String id) async {
    if (getActive().length >= AppConstants.maxHabits) {
      throw HabitLimitException(
        'En fazla ${AppConstants.maxHabits} aktif alışkanlık olabilir.',
      );
    }
    final habit = getById(id);
    if (habit == null) return;
    await _box.put(id, habit.copyWith(isActive: true));
  }

  // ── Tamamlama ────────────────────────────────────────────────────────────────

  /// [slotStart] periyodunu tamamlandı olarak kaydeder ve [updatedHabit]'ı döner.
  Future<Habit> markCompleted(Habit habit, DateTime slotStart) async {
    final dates = List<DateTime>.from(habit.completionDates)..add(slotStart);
    final updated = habit.copyWith(completionDates: dates);
    await _box.put(habit.id, updated);
    return updated;
  }

  /// Tamamlanma kaydını geri alır (kullanıcı yanlışlıkla bastıysa).
  Future<Habit> unmarkCompleted(Habit habit, DateTime slotStart) async {
    final dates = habit.completionDates.where((d) {
      return !(d.year == slotStart.year &&
          d.month == slotStart.month &&
          d.day == slotStart.day &&
          d.hour == slotStart.hour &&
          d.minute == slotStart.minute);
    }).toList();
    final updated = habit.copyWith(completionDates: dates);
    await _box.put(habit.id, updated);
    return updated;
  }

  /// Streak ve bestStreak değerlerini günceller.
  Future<void> updateStreak(
    Habit habit, {
    required int streakCount,
    required int bestStreak,
  }) async {
    final updated = habit.copyWith(
      streakCount: streakCount,
      bestStreak: bestStreak,
    );
    await _box.put(habit.id, updated);
  }
}

// ── Özel İstisnalar ──────────────────────────────────────────────────────────

class HabitLimitException implements Exception {
  const HabitLimitException(this.message);
  final String message;
  @override
  String toString() => 'HabitLimitException: $message';
}

class HabitNotFoundException implements Exception {
  const HabitNotFoundException(this.message);
  final String message;
  @override
  String toString() => 'HabitNotFoundException: $message';
}
