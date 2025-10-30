import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/campaign.dart';
import '../models/user_campaign.dart';
import '../models/user_task.dart';
import '../services/campaign_service.dart';
import '../services/user_campaign_service.dart';
import '../services/user_campaign_task_service.dart';

// --- Service Providers ---
final campaignService = Provider((ref) => CampaignService());

// current user id provider (returns null if not signed in)
final currentUserIdProvider = Provider<String?>((ref) {
  final user = Supabase.instance.client.auth.currentUser;
  return user?.id;
});

// expose services
final userCampaignService = Provider((ref) => UserCampaignService());
final userCampaignTaskService = Provider((ref) => UserCampaignTaskService());

// --- Data Providers ---

// Placeholder for current user ID. In a real app, this would come from an auth service.
final currentUserIdProvider =
    Provider<String>((ref) => 'user_creator_id'); // Example user ID

final campaignsProvider = FutureProvider<List<Campaign>>((ref) async {
  return ref.read(campaignService).getCampaigns();
});

final createdCampaignsProvider = FutureProvider<List<Campaign>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  return ref.read(campaignService).getCreatedCampaigns(userId);
});

final subscribedCampaignsProvider = FutureProvider<List<Campaign>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final userCampaigns =
      await ref.read(userCampaignService).getUserCampaigns(userId);
  final campaignIds = userCampaigns.map((uc) => uc.campaignId).toList();

  final allCampaigns = await ref.read(campaignsProvider.future);
  return allCampaigns
      .where((campaign) => campaignIds.contains(campaign.id))
      .toList();
});
final userCampaignTasksProvider =
    FutureProvider<List<UserCampaignTask>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  return (ref.read(userCampaignTaskService) as dynamic)
      .getUserCampaignTasks(userId);
});

final campaignDetailsProvider =
    FutureProvider.family<Campaign?, String>((ref, campaignId) async {
  return ref.read(campaignService).getCampaignById(campaignId);
});

// --- State Notifiers for UI Logic ---

class CampaignSubscriptionNotifier extends StateNotifier<AsyncValue<void>> {
  final CampaignService _campaignService;
  final UserCampaignService _userCampaignService;
  final dynamic _userCampaignTaskService;
  final String _userId;
  final Ref _ref;

  CampaignSubscriptionNotifier(this._ref, this._campaignService,
      this._userCampaignService, this._userCampaignTaskService, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> registerAndSubscribe({
    required String campaignId,
    required Map<String, int> taskQuantities, // Map of taskId to quantity
  }) async {
    state = const AsyncValue.loading();
    try {
      // 1. Register user to campaign (if not already registered)
      await _userCampaignService.registerUserToCampaign(_userId, campaignId);

      // 2. Subscribe user to tasks and update task remaining numbers
      for (final entry in taskQuantities.entries) {
        final taskId = entry.key;
        final quantity = entry.value;

        // Get the current task to check remaining quota
        final campaign = await _campaignService.getCampaignById(campaignId);
        final task = campaign?.tasks.firstWhere((t) => t.id == taskId);

        if (task == null || task.remainingNumber < quantity) {
          throw Exception('Not enough quota for task ${task?.name ?? taskId}');
        }

        await _userCampaignTaskService.subscribeUserToTask(
          userId: _userId,
          campaignId: campaignId,
          taskId: taskId,
          quantity: quantity,
        );

        // Deduct from global task remaining number
        await _campaignService.updateTaskRemainingNumber(
          campaignId,
          taskId,
          task.remainingNumber - quantity,
        );
      }
      state = const AsyncValue.data(null);

      // Invalidate providers to refetch updated data
      _ref.invalidate(subscribedCampaignsProvider);
      _ref.invalidate(userCampaignTasksProvider);
      _ref.invalidate(campaignsProvider);
      _ref.invalidate(campaignDetailsProvider(campaignId));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markTaskCompletion(
      {required String userCampaignTaskId,
      required int completedAmount}) async {
    state = const AsyncValue.loading();
    try {
      await _userCampaignTaskService.markTaskCompletion(
          userCampaignTaskId, completedAmount);
      state = const AsyncValue.data(null);
      _ref.invalidate(userCampaignTasksProvider);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final campaignSubscriptionNotifierProvider =
    StateNotifierProvider<CampaignSubscriptionNotifier, AsyncValue<void>>(
        (ref) {
  return CampaignSubscriptionNotifier(
    ref,
    ref.watch(campaignService),
    ref.watch(userCampaignService),
    ref.watch(userCampaignTaskService),
    ref.watch(currentUserIdProvider),
  );
});
