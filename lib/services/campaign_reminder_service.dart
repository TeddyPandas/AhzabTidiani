import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/services/notification_service.dart';

class ReminderException extends Exception {
  ReminderException(this.message);
  final String message;
}

class CampaignReminderService {
  final NotificationService _notificationService = NotificationService();

  // Schedule a reminder for a campaign
  Future<void> scheduleCampaignReminder(Campaign campaign, int remainingZikr) async {
    try {
      await _notificationService.scheduleCampaignReminder(
        id: campaign.id.hashCode,
        campaignName: campaign.name,
        endDate: campaign.endDate,
        remainingZikr: remainingZikr,
      );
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
  Future<void> updateCampaignReminder(Campaign campaign, int remainingZikr) async {
    try {
      await cancelCampaignReminder(campaign);
      await scheduleCampaignReminder(campaign, remainingZikr);
    } catch (e) {
      throw ReminderException('Error updating campaign reminder: $e');
    }
  }
}

