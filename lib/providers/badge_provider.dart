import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/models/badge.dart';

final badgeProvider = StateNotifierProvider<BadgeNotifier, AsyncValue<List<Badge>>>((ref) {
  return BadgeNotifier();
});

class BadgeNotifier extends StateNotifier<AsyncValue<List<Badge>>> {
  BadgeNotifier() : super(const AsyncValue.loading()) {
    _loadBadges();
  }

  final _supabase = Supabase.instance.client;

  Future<void> _loadBadges() async {
    try {
      final response = await _supabase
          .from('user_badges')
          .select('badges(*)')
          .eq('user_id', _supabase.auth.currentUser!.id);
      final badges = (response as List).map((json) => Badge.fromJson(json['badges'])).toList();
      state = AsyncValue.data(badges);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

