import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/task.dart';
import 'package:zikr_app/providers/campaign_provider.dart';
import 'package:zikr_app/widgets/campaign_form.dart';
import 'package:zikr_app/widgets/task_dialog.dart';
import 'package:zikr_app/widgets/task_list.dart';
import 'package:zikr_app/models/user.dart'; // Import User model
import 'package:zikr_app/providers/campaign_providers.dart'; // To get current user
import 'package:zikr_app/widgets/bulk_task_dialog.dart'; // Import the new dialog

class CreateCampaignScreen extends ConsumerStatefulWidget {
  const CreateCampaignScreen({super.key, this.campaign});

  final Campaign? campaign;

  @override
  ConsumerState<CreateCampaignScreen> createState() =>
      _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends ConsumerState<CreateCampaignScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _accessCodeController;
  late final TextEditingController _descriptionController;
  late DateTime? _startDate;
  late DateTime? _endDate;
  late bool _isPublic;
  late bool _isWeekly;
  late List<Task> _tasks;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.campaign?.name);
    _categoryController =
        TextEditingController(text: widget.campaign?.category);
    _accessCodeController =
        TextEditingController(text: widget.campaign?.accessCode);
    _descriptionController =
        TextEditingController(text: widget.campaign?.description);
    _startDate = widget.campaign?.startDate;
    _endDate = widget.campaign?.endDate;
    _isPublic = widget.campaign?.isPublic ?? true;
    _isWeekly = widget.campaign?.isWeekly ?? false;
    _tasks = widget.campaign?.tasks ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _accessCodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() &&
        _startDate != null &&
        _endDate != null) {
      // In a real app, you'd get the full user object from your auth provider.
      // Here we create a mock user for demonstration.
      final currentUserId = ref.read(currentUserIdProvider);
      final mockUser = User(
          id: currentUserId, email: 'test@test.com', username: 'CurrentUser');

      final campaign = Campaign(
        id: widget.campaign?.id ?? '',
        name: _nameController.text,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        startDate: _startDate!,
        endDate: _endDate!,
        createdBy: mockUser, // Use the User object
        createdAt: widget.campaign?.createdAt ?? DateTime.now(),
        tasks: _tasks,
        category: _categoryController.text,
        isPublic: _isPublic,
        accessCode: _isPublic ? null : _accessCodeController.text,
        isWeekly: _isWeekly,
      );

      try {
        if (widget.campaign == null) {
          await ref.read(campaignProvider.notifier).createCampaign(campaign);
        } else {
          await ref.read(campaignProvider.notifier).updateCampaign(campaign);
        }

        if (context.mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Failed to ${widget.campaign == null ? 'create' : 'update'} campaign: $e')),
          );
        }
      }
    }
  }

  Future<void> _addTask() async {
    final newTask = await showDialog<Task>(
      context: context,
      builder: (context) => const TaskDialog(),
    );
    if (newTask != null) {
      setState(() {
        _tasks = [..._tasks, newTask];
      });
    }
  }

  Future<void> _manageTasksInBulk() async {
    final List<Task>? updatedTasks = await showDialog<List<Task>>(
      context: context,
      builder: (context) => BulkTaskDialog(initialTasks: _tasks),
    );

    if (updatedTasks != null) {
      setState(() {
        _tasks = updatedTasks;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.campaign == null ? 'Create Campaign' : 'Edit Campaign'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            CampaignForm(
              nameController: _nameController,
              categoryController: _categoryController,
              accessCodeController: _accessCodeController,
              descriptionController: _descriptionController,
              startDate: _startDate,
              endDate: _endDate,
              isPublic: _isPublic,
              isWeekly: _isWeekly,
              onStartDateChanged: (date) => setState(() => _startDate = date),
              onEndDateChanged: (date) => setState(() => _endDate = date),
              onIsPublicChanged: (value) => setState(() => _isPublic = value),
              onIsWeeklyChanged: (value) => setState(() => _isWeekly = value),
            ),
            const SizedBox(height: 20),
            Text('Tasks', style: Theme.of(context).textTheme.titleLarge),
            TaskList(tasks: _tasks),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                    onPressed: _addTask, child: const Text('Add Single Task')),
                ElevatedButton(
                    onPressed: _manageTasksInBulk,
                    child: const Text('Manage Tasks in Bulk')),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitForm,
              child: Text(widget.campaign == null
                  ? 'Create Campaign'
                  : 'Update Campaign'),
            ),
          ],
        ),
      ),
    );
  }
}
