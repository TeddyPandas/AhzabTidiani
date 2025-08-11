import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/models/campaign.dart';

final userCampaignsProvider = FutureProvider.autoDispose<List<Campaign>>((ref) async {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser!.id;

  final response = await supabase
      .from('campaigns')
      .select('*, tasks(*)')
      .eq('created_by', userId)
      .order('start_date', ascending: true);

  final List<dynamic> data = response as List<dynamic>;
  return data.map((json) => Campaign.fromJson(json)).toList();
});

final campaignProvider = StateNotifierProvider<CampaignNotifier, AsyncValue<List<Campaign>>>((ref) {
  return CampaignNotifier();
});

class CampaignNotifier extends StateNotifier<AsyncValue<List<Campaign>>> {
  CampaignNotifier()
      : super(const AsyncValue.loading()) {
    loadCampaigns();
  }

  String _currentFilter = 'All';
  String _currentSort = 'Name';

  Future<void> loadCampaigns() async {
    state = const AsyncValue.loading();
    try {
      final campaigns = await _loadPublicCampaigns();
      state = AsyncValue.data(_filterAndSort(campaigns, _currentFilter, _currentSort));
    } 
    catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // Load all public campaigns from the database
  Future<List<Campaign>> _loadPublicCampaigns() async {
    try {
      final response = await Supabase.instance.client
          .from('campaigns').select('*, tasks(*)').eq('is_public', true).order('start_date', ascending: true);

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) => Campaign.fromJson(json))
          .map((json) => Campaign.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error loading campaign: $e');
  }
    
  }

  // Load a private campaign using an access code
  Future<void> loadPrivateCampaign(String accessCode) async {
    try {
      final response = await Supabase.instance.client
          .from('campaigns').select('*, tasks(*)').eq('access_code', accessCode).single();

      final data = response;
        final privateCampaign = Campaign.fromJson(data);
        state = state.whenData((campaigns) {
          if (campaigns.any((c) => c.id == privateCampaign.id)) {
            return campaigns;
          }
          return _filterAndSort([...campaigns, privateCampaign], _currentFilter, _currentSort);
        });
        } catch (e) {
      // Handle error (e.g., invalid access code)
      print('Error loading private campaign: $e');
    }
  }

  Future<void> reloadAllCampaigns() async {
    try {
      state = const AsyncValue.loading();
      final campaigns = await _loadPublicCampaigns();
      state = AsyncValue.data(_filterAndSort(campaigns, _currentFilter, _currentSort));
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // Create a new campaign
  Future<void> createCampaign(Campaign campaign) async {
    try {
      final response = await Supabase.instance.client.from('campaigns').insert(campaign.toJson()).select().single();
      final data = response;
      final newCampaign = Campaign.fromJson(data);
      state = state.whenData((campaigns) {
        return _filterAndSort([...campaigns, newCampaign], _currentFilter, _currentSort);
      });
        } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
    }
  }

  // Update an existing campaign
  Future<void> updateCampaign(Campaign campaign) async {
    try {
      final response = await Supabase.instance.client.from('campaigns').update(campaign.toJson()).eq('id', campaign.id).select().single();
      final data = response;
      final updatedCampaign = Campaign.fromJson(data);
      state = state.whenData((campaigns) {
        return _filterAndSort(campaigns.map((c) => c.id == updatedCampaign.id ? updatedCampaign : c).toList(), _currentFilter, _currentSort);
      });
        } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
    }
  }

  // Delete a campaign
  Future<void> deleteCampaign(String campaignId) async {
    try {
      await Supabase.instance.client.from('campaigns').delete().eq('id', campaignId).select();
      reloadAllCampaigns();
    } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
    }
  }

  // Helper method to filter and sort campaigns
  List<Campaign> _filterAndSort(List<Campaign> campaigns, String filter, String sort) {
    List<Campaign> filtered = (filter == 'All')
        ? campaigns
        : campaigns.where((c) => c.category == filter).toList();

    switch (sort) {
      case 'Name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Category':
        filtered.sort((a, b) => a.category.compareTo(b.category));
        break;
      case 'Start Date':
        filtered.sort((a, b) => a.startDate.compareTo(b.startDate));
        break;
      case 'End Date':
        filtered.sort((a, b) => a.endDate.compareTo(b.endDate));
        break;
    }

    return filtered;
  }

  // Method to set the filter and apply it
  void setFilter(String category) {
    _currentFilter = category;
    state.whenData((campaigns) {
      state = AsyncValue.data(_filterAndSort(campaigns, _currentFilter, _currentSort));
    });
  }

  // Method to set the sort order and apply it
  void setSort(String sortType) {
    _currentSort = sortType;
    state.whenData((campaigns) {
      state = AsyncValue.data(_filterAndSort(campaigns, _currentFilter, _currentSort));
    });
  }

  String get currentFilter => _currentFilter;
  String get currentSort => _currentSort;
}
