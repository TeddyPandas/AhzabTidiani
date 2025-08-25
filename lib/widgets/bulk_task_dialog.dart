import 'package:flutter/material.dart';
import 'package:zikr_app/models/task.dart';
import 'dart:math';

class BulkTaskDialog extends StatefulWidget {
  final List<Task> initialTasks;

  const BulkTaskDialog({super.key, required this.initialTasks});

  @override
  _BulkTaskDialogState createState() => _BulkTaskDialogState();
}

class _BulkTaskDialogState extends State<BulkTaskDialog> {
  late List<Task> _tasks;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Create deep copies to avoid modifying the original list until "Save" is pressed
    _tasks = widget.initialTasks.map((task) => Task(
          id: task.id,
          name: task.name,
          totalNumber: task.totalNumber,
          remainingNumber: task.remainingNumber,
          dailyGoal: task.dailyGoal, // Ensure dailyGoal is also copied
        )).toList();
  }

  void _addNewTask() {
    setState(() {
      _tasks.add(Task(
        id: Random().nextInt(100000).toString(), // Generate a unique ID for new tasks
        name: '',
        totalNumber: 0,
        remainingNumber: 0,
        dailyGoal: 0,
      ));
    });
  }

  void _removeTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  void _saveTasks() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_tasks);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Manage Campaign Tasks'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            TextFormField(
                              initialValue: task.name,
                              decoration: InputDecoration(
                                labelText: 'Task Name ${index + 1}',
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _removeTask(index),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a task name.';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                _tasks[index] = task.copyWith(name: value);
                              },
                            ),
                            TextFormField(
                              initialValue: task.totalNumber.toString(),
                              decoration: const InputDecoration(
                                labelText: 'Total Number',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a total number.';
                                }
                                if (int.tryParse(value) == null || int.parse(value) <= 0) {
                                  return 'Please enter a valid positive number.';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                final int? newTotal = int.tryParse(value);
                                if (newTotal != null) {
                                  _tasks[index] = task.copyWith(
                                    totalNumber: newTotal,
                                    remainingNumber: newTotal, // Reset remaining to total for simplicity in bulk edit
                                  );
                                }
                              },
                            ),
                            // You might want to add dailyGoal editing here too
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _addNewTask,
                icon: const Icon(Icons.add),
                label: const Text('Add New Task'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveTasks,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
