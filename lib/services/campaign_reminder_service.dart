import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/services/notification_service.dart';

class ReminderException implements Exception {
  final String message;

  ReminderException(this.message);
  @override
  String toString() => 'ReminderException: $message';
}

class CampaignReminderService {
  final NotificationService _notificationService = NotificationService();

  // Schedule a reminder for a campaign
  Future<void> scheduleCampaignReminder(
      Campaign campaign, int remainingZikr) async {
    try {
      await _notificationService.scheduleCampaignReminder(
          campaign, remainingZikr);
    } catch (e) {
      throw ReminderException('Error scheduling campaign reminder: $e');
    }
  }

  // Cancel a reminder for a campaign
  Future<void> cancelCampaignReminder(Campaign campaign) async {
    try {
      await _notificationService.cancelCampaignReminder(campaign.id.hashCode);
    } catch (e) {
      throw ReminderException('Error cancelling campaign reminder: $e');
    }
  }

  // Update the reminder for a campaign
  Future<void> updateCampaignReminder(
      Campaign campaign, int remainingZikr) async {
    try {
      await cancelCampaignReminder(campaign);
      await scheduleCampaignReminder(campaign, remainingZikr);
    } catch (e) {
      throw ReminderException('Error updating campaign reminder: $e');
    }
  }
}
