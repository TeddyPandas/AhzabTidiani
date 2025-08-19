import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/daily_zikr.dart';

final dailyZikrProvider = StateNotifierProvider<DailyZikrNotifier, AsyncValue<List<DailyZikr>>>((ref) {
  return DailyZikrNotifier();
});

class DailyZikrNotifier extends StateNotifier<AsyncValue<List<DailyZikr>>> {
  final List<DailyZikr> _mockZikr = [];

  DailyZikrNotifier() : super(const AsyncValue.loading()) {
    _loadDailyZikr();
  }

  Future<void> _loadDailyZikr() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_mockZikr.isEmpty) {
      // Create some initial mock data if the list is empty
      _mockZikr.addAll([
        DailyZikr(date: DateTime.now().subtract(const Duration(days: 2)), count: 150),
        DailyZikr(date: DateTime.now().subtract(const Duration(days: 1)), count: 200),
        DailyZikr(date: DateTime.now(), count: 100),
      ]);
    }
    state = AsyncValue.data(List.from(_mockZikr));
  }

  Future<void> addDailyZikr(DailyZikr dailyZikr) async {
    state.whenData((zikrList) {
      // Check if there is already an entry for that day
      final index = zikrList.indexWhere((z) =>
          z.date.year == dailyZikr.date.year &&
          z.date.month == dailyZikr.date.month &&
          z.date.day == dailyZikr.date.day);

      if (index != -1) {
        // If an entry exists, update it
        zikrList[index] = DailyZikr(date: dailyZikr.date, count: zikrList[index].count + dailyZikr.count);
      } else {
        // Otherwise, add a new entry
        zikrList.add(dailyZikr);
      }
      _mockZikr.clear();
      _mockZikr.addAll(zikrList);
      state = AsyncValue.data(List.from(_mockZikr));
    });
  }
}

