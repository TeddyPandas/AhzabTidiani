import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/providers/campaign_provider.dart';

/// Minimal local model for user contributions (fallback if the external model is missing).
class UserContribution {
  final String id;
  final String userId;
  final String campaignId;
  final String taskId;
  final int amountContributed;
  final DateTime contributionDate;

  UserContribution({
    required this.id,
    required this.userId,
    required this.campaignId,
    required this.taskId,
    required this.amountContributed,
    required this.contributionDate,
  });
}

final userContributionProvider = StateNotifierProvider<UserContributionNotifier,
    AsyncValue<List<UserContribution>>>((ref) {
  const String currentUserId = "mock_user_id";
  return UserContributionNotifier(ref, currentUserId);
});

class UserContributionNotifier
    extends StateNotifier<AsyncValue<List<UserContribution>>> {
  final Ref _ref;
  final String _userId;
  List<UserContribution> _userContributions = [];

  UserContributionNotifier(this._ref, this._userId)
      : super(const AsyncValue.data([])) {
    _loadUserContributions();
  }

  Future<void> _loadUserContributions() async {
    state = const AsyncValue.loading();
    await Future.delayed(const Duration(milliseconds: 300));
    // Contributions are currently in-memory and not persisted/loaded from a backend.
    // In a real app, this would fetch user's contributions from a backend based on userId.
    _userContributions = [];
    state = AsyncValue.data(_userContributions);
  }

  Future<void> contributeToTask({
    required String campaignId,
    required String taskId,
    required int amount,
  }) async {
    final newContribution = UserContribution(
      id: Random().nextInt(100000).toString(),
      userId: _userId,
      campaignId: campaignId,
      taskId: taskId,
      amountContributed: amount,
      contributionDate: DateTime.now(),
    );

    _userContributions = [..._userContributions, newContribution];
    state = AsyncValue.data(_userContributions);

    await _ref.read(campaignProvider.notifier).updateTaskRemainingNumber(
          campaignId: campaignId,
          taskId: taskId,
          amountContributed: amount,
        );
  }
}
