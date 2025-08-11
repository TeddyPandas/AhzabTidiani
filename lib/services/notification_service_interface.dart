import 'package:zikr_app/models/campaign.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

abstract class NotificationServiceI {
  Future<void> init();
  Future<void> show({
    required int id,
    required String title,
    required String body,
  });
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  });
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required Time time,
  });
  Future<void> cancelNotification(int id);
  Future<void> scheduleCampaignReminder(Campaign campaign, int remainingZikr);
  Future<void> cancelCampaignReminder(int id);
  Future<void> updateCampaignReminder(Campaign campaign, int remainingZikr);
}

class NotificationException implements Exception {
  final String message;
  NotificationException(this.message);
}