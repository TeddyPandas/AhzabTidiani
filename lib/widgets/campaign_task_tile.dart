import 'package:flutter/material.dart';
import 'package:zikr_app/models/task.dart';

class CampaignTaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onUpdate;

  const CampaignTaskTile({
    Key? key,
    required this.task,
    required this.onUpdate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(task.name),
      subtitle: Text('Remaining: ${task.remainingNumber}'),
      trailing: ElevatedButton(
        onPressed: onUpdate,
        child: const Text('Update'),
      ),
    );
  }
}