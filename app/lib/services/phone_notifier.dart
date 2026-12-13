import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart';

import '../models/alert_style.dart';
import '../models/reminder.dart';
import 'reminder_service.dart';

class PhoneNotifier implements Notifier {
  // Android fixes a channel's sound when it is created: a new sound needs a new id.
  static const _retiredChannel = 'reminders';

  static final _details = {
    AlertStyle.standard: NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders_standard',
        'Habit reminders',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        sound: const RawResourceAndroidNotificationSound('reminder_standard'),
        vibrationPattern: _pulses(count: 5, on: 500, off: 500),
      ),
    ),
    AlertStyle.alarm: NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders_alarm',
        'Habit reminders (alarm)',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        sound: const RawResourceAndroidNotificationSound('reminder_alarm'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        vibrationPattern: _pulses(count: 30, on: 1000, off: 1000),
      ),
    ),
  };

  static Int64List _pulses({required int count, required int on, required int off}) =>
      Int64List.fromList([0, for (var i = 0; i < count; i++) ...[on, off]]);

  final _plugin = FlutterLocalNotificationsPlugin();

  late final Future<FlutterLocalNotificationsPlugin> _ready = _initialize();

  Future<FlutterLocalNotificationsPlugin> _initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    await _android?.deleteNotificationChannel(channelId: _retiredChannel);
    return _plugin;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> requestPermission() async {
    await _ready;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> schedule(Reminder reminder, AlertStyle style) async => (await _ready).zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: TZDateTime.from(reminder.time, UTC),
        notificationDetails: _details[style]!,
        // Some phones hold back every other kind of alarm while the screen is off.
        androidScheduleMode: AndroidScheduleMode.alarmClock,
      );

  @override
  Future<void> cancel(int id) async => (await _ready).cancel(id: id);

  @override
  Future<void> cancelAll() async => (await _ready).cancelAll();
}
