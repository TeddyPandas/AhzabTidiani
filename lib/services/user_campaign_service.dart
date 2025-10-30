import 'package:zikr_app/models/user_campaign.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserCampaignService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<UserCampaign>> getUserCampaigns(String userId) async {
    final response = await _supabase.from('user_campaigns').select().eq('user_id', userId);
    return (response as List).map((json) => UserCampaign.fromJson(json)).toList();
  }

  Future<void> registerUserToCampaign(String userId, String campaignId) async {
    // Check if the user is already registered to the campaign
    final existingEntry = await _supabase
        .from('user_campaigns')
        .select()
        .eq('user_id', userId)
        .eq('campaign_id', campaignId)
        .limit(1);

    if (existingEntry.isEmpty) {
      await _supabase.from('user_campaigns').insert({
        'user_id': userId,
        'campaign_id': campaignId,
        'joined_date': DateTime.now().toIso8601String(),
      });
    }
  }
}
