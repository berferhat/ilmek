import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/habit.dart';
import '../../services/notification_service.dart';

/// NotificationService singleton'ına erişim sağlayan provider.
final notificationServiceProvider = Provider<NotificationService>(
  (_) => NotificationService.instance,
);

/// Bildirim izin durumunu asenkron olarak tutan provider.
/// Uygulama ilk açıldığında bir kez sorgulanır.
final notificationPermissionProvider = FutureProvider<bool>((ref) async {
  final service = ref.read(notificationServiceProvider);
  return service.requestPermissions();
});

/// Bir alışkanlık tamamlandığında veya güncellendiğinde
/// bildirimleri yeniden planlayan yardımcı fonksiyon.
///
/// Provider içinden veya doğrudan servis çağrısı olarak kullanılabilir.
Future<void> syncHabitNotification(
  NotificationService service,
  Habit habit,
) async {
  if (!habit.isActive || habit.reminderTime == null) {
    await service.cancelHabitReminder(habit.id);
  } else {
    await service.scheduleHabitReminder(habit);
  }
}
