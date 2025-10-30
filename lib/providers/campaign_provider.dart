import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/task.dart';

final campaignProvider =
    StateNotifierProvider<CampaignNotifier, AsyncValue<List<Campaign>>>((ref) {
  return CampaignNotifier();
});

class CampaignNotifier extends StateNotifier<AsyncValue<List<Campaign>>> {
  List<Campaign> _allCampaigns = [];

  CampaignNotifier() : super(const AsyncValue.loading()) {
    loadCampaigns();
  }

  String _currentFilter = 'All';
  String _currentSort = 'Name';

  Future<void> loadCampaigns() async {
    state = const AsyncValue.loading();
    await Future.delayed(
        const Duration(milliseconds: 500)); // Simulate network delay
    _allCampaigns = _getMockCampaigns();
    state = AsyncValue.data(
        _filterAndSort(_allCampaigns, _currentFilter, _currentSort));
  }

  Future<List<Campaign>> _loadPublicCampaigns() async {
    // This now just returns the mock data.
    return Future.value(_allCampaigns.where((c) => c.isPublic).toList());
  }

  Future<void> loadPrivateCampaign(String accessCode) async {
    // In a real app, you'd fetch this. Here, we'll just pretend.
    final privateCampaign = _allCampaigns.firstWhere(
        (c) => c.accessCode == accessCode,
        orElse: () => _getMockCampaigns()[1]);
    state.whenData((campaigns) {
      if (!campaigns.any((c) => c.id == privateCampaign.id)) {
        _allCampaigns.add(privateCampaign);
        state = AsyncValue.data(
            _filterAndSort(_allCampaigns, _currentFilter, _currentSort));
      }
    });
  }

  Future<void> reloadAllCampaigns() async {
    loadCampaigns();
  }

  Future<void> createCampaign(Campaign campaign) async {
    final newCampaign = Campaign(
      id: Random().nextInt(10000).toString(),
      name: campaign.name,
      startDate: campaign.startDate,
      endDate: campaign.endDate,
      createdBy: campaign.createdBy,
      createdAt: campaign.createdAt,
      tasks: campaign.tasks,
      category: campaign.category,
      isPublic: campaign.isPublic,
      isWeekly: campaign.isWeekly,
      accessCode: campaign.accessCode,
    );
    _allCampaigns.add(newCampaign);
    state = AsyncValue.data(
        _filterAndSort(_allCampaigns, _currentFilter, _currentSort));
  }

  Future<void> updateCampaign(Campaign campaign) async {
    _allCampaigns =
        _allCampaigns.map((c) => c.id == campaign.id ? campaign : c).toList();
    state = AsyncValue.data(
        _filterAndSort(_allCampaigns, _currentFilter, _currentSort));
  }

  Future<void> deleteCampaign(String campaignId) async {
    _allCampaigns.removeWhere((c) => c.id == campaignId);
    state = AsyncValue.data(
        _filterAndSort(_allCampaigns, _currentFilter, _currentSort));
  }

  // FIX: Changed return type to Future<void> and parameter name to amountContributed
  Future<void> updateTaskRemainingNumber({
    required String campaignId,
    required String taskId,
    required int amountContributed,
  }) async {
    // Added async keyword for Future<void>
    state.whenData((campaigns) {
      final updatedCampaigns = campaigns.map((campaign) {
        if (campaign.id == campaignId) {
          final updatedTasks = campaign.tasks.map((task) {
            if (task.id == taskId) {
              final newRemaining = task.remainingNumber -
                  amountContributed; // Used amountContributed
              return Task(
                id: task.id,
                name: task.name,
                totalNumber: task.totalNumber,
                remainingNumber: newRemaining >= 0 ? newRemaining : 0,
                dailyGoal: task.dailyGoal,
              );
            }
            return task;
          }).toList();
          return Campaign(
            id: campaign.id,
            name: campaign.name,
            startDate: campaign.startDate,
            endDate: campaign.endDate,
            createdBy: campaign.createdBy,
            createdAt: campaign.createdAt,
            tasks: updatedTasks,
            category: campaign.category,
            isPublic: campaign.isPublic,
            isWeekly: campaign.isWeekly,
            accessCode: campaign.accessCode,
          );
        }
        return campaign;
      }).toList();
      state = AsyncValue.data(
          _filterAndSort(updatedCampaigns, _currentFilter, _currentSort));
    });
    // Simulate a brief delay for async operation if needed, otherwise it's just a sync update of state.
    // await Future.delayed(const Duration(milliseconds: 50));
  }

  List<Campaign> _getMockCampaigns() {
    return [
      Campaign(
        id: '1',
        name: 'Ramadan Daily Zikr Challenge',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        createdBy: null,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        tasks: [
          Task(
              id: 't1',
              name: 'SubhanAllah',
              totalNumber: 100,
              remainingNumber: 50,
              dailyGoal: 10),
          Task(
              id: 't2',
              name: 'Alhamdulillah',
              totalNumber: 100,
              remainingNumber: 75,
              dailyGoal: 10),
        ],
        category: 'Personal',
        isPublic: true,
        isWeekly: false,
      ),
      Campaign(
        id: '2',
        name: 'Friday Blessings',
        startDate: DateTime.now().subtract(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 5)),
        createdBy: null,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        tasks: [
          Task(
              id: 't3',
              name: 'Salawat',
              totalNumber: 1000,
              remainingNumber: 200,
              dailyGoal: 100),
        ],
        category: 'Community',
        isPublic: true,
        isWeekly: true,
        accessCode: 'FRIDAY',
      ),
      Campaign(
        id: '3',
        name: 'Morning Zikr Routine',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 365)),
        createdBy: null,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        tasks: [
          Task(
              id: 't4',
              name: 'La ilaha illallah',
              totalNumber: 100,
              remainingNumber: 10,
              dailyGoal: 5),
        ],
        category: 'Health',
        isPublic: false,
        isWeekly: false,
      ),
    ];
  }

  // Helper method to filter and sort campaigns
  List<Campaign> _filterAndSort(
      List<Campaign> campaigns, String filter, String sort) {
    List<Campaign> filtered = (filter == 'All')
        ? campaigns
        : campaigns.where((c) => c.category == filter).toList();

    switch (sort) {
      case 'Name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Category':
        // category may be nullable in the model, compare using empty string fallback
        filtered.sort((a, b) => (a.category ?? '').compareTo(b.category ?? ''));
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
      state = AsyncValue.data(
          _filterAndSort(campaigns, _currentFilter, _currentSort));
    });
  }

  // Method to set the sort order and apply it
  void setSort(String sortType) {
    _currentSort = sortType;
    state.whenData((campaigns) {
      state = AsyncValue.data(
          _filterAndSort(campaigns, _currentFilter, _currentSort));
    });
  }

  String get currentFilter => _currentFilter;
  String get currentSort => _currentSort;
}
