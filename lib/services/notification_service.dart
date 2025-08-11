import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/services/notification_service_interface.dart';
import 'package:zikr_app/notification_constants.dart';

class NotificationService implements NotificationServiceI {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: false,
      requestBadgePermission: false,
      requestAlertPermission: false,
    );
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings).catchError((e) {
      throw Exception('Failed to initialize notification plugin: $e');
    });

    try {
      tz.initializeDatabase([]);
      tz.setLocalLocation(tz.getLocation('UTC'));
    } catch (e) {
      print("Error initializing timezone database: $e");
    }
    
    if (Platform.isIOS) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationConstants.zikrChannelId,
            NotificationConstants.zikrChannelName,
            channelDescription: 'Notifications for general app updates',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      throw NotificationException('Failed to show notification: $e');
    }
  }

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationConstants.zikrChannelId,
            NotificationConstants.zikrChannelName,
            channelDescription: 'Notifications for scheduled tasks',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      throw NotificationException('Failed to schedule notification: $e');
    }
  }

  tz.TZDateTime nextInstanceOfTime(Time time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  @override
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required Time time,
  }) async {
    try {
      await scheduleNotification(
        id: id,
        title: title,
        body: body,
        scheduledDate: nextInstanceOfTime(time),
      );
    } catch (e) {
        print('Error scheduling notification: $e');
    }
  }

  @override
  Future<void> cancelNotification(int id) async {
    try {
      await flutterLocalNotificationsPlugin.cancel(id);
    } catch (e) {
      throw NotificationException('Failed to cancel notification with id $id: $e');
    }
  }

  @override
  Future<void> scheduleCampaignReminder(
      Campaign campaign, int remainingZikr) async {
    try {
      final scheduledDate = campaign.endDate;
      await scheduleNotification(
        id: campaign.id.hashCode,
        title: 'Reminder: Complete Your Campaign!',
        body:
            'Finish "${campaign.name}" by the end date! You have $remainingZikr Zikr remaining.',
        scheduledDate: scheduledDate.subtract(const Duration(days: 1)),
      );
    } catch (e) {
      throw NotificationException('Failed to schedule campaign reminder: $e');
    }
  }

  @override
  Future<void> cancelCampaignReminder(int id) async {
    try {
      await cancelNotification(id);
    } catch (e) {
      throw NotificationException('Failed to cancel campaign reminder: $e');
    }
  }

  @override
  Future<void> updateCampaignReminder(
      Campaign campaign, int remainingZikr) async {
    try {
      await scheduleCampaignReminder(campaign, remainingZikr);
    } catch (e) {
      throw NotificationException('Failed to update campaign reminder: $e');
    }
  }
}