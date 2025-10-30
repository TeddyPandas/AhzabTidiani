import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/task.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CampaignService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Récupère toutes les campagnes et leurs tasks
  Future<List<Campaign>> getCampaigns() async {
    final List<Campaign> result = [];
    final res = await _supabase
        .from('campaigns')
        .select()
        .order('created_at', ascending: false) as List<dynamic>?;

    if (res == null) return result;

    for (final row in res) {
      final Map<String, dynamic> c = Map<String, dynamic>.from(row as Map);
      // fetch tasks for this campaign
      final tasksRes = await _supabase
          .from('tasks')
          .select()
          .eq('campaign_id', c['id']) as List<dynamic>?;
      final tasks = <Task>[];
      if (tasksRes != null) {
        for (final t in tasksRes) {
          tasks.add(Task.fromJson(Map<String, dynamic>.from(t as Map)));
        }
      }
      // try to fetch creator name if not embedded
      String? creatorName;
      if (c['created_by'] != null) {
        final prof = await _supabase
            .from('profiles')
            .select('display_name')
            .eq('id', c['created_by'])
            .maybeSingle();
        if (prof != null && prof['display_name'] != null)
          creatorName = prof['display_name'] as String;
      }
      c['tasks'] = tasks.map((t) => t.toJson()).toList();
      c['creator_name'] = creatorName;
      result.add(Campaign.fromJson(c));
    }
    return result;
  }

  Future<Campaign?> getCampaignById(String campaignId) async {
    final res = await _supabase
        .from('campaigns')
        .select()
        .eq('id', campaignId)
        .maybeSingle();
    if (res == null) return null;
    final Map<String, dynamic> c = Map<String, dynamic>.from(res as Map);
    final tasksRes = await _supabase
        .from('tasks')
        .select()
        .eq('campaign_id', campaignId) as List<dynamic>?;
    final tasks = <Task>[];
    if (tasksRes != null) {
      for (final t in tasksRes) {
        tasks.add(Task.fromJson(Map<String, dynamic>.from(t as Map)));
      }
    }
    c['tasks'] = tasks.map((t) => t.toJson()).toList();
    // creator name
    if (c['created_by'] != null) {
      final prof = await _supabase
          .from('profiles')
          .select('display_name')
          .eq('id', c['created_by'])
          .maybeSingle();
      if (prof != null && prof['display_name'] != null)
        c['creator_name'] = prof['display_name'];
    }
    return Campaign.fromJson(c);
  }

  Future<void> updateTaskRemainingNumber(
      String campaignId, String taskId, int newRemainingNumber) async {
    // In a real application, you might want to consider transaction for this operation
    // to ensure atomicity if multiple users are updating the same task.
    await _supabase
        .from('tasks')
        .update({'remaining_number': newRemainingNumber}).eq('id', taskId);
  }

  Future<void> createCampaign(Campaign campaign) async {
    await _supabase.from('campaigns').insert(campaign.toJson());
    // If tasks are created along with the campaign, they would be inserted here too.
    // For simplicity, assuming tasks are part of campaign creation in toJson or handled separately.
  }

  Future<List<Campaign>> getCreatedCampaigns(String userId) async {
    final response = await _supabase
        .from('campaigns')
        .select('*, tasks(*)')
        .eq('created_by', userId);
    return (response as List).map((json) => Campaign.fromJson(json)).toList();
  }
}
