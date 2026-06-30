import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/streak_calculator.dart';
import '../../data/models/habit.dart';
import '../../data/models/period_type.dart';
import '../../data/repositories/habit_repository.dart';

// ── Repository Provider ──────────────────────────────────────────────────────

/// Repository örneğini tutan provider; override için de kullanılabilir (test).
final habitRepositoryProvider = Provider<HabitRepository>(
  (_) => HabitRepository.fromHive(),
);

// ── Habit List Provider ──────────────────────────────────────────────────────

/// Tüm alışkanlıkların (aktif + pasif) anlık listesi.
/// UI katmanı bu provider'ı dinler.
final habitListProvider =
    NotifierProvider<HabitListNotifier, List<Habit>>(HabitListNotifier.new);

// ── Habit List Notifier ──────────────────────────────────────────────────────

class HabitListNotifier extends Notifier<List<Habit>> {
  late HabitRepository _repo;

  @override
  List<Habit> build() {
    _repo = ref.watch(habitRepositoryProvider);
    return _repo.getAll();
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────────

  /// Yeni alışkanlık ekler ve state'i günceller.
  /// Hata durumunu çağırana fırlatır (UI snackbar gösterir).
  Future<void> addHabit({
    required String name,
    required PeriodType periodType,
    required DateTime startDate,
    int? intervalHours,
    List<int>? weeklyDays,
    DateTime? reminderTime,
  }) async {
    final habit = Habit(
      id: const Uuid().v4(),
      name: name,
      periodType: periodType,
      startDate: startDate,
      intervalHours: intervalHours,
      weeklyDays: weeklyDays,
      reminderTime: reminderTime,
    );
    await _repo.add(habit);
    state = _repo.getAll();
  }

  /// Mevcut alışkanlığın düzenlenebilir alanlarını günceller.
  Future<void> updateHabit(
    String id, {
    String? name,
    PeriodType? periodType,
    DateTime? startDate,
    int? intervalHours,
    List<int>? weeklyDays,
    DateTime? reminderTime,
  }) async {
    final habit = _repo.getById(id);
    if (habit == null) return;

    final updated = habit.copyWith(
      name: name,
      periodType: periodType,
      startDate: startDate,
      intervalHours: intervalHours,
      weeklyDays: weeklyDays,
      reminderTime: reminderTime,
    );
    await _repo.update(updated);
    state = _repo.getAll();
  }

  /// Alışkanlığı tamamen siler.
  Future<void> deleteHabit(String id) async {
    await _repo.delete(id);
    state = _repo.getAll();
  }

  /// Alışkanlığı pasife alır (arşivler).
  Future<void> deactivateHabit(String id) async {
    await _repo.deactivate(id);
    state = _repo.getAll();
  }

  /// Arşivden geri getirir.
  Future<void> reactivateHabit(String id) async {
    await _repo.reactivate(id);
    state = _repo.getAll();
  }

  // ── "İlmek At" — Tamamlama İşlemi ───────────────────────────────────────────

  /// Kullanıcı "İlmek At" butonuna bastığında çağrılır.
  ///
  /// 1. Mevcut slot'u hesaplar.
  /// 2. Daha önce tamamlanmamışsa tamamlama kaydeder.
  /// 3. Streak hesaplayıp günceller.
  /// 4. State'i yeniler.
  ///
  /// Eğer zaten tamamlanmışsa [AlreadyCompletedException] fırlatır.
  Future<CompleteResult> completeHabit(String id) async {
    final habit = _repo.getById(id);
    if (habit == null) throw HabitNotFoundException('Alışkanlık bulunamadı: $id');

    final now = DateTime.now();
    final slot = StreakCalculator.currentSlot(habit, now);
    if (slot == null) throw StateError('Alışkanlık henüz başlamamış.');

    if (StreakCalculator.isSlotCompleted(habit, slot)) {
      throw AlreadyCompletedException('Bu periyot zaten tamamlandı.');
    }

    // Tamamlama kaydı
    final afterCompletion = await _repo.markCompleted(habit, slot);

    // Streak yeniden hesapla
    final newStreak = StreakCalculator.computeStreak(afterCompletion, now);
    final newBest = newStreak > afterCompletion.bestStreak
        ? newStreak
        : afterCompletion.bestStreak;

    await _repo.updateStreak(
      afterCompletion,
      streakCount: newStreak,
      bestStreak: newBest,
    );

    state = _repo.getAll();

    return CompleteResult(
      newStreak: newStreak,
      isNewRecord: newBest > habit.bestStreak,
    );
  }
}

// ── Türetilmiş Provider'lar ──────────────────────────────────────────────────

/// Yalnızca aktif alışkanlıklar (ev ekranı için).
final activeHabitsProvider = Provider<List<Habit>>((ref) {
  return ref.watch(habitListProvider).where((h) => h.isActive).toList();
});

/// Tek bir alışkanlık (detay ekranı için).
final habitByIdProvider = Provider.family<Habit?, String>((ref, id) {
  return ref.watch(habitListProvider).where((h) => h.id == id).firstOrNull;
});

/// Bugün tamamlanan alışkanlık sayısı (özet kartı için).
final todayCompletedCountProvider = Provider<int>((ref) {
  final habits = ref.watch(activeHabitsProvider);
  final now = DateTime.now();
  return habits
      .where((h) {
        final slot = StreakCalculator.currentSlot(h, now);
        return slot != null && StreakCalculator.isSlotCompleted(h, slot);
      })
      .length;
});

// ── Yardımcı Sonuç Sınıfı ───────────────────────────────────────────────────

class CompleteResult {
  const CompleteResult({required this.newStreak, required this.isNewRecord});
  final int newStreak;
  final bool isNewRecord;
}

class AlreadyCompletedException implements Exception {
  const AlreadyCompletedException(this.message);
  final String message;
  @override
  String toString() => 'AlreadyCompletedException: $message';
}
