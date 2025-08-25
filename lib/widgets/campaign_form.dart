import 'package:flutter/material.dart';

class CampaignForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController categoryController;
  final TextEditingController accessCodeController;
  final TextEditingController descriptionController; // Added description controller
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isPublic;
  final bool isWeekly;
  final ValueChanged<DateTime> onStartDateChanged;
  final ValueChanged<DateTime> onEndDateChanged;
  final ValueChanged<bool> onIsPublicChanged;
  final ValueChanged<bool> onIsWeeklyChanged;

  const CampaignForm({
    Key? key,
    required this.nameController,
    required this.categoryController,
    required this.accessCodeController,
    required this.descriptionController, // Added to constructor
    required this.startDate,
    required this.endDate,
    required this.isPublic,
    required this.isWeekly,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onIsPublicChanged,
    required this.onIsWeeklyChanged,
  }) : super(key: key);

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      if (isStart) {
        onStartDateChanged(pickedDate);
      } else {
        onEndDateChanged(pickedDate);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Campaign Name'),
          validator: (value) =>
              value?.isEmpty == true ? 'Please enter a name' : null,
        ),
        TextFormField(
          controller: descriptionController, // Added description text field
          decoration: const InputDecoration(labelText: 'Description'),
          maxLines: 3,
        ),
        TextFormField(
          controller: categoryController,
          decoration: const InputDecoration(labelText: 'Category'),
          validator: (value) =>
              value?.isEmpty == true ? 'Please enter a category' : null,
        ),
        ListTile(
          title: Text(
              'Start Date: ${startDate != null ? startDate!.toLocal().toIso8601String().split('T').first : 'Select Start Date'}'),
          trailing: const Icon(Icons.calendar_today),
          onTap: () => _pickDate(context, true),
        ),
        ListTile(
          title: Text(
              'End Date: ${endDate != null ? endDate!.toLocal().toIso8601String().split('T').first : 'Select End Date'}'),
          trailing: const Icon(Icons.calendar_today),
          onTap: () => _pickDate(context, false),
        ),
        CheckboxListTile(
          title: const Text('Public Campaign'),
          value: isPublic,
          onChanged: (value) => onIsPublicChanged(value ?? true),
        ),
        if (!isPublic)
          TextFormField(
            controller: accessCodeController,
            decoration: const InputDecoration(labelText: 'Access Code'),
            validator: (value) =>
                value?.isEmpty == true ? 'Please enter an access code' : null,
          ),
        CheckboxListTile(
          title: const Text('Weekly Campaign'),
          value: isWeekly,
          onChanged: (value) => onIsWeeklyChanged(value ?? false),
        ),
      ],
    );
  }
}
