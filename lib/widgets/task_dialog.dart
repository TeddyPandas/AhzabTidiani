import 'package:flutter/material.dart';
import 'package:zikr_app/models/task.dart';
import 'package:uuid/uuid.dart';

class TaskDialog extends StatefulWidget {
  const TaskDialog({Key? key}) : super(key: key);

  @override
  _TaskDialogState createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _totalNumberController = TextEditingController();
  final _dailyGoalController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _totalNumberController.dispose();
    _dailyGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Task'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Task Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a task name';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _totalNumberController,
              decoration: const InputDecoration(labelText: 'Total Number'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the total number';
                }
                if (int.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                if (int.parse(value) <= 0) {
                  return 'Please enter a number greater than 0';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _dailyGoalController,
              decoration: const InputDecoration(labelText: 'Daily Goal (Optional)'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  if (int.parse(value) < 0) {
                    return 'Please enter a positive number';
                  }
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final task = Task(
                id: const Uuid().v4(),
                name: _nameController.text,
                totalNumber: int.parse(_totalNumberController.text),
                remainingNumber: int.parse(_totalNumberController.text),
                dailyGoal: int.tryParse(_dailyGoalController.text) ?? 0,
              );
              Navigator.of(context).pop(task);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}