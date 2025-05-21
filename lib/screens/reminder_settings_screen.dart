import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:zikr_app/services/notification_service.dart'; // Import your NotificationService

class ReminderSettingsScreen extends ConsumerStatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  _ReminderSettingsScreenState createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends ConsumerState<ReminderSettingsScreen> {
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isReminderEnabled = false;

  @override
  void initState() {
    super.initState();
    // TODO: Load saved reminder settings
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zikr Reminders')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Enable Daily Reminder'),
              value: _isReminderEnabled,
              onChanged: (value) {
                setState(() {
                  _isReminderEnabled = value;
                });
                _updateReminder();
              },
            ),
            ListTile(
              title: const Text('Reminder Time'),
              trailing: Text(_reminderTime.format(context)),
              onTap: () async {
                TimeOfDay? newTime = await showTimePicker(
                  context: context,
                  initialTime: _reminderTime,
                );
                if (newTime != null) {
                  setState(() {
                    _reminderTime = newTime;
                  });
                  _updateReminder();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _updateReminder() {
    if (_isReminderEnabled) {
      NotificationService().scheduleDailyReminder(
        id: 0,
        title: 'Daily Zikr Reminder',
        body: 'It\'s time for your daily Zikr practice.',
        time: Time(_reminderTime.hour, _reminderTime.minute),
      );
    } else {
      NotificationService().cancelNotification(0);
    }
    // TODO: Save reminder settings
  }
}

