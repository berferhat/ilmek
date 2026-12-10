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

  static const _channelId      = 'ilmek_reminders';
  static const _channelName    = 'İlmek Hatırlatıcıları';
  static const _channelDesc    = 'Alışkanlık takibi için günlük hatırlatmalar';
  static const _smartChannelId   = 'ilmek_smart';
  static const _smartChannelName = 'Akıllı Hatırlatıcılar';
  static const _smartChannelDesc = 'Periyot sonu / slot başı otomatik hatırlatmalar';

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

  static const _smartAndroidDetails = AndroidNotificationDetails(
    _smartChannelId,
    _smartChannelName,
    channelDescription: _smartChannelDesc,
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    icon: '@mipmap/ic_launcher',
    enableVibration: false,
    playSound: false,
  );

  static const _iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const _smartIosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: false,
    presentSound: false,
  );

  static const _notifDetails = NotificationDetails(
    android: _androidDetails,
    iOS: _iosDetails,
  );

  static const _smartNotifDetails = NotificationDetails(
    android: _smartAndroidDetails,
    iOS: _smartIosDetails,
  );

  /// Her saatlik ilmek için kaç slot önceden planlanır.
  static const _hourlySlotCount = 12;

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
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onTap,
    );

    // Android kanallarını önceden oluştur. Uygulama kapalıyken zamanlanan
    // bildirimlerin görünmesi için kanalın doğru önemde var olması gerekir.
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _smartChannelId,
        _smartChannelName,
        description: _smartChannelDesc,
        importance: Importance.high,
      ),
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

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final android = await androidImpl?.requestNotificationsPermission();

    // Android 12+ : tam zamanlı (exact) alarm izni ayrı istenir.
    // USE_EXACT_ALARM ile otomatik verilir; yine de garanti için isteriz.
    try {
      await androidImpl?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('[Notification] Exact alarm izni istenemedi: $e');
    }

    return (ios ?? true) && (android ?? true);
  }

  /// Cihazda tam zamanlı alarm kurulabilir mi?
  Future<bool> _canScheduleExact() async {
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return true; // iOS vb.
    final can = await androidImpl.canScheduleExactNotifications();
    return can ?? true;
  }

  /// Exact izni varsa exact, yoksa inexact modu döner.
  Future<AndroidScheduleMode> _scheduleMode() async {
    return await _canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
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
      androidScheduleMode: await _scheduleMode(),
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
      androidScheduleMode: await _scheduleMode(),
    );
  }

  // ── Akıllı Hatırlatıcı ───────────────────────────────────────────────────────

  /// Periyoda göre akıllı hatırlatıcı planlar.
  /// - Günlük / Haftalık: Her gün 23:00'de bildirim.
  /// - Saatlik: Sonraki [_hourlySlotCount] slot başında bildirim.
  ///
  /// [habit.smartReminderEnabled] false ise hemen iptal eder.
  Future<void> scheduleSmartReminder(Habit habit) async {
    await _ensureInit();
    // Önce mevcut akıllı bildirimleri temizle
    await cancelSmartReminder(habit.id);

    if (!habit.smartReminderEnabled || !habit.isActive || habit.isDeleted) {
      return;
    }

    switch (habit.periodType) {
      case PeriodType.daily:
      case PeriodType.weekly:
        await _scheduleSmartDaily(habit);
      case PeriodType.hourly:
        await _scheduleSmartHourlySlots(habit);
    }
  }

  Future<void> _scheduleSmartDaily(Habit habit) async {
    final id = _smartNotifId(habit.id);
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 23, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: id,
      title: '⏰ Son 1 saat kaldı!',
      body: '"${habit.name}" — Bugün tamamladın mı? Zinciri kırma!',
      scheduledDate: scheduled,
      notificationDetails: _smartNotifDetails,
      androidScheduleMode: await _scheduleMode(),
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleSmartHourlySlots(Habit habit) async {
    final interval = habit.intervalHours ?? 1;
    final now = tz.TZDateTime.now(tz.local);
    final start = tz.TZDateTime.from(habit.startDate, tz.local);

    // İlk slot (alışkanlık kurulduğundaki slot) atlanır; bir sonrakinden başla
    var nextSlot = start;
    while (!nextSlot.isAfter(now)) {
      nextSlot = nextSlot.add(Duration(hours: interval));
    }

    final baseId = _smartNotifId(habit.id);
    final mode = await _scheduleMode();
    for (int i = 0; i < _hourlySlotCount; i++) {
      final slotTime = nextSlot.add(Duration(hours: interval * i));
      await _plugin.zonedSchedule(
        id: baseId + i,
        title: 'Yeni periyot başladı! ⏱️',
        body: '"${habit.name}" — $interval saatlik periyodun geldi, ilmek at!',
        scheduledDate: slotTime,
        notificationDetails: _smartNotifDetails,
        androidScheduleMode: mode,
      );
    }
    debugPrint('[SmartNotif] ${habit.name}: $_hourlySlotCount slot planlandı.');
  }

  // ── İptal ────────────────────────────────────────────────────────────────────

  Future<void> cancelHabitReminder(String habitId) async =>
      _plugin.cancel(id: _notifId(habitId));

  /// Akıllı hatırlatıcıları iptal eder (hem günlük hem saatlik slotlar).
  Future<void> cancelSmartReminder(String habitId) async {
    final baseId = _smartNotifId(habitId);
    // Günlük (tek ID) ve saatlik slotlar (baseId … baseId+N-1)
    for (int i = 0; i < _hourlySlotCount; i++) {
      await _plugin.cancel(id: baseId + i);
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  // ── Yardımcılar ──────────────────────────────────────────────────────────────

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  static int _notifId(String habitId) =>
      habitId.hashCode.abs() % 100000000;

  /// Akıllı hatırlatıcı için baz ID (kullanıcı hatırlatıcısıyla çakışmaz).
  /// Saatlik slotlar: baseId, baseId+1, …, baseId+(_hourlySlotCount-1)
  static int _smartNotifId(String habitId) =>
      1000000000 + habitId.hashCode.abs() % 100000000;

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
