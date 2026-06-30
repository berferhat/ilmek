import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/habit.dart';
import '../data/models/period_type.dart';

/// Yerel bildirim işlemlerini yöneten servis.
///
/// Kullanım:
/// ```dart
/// final service = NotificationService();
/// await service.initialize();
/// await service.scheduleHabitReminder(habit);
/// ```
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ── Android Bildirim Kanalı ──────────────────────────────────────────────────

  static const _channelId = 'ilmek_reminders';
  static const _channelName = 'İlmek Hatırlatıcıları';
  static const _channelDesc =
      'Alışkanlık takibi için günlük hatırlatmalar';

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: _channelDesc,
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    enableVibration: true,
    playSound: true,
  );

  static const DarwinNotificationDetails _iosDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const NotificationDetails _notifDetails = NotificationDetails(
    android: _androidDetails,
    iOS: _iosDetails,
  );

  // ── Başlatma ─────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    // Timezone verilerini yükle
    tz_data.initializeTimeZones();

    // Sistem saatine göre yerel timezone'u belirle
    try {
      final localTz = _guessLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTz));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // izin ayrıca isteniyor
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
    debugPrint('[NotificationService] Başlatıldı.');
  }

  // ── İzin İsteme ──────────────────────────────────────────────────────────────

  /// Android 13+ ve iOS için bildirim izni ister.
  /// [true] → izin verildi, [false] → reddedildi.
  Future<bool> requestPermissions() async {
    // iOS
    final iosGranted = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Android 13+
    final androidGranted = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return (iosGranted ?? true) && (androidGranted ?? true);
  }

  // ── Zamanlama ────────────────────────────────────────────────────────────────

  /// [habit.reminderTime] null ise işlem yapmaz.
  /// Günlük + Haftalık periyotlar için her gün belirlenen saatte,
  /// saatlik periyot için her N saatte bir bildirim planlar.
  Future<void> scheduleHabitReminder(Habit habit) async {
    if (habit.reminderTime == null) return;
    await _ensureInitialized();

    final id = _notifId(habit.id);
    await _plugin.cancel(id); // Önceki planlamayı temizle

    switch (habit.periodType) {
      case PeriodType.daily:
      case PeriodType.weekly:
        await _scheduleDailyAt(
          id: id,
          habit: habit,
          hour: habit.reminderTime!.hour,
          minute: habit.reminderTime!.minute,
        );
      case PeriodType.hourly:
        await _scheduleHourlyInterval(id: id, habit: habit);
    }

    debugPrint('[NotificationService] Planlandı: ${habit.name} (id=$id)');
  }

  Future<void> _scheduleDailyAt({
    required int id,
    required Habit habit,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year, now.month, now.day, hour, minute,
    );

    // Bugünkü saat geçmişse yarına ata
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      'İlmek zamanı! 🔗',
      '"${habit.name}" için zamanı geldi. İlmek at!',
      scheduledDate,
      _notifDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // her gün tekrar
    );
  }

  Future<void> _scheduleHourlyInterval({
    required int id,
    required Habit habit,
  }) async {
    final interval = habit.intervalHours ?? 1;
    // Bir sonraki slot başlangıcını hesapla
    final now = tz.TZDateTime.now(tz.local);
    final startDiff = now.difference(
      tz.TZDateTime.from(habit.startDate, tz.local),
    );
    final slotsElapsed = (startDiff.inHours / interval).floor();
    final nextSlot = tz.TZDateTime.from(habit.startDate, tz.local)
        .add(Duration(hours: (slotsElapsed + 1) * interval));

    await _plugin.zonedSchedule(
      id,
      'İlmek zamanı! ⏱️',
      '"${habit.name}" — ${interval} saatlik periyodun geldi.',
      nextSlot,
      _notifDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // ── İptal ────────────────────────────────────────────────────────────────────

  /// Belirli bir alışkanlığın bildirimini iptal eder.
  Future<void> cancelHabitReminder(String habitId) async {
    await _plugin.cancel(_notifId(habitId));
    debugPrint('[NotificationService] İptal edildi: $habitId');
  }

  /// Tüm planlanmış bildirimleri iptal eder.
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
    debugPrint('[NotificationService] Tüm bildirimler iptal edildi.');
  }

  // ── Yardımcılar ──────────────────────────────────────────────────────────────

  Future<void> _ensureInitialized() async {
    if (!_initialized) await initialize();
  }

  /// Alışkanlık UUID'sini int notification ID'ye çevirir (pozitif, 32-bit sınırlı).
  static int _notifId(String habitId) =>
      habitId.hashCode.abs() % 2147483647;

  static void _onNotificationTap(NotificationResponse response) {
    // Bildirime tıklanınca yapılacak işlem.
    // Adım 8'de Navigator ile ilgili alışkanlığa yönlendirme eklenebilir.
    debugPrint('[NotificationService] Bildirime tıklandı: ${response.payload}');
  }

  /// Sistemin UTC offset'ine göre yaklaşık timezone tahmini.
  static String _guessLocalTimezone() {
    final offset = DateTime.now().timeZoneOffset;
    // Türkiye UTC+3
    if (offset.inHours == 3) return 'Europe/Istanbul';
    // Batı Avrupa UTC+1/+2
    if (offset.inHours == 1) return 'Europe/London';
    if (offset.inHours == 2) return 'Europe/Berlin';
    // ABD
    if (offset.inHours == -5) return 'America/New_York';
    if (offset.inHours == -8) return 'America/Los_Angeles';
    return 'UTC';
  }
}
