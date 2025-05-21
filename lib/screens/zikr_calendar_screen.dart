import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:zikr_app/models/daily_zikr.dart';
import 'package:zikr_app/providers/daily_zikr_provider.dart';

class ZikrCalendarScreen extends ConsumerWidget {
  const ZikrCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyZikrAsyncValue = ref.watch(dailyZikrProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Zikr Calendar')),
      body: dailyZikrAsyncValue.when(
        data: (dailyZikrList) {
          final zikrMap = {for (var zikr in dailyZikrList) zikr.date: zikr};
          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.now(),
                focusedDay: DateTime.now(),
                eventLoader: (day) {
                  return zikrMap.containsKey(day) ? [zikrMap[day]!] : [];
                },
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                onDaySelected: (selectedDay, focusedDay) {
                  _showDailyZikrDetails(context, zikrMap[selectedDay]);
                },
              ),
              // Removing the list view as it duplicates information
              // and is not user-friendly in this context.
              Expanded(
                child: ListView.builder(
                  itemCount: dailyZikrList.length,
                  itemBuilder: (context, index) {
                    final dailyZikr = dailyZikrList[index];
                    return ListTile(
                      title: Text('Date: ${dailyZikr.date.toLocal()}'),
                      subtitle: Text('Zikr Count: ${dailyZikr.count}'),
                    );
                  },
                ),

              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  void _showDailyZikrDetails(BuildContext context, DailyZikr? dailyZikr) {
    if (dailyZikr != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Zikr Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Date: ${dailyZikr.date.toLocal().toLocal().toString().substring(0, 10)}'),
              Text('Zikr Count: ${dailyZikr.count}'),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    }
  }
}

