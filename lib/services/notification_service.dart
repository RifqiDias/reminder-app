import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder.dart';

/// Service untuk mengelola local notification:
/// - inisialisasi plugin dan channel
/// - request permission
/// - schedule dan cancel
/// - konfigurasi timezone lokal
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<bool>? _permissionRequest;
  bool _timeZoneReady = false;
  static const _channelId = 'reminders_channel_v2';

  /// Inisialisasi plugin notifikasi dan membuat channel Android.
  /// Wajib dipanggil sebelum scheduling.
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Reminders',
        description: 'Reminder notifications',
        importance: Importance.max,
      ),
    );

    await _configureLocalTimeZone();
  }

  /// Meminta izin notifikasi (Android/iOS).
  /// Diserialisasi agar tidak ada request permission ganda.
  Future<bool> requestPermissions() async {
    final existingRequest = _permissionRequest;
    if (existingRequest != null) {
      return existingRequest;
    }

    final completer = Completer<bool>();
    _permissionRequest = completer.future;

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    try {
      final androidGranted =
          await androidPlugin?.requestNotificationsPermission() ?? true;
      await androidPlugin?.requestExactAlarmsPermission();

      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final iosGranted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      completer.complete(androidGranted && (iosGranted ?? true));
    } catch (_) {
      completer.complete(false);
    } finally {
      _permissionRequest = null;
    }

    return completer.future;
  }

  /// Mengecek status izin notifikasi di OS (Android).
  /// Untuk iOS akan mengembalikan true jika tidak bisa dicek langsung.
  Future<bool> areNotificationsEnabled() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await androidPlugin?.areNotificationsEnabled() ?? true;
  }

  /// Menjadwalkan notifikasi sesuai waktu reminder.
  /// Jika reminder sudah selesai, notifikasinya akan dibatalkan.
  Future<void> scheduleReminder(Reminder reminder) async {
    if (reminder.isCompleted) {
      await cancelReminder(reminder.notificationId);
      return;
    }

    await _ensureTimeZoneReady();
    final scheduledDate = tz.TZDateTime.from(reminder.dateTime, tz.local);
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Reminders',
      channelDescription: 'Reminder notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canUseExact =
        await androidPlugin?.canScheduleExactNotifications() ?? false;

    await _plugin.zonedSchedule(
      reminder.notificationId,
      reminder.title,
      reminder.description.isEmpty ? 'Reminder' : reminder.description,
      scheduledDate,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: canUseExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Membatalkan notifikasi berdasarkan ID.
  Future<void> cancelReminder(int notificationId) async {
    if (notificationId == 0) {
      return;
    }
    await _plugin.cancel(notificationId);
  }

  /// Mengatur timezone lokal agar jadwal notifikasi akurat.
  Future<void> _configureLocalTimeZone() async {
    try {
      tz.initializeTimeZones();
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      _timeZoneReady = true;
    } catch (_) {
      _timeZoneReady = false;
    }
  }

  /// Memastikan konfigurasi timezone sudah siap sebelum scheduling.
  Future<void> _ensureTimeZoneReady() async {
    if (_timeZoneReady) {
      return;
    }
    await _configureLocalTimeZone();
  }
}
