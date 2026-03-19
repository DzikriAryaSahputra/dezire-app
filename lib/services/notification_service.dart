import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    // Menggunakan ikon bawaan Flutter yang 100% didukung Android
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('launch_background');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    
    await _notificationsPlugin.initialize(settings: settings);

    final androidImplementation = _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  // --- FUNGSI TES INSTAN (SUDAH DIPERBAIKI DENGAN LABEL NAMA) ---
  static Future<void> tampilkanNotifikasiInstan() async {
    const AndroidNotificationDetails androidSettings = AndroidNotificationDetails(
      'jadwal_channel_1', 
      'Pengingat Jadwal DeZire',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    const NotificationDetails notifDetails = NotificationDetails(android: androidSettings);
    
    await _notificationsPlugin.show(
      id: 0, 
      title: 'Notifikasi Berhasil! 🚀', 
      body: 'Sistem alarm DeZire akhirnya menyala!', 
      notificationDetails: notifDetails,
    );
  }

  // --- FUNGSI JADWAL ASLI ---
  static Future<void> jadwalkanNotifikasi({
    required int id,
    required String title,
    required String body,
    required DateTime waktuNyala,
  }) async {
    await _notificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(waktuNyala, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'jadwal_channel_1', 
          'Pengingat Jadwal DeZire',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, 
    );
  }
}