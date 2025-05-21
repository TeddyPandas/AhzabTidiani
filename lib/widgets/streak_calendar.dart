import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class StreakCalendar extends StatelessWidget {
  final Set<DateTime> completedDays;

  const StreakCalendar({Key? key, required this.completedDays}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      firstDay: DateTime.now().subtract(const Duration(days: 365)),
      lastDay: DateTime.now(),
      focusedDay: DateTime.now(),
      calendarFormat: CalendarFormat.month,
      eventLoader: (day) {
        return completedDays.contains(DateTime(day.year, day.month, day.day)) ? [true] : [];
      },
      calendarStyle: CalendarStyle(
        markerDecoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

