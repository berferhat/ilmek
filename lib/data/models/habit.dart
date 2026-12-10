import 'package:hive/hive.dart';
import 'period_type.dart';

part 'habit.g.dart';

/// Kullanıcının takip ettiği tek bir alışkanlığı temsil eder.
@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  /// Saatlik, günlük veya haftalık periyot seçimi.
  @HiveField(2)
  PeriodType periodType;

  /// Saatlik periyotta kaç saatte bir tekrar edileceği (örn. 2 → 2 saatte bir).
  /// Günlük ve haftalık periyotta kullanılmaz (null).
  @HiveField(3)
  int? intervalHours;

  /// Haftalık periyotta hangi günlerde tamamlanacağı.
  /// 1=Pazartesi … 7=Pazar (ISO weekday).
  /// Günlük ve saatlik periyotta kullanılmaz (boş liste).
  @HiveField(4)
  List<int> weeklyDays;

  @HiveField(5)
  DateTime startDate;

  /// Günlük hatırlatıcı saati (saat ve dakika). Null ise hatırlatıcı kapalı.
  @HiveField(6)
  DateTime? reminderTime;

  /// Aktif kesintisiz seri sayısı.
  @HiveField(7)
  int streakCount;

  /// En yüksek ulaşılan seri rekoru.
  @HiveField(8)
  int bestStreak;

  /// Alışkanlığın tamamlandığı periyot başlangıç anları.
  /// Her eleman, ilgili periyodun "slot" başlangıcını temsil eder.
  @HiveField(9)
  List<DateTime> completionDates;

  /// Alışkanlık hâlâ aktif mi?
  @HiveField(10)
  bool isActive;

  /// Çöp kutusuna taşındığı an. Null ise silinmemiş demektir.
  /// 30 gün sonra otomatik olarak kalıcı silinir.
  @HiveField(11)
  DateTime? deletedAt;

  /// Akıllı hatırlatıcı aktif mi?
  /// - Günlük: 23:00'de bildirim gönderilir.
  /// - Saatlik: Her yeni slot başlangıcında bildirim gönderilir.
  @HiveField(12)
  bool smartReminderEnabled;

  bool get isDeleted => deletedAt != null;

  Habit({
    required this.id,
    required this.name,
    required this.periodType,
    required this.startDate,
    this.intervalHours,
    List<int>? weeklyDays,
    this.reminderTime,
    this.streakCount = 0,
    this.bestStreak = 0,
    List<DateTime>? completionDates,
    this.isActive = true,
    this.deletedAt,
    this.smartReminderEnabled = false,
  })  : weeklyDays = weeklyDays ?? [],
        completionDates = completionDates ?? [];

  /// Belirtilen [slotStart] anının zaten tamamlanıp tamamlanmadığını kontrol eder.
  bool isCompletedFor(DateTime slotStart) {
    return completionDates.any(
      (d) =>
          d.year == slotStart.year &&
          d.month == slotStart.month &&
          d.day == slotStart.day &&
          d.hour == slotStart.hour &&
          d.minute == slotStart.minute,
    );
  }

  /// Nesneyi kopyalar; sadece belirtilen alanları değiştirir (immutable update).
  Habit copyWith({
    String? name,
    PeriodType? periodType,
    int? intervalHours,
    List<int>? weeklyDays,
    DateTime? startDate,
    DateTime? reminderTime,
    int? streakCount,
    int? bestStreak,
    List<DateTime>? completionDates,
    bool? isActive,
    Object? deletedAt = _keep,
    bool? smartReminderEnabled,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      periodType: periodType ?? this.periodType,
      intervalHours: intervalHours ?? this.intervalHours,
      weeklyDays: weeklyDays ?? List.from(this.weeklyDays),
      startDate: startDate ?? this.startDate,
      reminderTime: reminderTime ?? this.reminderTime,
      streakCount: streakCount ?? this.streakCount,
      bestStreak: bestStreak ?? this.bestStreak,
      completionDates: completionDates ?? List.from(this.completionDates),
      isActive: isActive ?? this.isActive,
      deletedAt: identical(deletedAt, _keep) ? this.deletedAt : deletedAt as DateTime?,
      smartReminderEnabled: smartReminderEnabled ?? this.smartReminderEnabled,
    );
  }

  @override
  String toString() =>
      'Habit(id: $id, name: $name, period: $periodType, streak: $streakCount)';
}

// copyWith içinde null ile "değiştirilmedi" arasındaki farkı belirtmek için sentinel
const Object _keep = Object();
