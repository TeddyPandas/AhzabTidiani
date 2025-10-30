import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/user_campaign.dart';

final userCampaignsProvider = StateNotifierProvider<UserCampaignsNotifier, AsyncValue<List<UserCampaign>>>((ref) {
  const String currentUserId = "mock_user_id"; 
  return UserCampaignsNotifier(currentUserId);
});

class UserCampaignsNotifier extends StateNotifier<AsyncValue<List<UserCampaign>>> {
  final String userId;
  List<UserCampaign> _userCampaigns = [];

  UserCampaignsNotifier(this.userId) : super(const AsyncValue.loading()) {
    _loadUserCampaigns();
  }

  Future<void> _loadUserCampaigns() async {
    state = const AsyncValue.loading();
    // Simulate fetching user's joined campaigns
    await Future.delayed(const Duration(milliseconds: 300));
    // TODO: In a real app, fetch from backend based on userId
    _userCampaigns = []; // Initially empty or load from persistent storage
    state = AsyncValue.data(_userCampaigns);
  }

  Future<void> joinCampaign(String campaignId) async {
    if (_userCampaigns.any((uc) => uc.campaignId == campaignId)) {
      return; // Already joined
    }
    final newUserCampaign = UserCampaign(
      id: Random().nextInt(10000).toString(),
      userId: userId,
      campaignId: campaignId,
      joinedDate: DateTime.now(),
    );
    _userCampaigns = [..._userCampaigns, newUserCampaign];
    state = AsyncValue.data(_userCampaigns);
  }

  Future<void> leaveCampaign(String campaignId) async {
    _userCampaigns.removeWhere((uc) => uc.campaignId == campaignId);
    state = AsyncValue.data(_userCampaigns);
  }

  // FIX: Replaced firstWhere with a manual loop to safely return null
  UserCampaign? getUserCampaign(String campaignId) {
    for (var uc in _userCampaigns) {
      if (uc.campaignId == campaignId) {
        return uc;
      }
    }
    return null;
  }
}


