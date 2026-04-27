import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );
  }

  static Future<void> scheduleBillReminder(BillModel bill) async {
    // Schedule for 1 day before due date at 09:00 AM
    final scheduleDate = bill.dueDate.subtract(const Duration(days: 1));
    final notificationTime = DateTime(
      scheduleDate.year,
      scheduleDate.month,
      scheduleDate.day,
      9, 0, // 09:00 AM
    );

    if (notificationTime.isBefore(DateTime.now())) return;

    await _notificationsPlugin.zonedSchedule(
      bill.id.hashCode,
      'Pengingat Tagihan: ${bill.title}',
      'Tagihan ${bill.title} sebesar Rp ${bill.amount.toInt()} akan jatuh tempo besok!',
      tz.TZDateTime.from(notificationTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bill_reminders',
          'Pengingat Tagihan',
          channelDescription:
              'Notifikasi untuk mengingatkan jatuh tempo tagihan',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelNotification(String billId) async {
    await _notificationsPlugin.cancel(billId.hashCode);
  }
}
