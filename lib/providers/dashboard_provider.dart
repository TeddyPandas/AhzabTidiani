import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/task.dart';
import 'package:zikr_app/models/wazifa_place.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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
    await Future.delayed(const Duration(seconds: 1));

    final mockCampaigns = [
      Campaign(
        id: '1',
        name: 'Ramadan Daily Zikr Challenge',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        createdBy: 'user1',
        tasks: [
          Task(id: 't1', name: 'SubhanAllah', totalNumber: 100, remainingNumber: 50, dailyGoal: 10),
        ],
        category: 'Personal',
        isPublic: true,
        isWeekly: false,
      ),
      Campaign(
        id: '2',
        name: 'Friday Blessings',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 1)),
        createdBy: 'user2',
        tasks: [
          Task(id: 't2', name: 'Salawat', totalNumber: 1000, remainingNumber: 200, dailyGoal: 100),
        ],
        category: 'Community',
        isPublic: true,
        isWeekly: true,
      ),
    ];

    final mockWazifaPlaces = [
      WazifaPlace(
        id: 'wp1',
        name: 'Grand Mosque',
        description: 'A beautiful place for prayer.',
        photoUrl: 'https://example.com/mosque.jpg',
        location: const LatLng(21.4225, 39.8262), // Mecca
        address: 'Mecca, Saudi Arabia',
      ),
      WazifaPlace(
        id: 'wp2',
        name: 'Local Prayer Hall',
        description: 'A quiet and peaceful local hall.',
        photoUrl: 'https://example.com/hall.jpg',
        location: const LatLng(34.0522, -118.2437), // Los Angeles
        address: '123 Main St, Los Angeles, CA',
      ),
    ];
    
    state = AsyncValue.data(DashboardData(campaigns: mockCampaigns, wazifaPlaces: mockWazifaPlaces));
  }
}