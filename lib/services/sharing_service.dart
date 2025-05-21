import 'package:share_plus/share_plus.dart';

class SharingException implements Exception {
  SharingException(this.message);
  final String message;
}

class SharingService {
  // Share an achievement on social media
  static Future<void> shareAchievement(String achievement) async {
    try {
      await Share.share(
        'I just achieved $achievement in my Zikr journey! Join me on the Zikr app!',
        subject: 'My Zikr Achievement',
      );
    } catch (e) {
      throw SharingException('Error sharing achievement: $e');
    }
  }

  // Share a campaign invitation
  static Future<void> shareCampaign(
      String campaignName, String campaignId) async {
    try {
      await Share.share(
        'Join me in the "$campaignName" Zikr campaign! Open this link in the Zikr app: zikr://campaign/$campaignId',
        subject: 'Join my Zikr Campaign',
      );
    } catch (e) {
      throw SharingException('Error sharing campaign: $e');
    }
  }
}

