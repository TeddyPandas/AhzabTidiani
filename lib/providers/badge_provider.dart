import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/badge.dart';

final badgeProvider = StateNotifierProvider<BadgeNotifier, AsyncValue<List<Badge>>>((ref) {
  return BadgeNotifier();
});

class BadgeNotifier extends StateNotifier<AsyncValue<List<Badge>>> {
  BadgeNotifier() : super(const AsyncValue.loading()) {
    _loadBadges();
  }

  Future<void> _loadBadges() async {
    await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
    state = AsyncValue.data(_getMockBadges());
  }

  List<Badge> _getMockBadges() {
    return [
      Badge(id: '1', name: 'Early Bird', description: 'Completed Zikr before 8 AM.', imageUrl: 'https://example.com/badge1.png'),
      Badge(id: '2', name: 'Consistent', description: '7-day Zikr streak.', imageUrl: 'https://example.com/badge2.png'),
      Badge(id: '3', name: 'Campaign Starter', description: 'Started your first campaign.', imageUrl: 'https://example.com/badge3.png'),
    ];
  }
}

