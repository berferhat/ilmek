import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/habit.dart';
import '../data/models/period_type.dart';

/// Yerel bildirim işlemlerini yöneten servis.
/// flutter_local_notifications ^22.0.1 (named-parameter API)
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ── Kanal sabitleri ──────────────────────────────────────────────────────────

  static const _channelId   = 'ilmek_reminders';
  static const _channelName = 'İlmek Hatırlatıcıları';
  static const _channelDesc = 'Alışkanlık takibi için günlük hatırlatmalar';

  static const _androidDetails = AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: _channelDesc,
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    enableVibration: true,
    playSound: true,
  );

  static const _iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const _notifDetails = NotificationDetails(
    android: _androidDetails,
    iOS: _iosDetails,
  );

  // ── Başlatma ─────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(_guessTimezone()));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    }

    // v20+ : initialize() artık named parametreli
    await _plugin.initialize(
      initializationSettings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onTap,
    );

    _initialized = true;
    debugPrint('[Notification] Başlatıldı.');
  }

  // ── İzin ────────────────────────────────────────────────────────────────────

  Future<bool> requestPermissions() async {
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    final android = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return (ios ?? true) && (android ?? true);
  }

  // ── Planlama ─────────────────────────────────────────────────────────────────

  Future<void> scheduleHabitReminder(Habit habit) async {
    if (habit.reminderTime == null) return;
    await _ensureInit();

    final id = _notifId(habit.id);
    // v20+: cancel() named parametreli
    await _plugin.cancel(id: id);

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
        await _scheduleHourly(id: id, habit: habit);
    }
  }

  Future<void> _scheduleDailyAt({
    required int id,
    required Habit habit,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    // v20+: zonedSchedule() named parametreli
    await _plugin.zonedSchedule(
      id: id,
      title: 'İlmek zamanı! 🔗',
      body: '"${habit.name}" için zamanı geldi. İlmek at!',
      scheduledDate: scheduled,
      notificationDetails: _notifDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleHourly({
    required int id,
    required Habit habit,
  }) async {
    final interval = habit.intervalHours ?? 1;
    final now = tz.TZDateTime.now(tz.local);
    final start = tz.TZDateTime.from(habit.startDate, tz.local);
    final elapsed = now.difference(start).inHours;
    final nextSlot = start.add(Duration(hours: ((elapsed / interval).floor() + 1) * interval));

    await _plugin.zonedSchedule(
      id: id,
      title: 'İlmek zamanı! ⏱️',
      body: '"${habit.name}" — ${interval} saatlik periyodun geldi.',
      scheduledDate: nextSlot,
      notificationDetails: _notifDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // ── İptal ────────────────────────────────────────────────────────────────────

  Future<void> cancelHabitReminder(String habitId) async =>
      _plugin.cancel(id: _notifId(habitId));

  Future<void> cancelAll() => _plugin.cancelAll();

  // ── Yardımcılar ──────────────────────────────────────────────────────────────

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  static int _notifId(String habitId) =>
      habitId.hashCode.abs() % 2147483647;

  static void _onTap(NotificationResponse r) {
    debugPrint('[Notification] Tıklandı: ${r.payload}');
  }

  static String _guessTimezone() {
    final h = DateTime.now().timeZoneOffset.inHours;
    return switch (h) {
      3  => 'Europe/Istanbul',
      2  => 'Europe/Berlin',
      1  => 'Europe/London',
      0  => 'UTC',
      -5 => 'America/New_York',
      -8 => 'America/Los_Angeles',
      _  => 'UTC',
    };
  }
}
