import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:tagihanku/data/models/bill_model.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(settings);
  }

  /// Schedule reminders for a bill
  /// Reminders are sent at H-7, H-3, and H-1 if the plan is premium
  Future<void> scheduleBillReminders(BillModel bill, String planType) async {
    if (bill.status == 'paid') return;

    final now = DateTime.now();
    
    // Basic reminder (H-1) for everyone
    await _scheduleNotification(
      id: bill.id.hashCode + 1,
      title: 'Tagihan Mendatang: ${bill.title}',
      body: 'Besok adalah jatuh tempo tagihan ${bill.title} sebesar Rp ${bill.amount.round()}',
      scheduledDate: bill.dueDate.subtract(const Duration(days: 1)),
    );

    // Pro Reminders (H-7, H-3)
    if (planType != 'free') {
      // H-3 Reminder
      if (bill.dueDate.subtract(const Duration(days: 3)).isAfter(now)) {
        await _scheduleNotification(
          id: bill.id.hashCode + 3,
          title: 'Ingat Tagihan: ${bill.title}',
          body: '3 hari lagi jatuh tempo tagihan ${bill.title}',
          scheduledDate: bill.dueDate.subtract(const Duration(days: 3)),
        );
      }

      // H-7 Reminder
      if (bill.dueDate.subtract(const Duration(days: 7)).isAfter(now)) {
        await _scheduleNotification(
          id: bill.id.hashCode + 7,
          title: 'Persiapkan Dana: ${bill.title}',
          body: 'Seminggu lagi jatuh tempo tagihan ${bill.title}',
          scheduledDate: bill.dueDate.subtract(const Duration(days: 7)),
        );
      }
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bill_reminders',
          'Bill Reminders',
          channelDescription: 'Notifications for upcoming bill due dates',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
