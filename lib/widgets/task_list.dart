import 'package:flutter/material.dart';
import 'package:zikr_app/models/task.dart';

class TaskList extends StatelessWidget {
  final List<Task> tasks;

  const TaskList({
    Key? key,
    required this.tasks,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return ListTile(
          title: Text(task.name),
          subtitle: Text(
              'Total: ${task.totalNumber}, Remaining: ${task.remainingNumber}, Daily: ${task.dailyGoal}'),
        );
      },
    );
  }
}