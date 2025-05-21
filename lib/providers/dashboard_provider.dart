import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/wazifa_place.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final dashboardProvider = StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardData>>((ref) {
  return DashboardNotifier(ref);
});

class DashboardData {
  final List<Campaign> campaigns;
  final List<WazifaPlace> wazifaPlaces;

  DashboardData({required this.campaigns, required this.wazifaPlaces});
}

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardData>> {
  final Ref ref;

  DashboardNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    state = const AsyncValue.loading();
    try {
      final response = await Supabase.instance.client
          .from('campaigns')
          .select('*, wazifa_places(*)');

      final List<Campaign> campaigns = [];
      final List<WazifaPlace> wazifaPlaces = [];

      for (var item in response) {
        campaigns.add(Campaign.fromJson(item));

        // Extract wazifa places for each campaign
        final wazifaPlaceData = item['wazifa_places'];
        if (wazifaPlaceData is List) {
          for (var place in wazifaPlaceData) {
            wazifaPlaces.add(WazifaPlace.fromJson(place));
          }
        }
              }
    
      state = AsyncValue.data(DashboardData(campaigns: campaigns, wazifaPlaces: wazifaPlaces));
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}