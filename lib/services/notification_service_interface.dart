import 'package:zikr_app/models/campaign.dart';

abstract class NotificationService {
  Future<void> init();
  Future<void> scheduleCampaignReminder(Campaign campaign, int remainingZikr);
  Future<void> cancelCampaignReminder(Campaign campaign);
}