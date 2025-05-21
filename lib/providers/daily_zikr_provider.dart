import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/models/daily_zikr.dart';

final dailyZikrProvider = StateNotifierProvider<DailyZikrNotifier, AsyncValue<List<DailyZikr>>>((ref) {
  return DailyZikrNotifier();
});

class DailyZikrNotifier extends StateNotifier<AsyncValue<List<DailyZikr>>> {
  DailyZikrNotifier() : super(const AsyncValue.loading()) {
    _loadDailyZikr();
  }

  final _supabase = Supabase.instance.client;

  Future<void> _loadDailyZikr() async {
    try {
      final response = await _supabase
          .from('daily_zikr')
          .select()
          .eq('user_id', _supabase.auth.currentUser!.id)
          .order('date', ascending: false);
      final dailyZikr = (response as List).map((json) => DailyZikr.fromJson(json)).toList();
      state = AsyncValue.data(dailyZikr);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addDailyZikr(DailyZikr dailyZikr) async {
    try {
      await _supabase.from('daily_zikr').insert({
        'user_id': _supabase.auth.currentUser!.id,
        ...dailyZikr.toJson(),
      });
      _loadDailyZikr();
    } catch (e) {
      // Handle error
    }
  }
}

