import 'package:flutter/material.dart';
import 'package:zikr_app/models/campaign.dart';

abstract class NotificationServiceInterface {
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
    required TimeOfDay time,
  });
  Future<void> scheduleCampaignReminder(Campaign campaign, int remainingZikr);
  Future<void> cancelCampaignReminder(int id);
  Future<void> updateCampaignReminder(Campaign campaign, int remainingZikr);
}
