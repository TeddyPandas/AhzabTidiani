import 'package:flutter/material.dart';
import 'package:zikr_app/models/task.dart';

class TaskForm extends StatefulWidget {
  final Task? task;
  final void Function(Task) onSubmit;

  const TaskForm({Key? key, this.task, required this.onSubmit})
      : super(key: key);

  @override
  _TaskFormState createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _totalNumberController;
  late TextEditingController _dailyGoalController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.task?.name ?? '');
    _totalNumberController = TextEditingController(
        text: widget.task?.totalNumber.toString() ?? '');
    _dailyGoalController = TextEditingController(
        text: widget.task?.dailyGoal.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _totalNumberController.dispose();
    _dailyGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a name';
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
                return 'Please enter a total number';
              }
              if (int.tryParse(value) == null || int.parse(value) < 0) {
                return 'Please enter a valid positive number';
              }
              return null;
            },
          ),
          TextFormField(
            controller: _dailyGoalController,
            decoration: const InputDecoration(labelText: 'Daily Goal'),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a daily goal';
              }
              if (int.tryParse(value) == null || int.parse(value) < 0) {
                return 'Please enter a valid positive number';
              }
              return null;
            },
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final task = Task(
                  id: widget.task?.id ?? '',
                  name: _nameController.text,
                  totalNumber: int.parse(_totalNumberController.text),
                  remainingNumber: int.parse(_totalNumberController.text),
                  dailyGoal: int.parse(_dailyGoalController.text),
                );
                widget.onSubmit(task);
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}