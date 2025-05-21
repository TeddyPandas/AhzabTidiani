import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/task.dart';
import 'package:zikr_app/providers/campaign_provider.dart';
import 'package:zikr_app/screens/create_campaign_screen.dart';
import 'package:zikr_app/screens/campaign_qr_screen.dart';
import 'package:zikr_app/widgets/campaign_progress_bar.dart';

class CampaignDetailsScreen extends ConsumerStatefulWidget {
  const CampaignDetailsScreen({super.key, required this.campaignId});
  final String campaignId;

  @override
  ConsumerState<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends ConsumerState<CampaignDetailsScreen> {
  bool _isCampaignActive = true;

  @override
  Widget build(BuildContext context) {
    final campaignAsyncValue = ref.watch(campaignProvider);

    return Scaffold(
        appBar: AppBar(
          title: const Text('Campaign Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                final campaign = campaignAsyncValue.value?.firstWhere((c) => c.id == widget.campaignId);
                if (campaign != null) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CampaignQRScreen(campaign: campaign),
                    ),
                  );
                }
              },
            ),
          ],
        ),
        body: campaignAsyncValue.when(
          data: (campaigns) {
            final campaign = campaigns.firstWhere((c) => c.id == widget.campaignId);
            return CampaignDetailsView(
              campaign: campaign,
              isCampaignActive: _isCampaignActive,
              onToggleCampaignState: _toggleCampaignState,
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
            });
            return Center(child: Text('Error: $error'));
          },
        ),
        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.edit),
          onPressed: () {
            final campaign = ref.read(campaignProvider).value?.firstWhere((c) => c.id == widget.campaignId);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CreateCampaignScreen(campaign: campaign),
              ),
            );
          },
        ),
      );
  }

  void _toggleCampaignState() {
    setState(() {
      _isCampaignActive = !_isCampaignActive;
    });
    //TODO: Update the campaign state in the provider
  }
}

class CampaignDetailsView extends ConsumerWidget {
  const CampaignDetailsView({
    super.key,
    required this.campaign,
    required this.isCampaignActive,
    required this.onToggleCampaignState,
  });

  final Campaign campaign;
  final bool isCampaignActive;
  final VoidCallback onToggleCampaignState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalTasks = campaign.tasks.length;
    final completedTasks = campaign.tasks.where((task) => task.remainingNumber == 0).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(campaign.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Category: ${campaign.category}'),
        Text('Start Date: ${campaign.startDate.toLocal()}'),
        Text('End Date: ${campaign.endDate.toLocal()}'),
        Text('Type: ${campaign.isPublic ? 'Public' : 'Private'}'),
        Text('Frequency: ${campaign.isWeekly ? 'Weekly' : 'One-time'}'),
        const SizedBox(height: 16),
        CampaignProgressBar(total: totalTasks, completed: completedTasks),
        const SizedBox(height: 16),
        Text('Tasks', style: Theme.of(context).textTheme.titleLarge),
        ...campaign.tasks.map((task) => TaskCard(task: task)).toList(),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: onToggleCampaignState,
          child: Text(isCampaignActive ? 'Deactivate Campaign' : 'Activate Campaign'),
        ),
      ],
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Total: ${task.totalNumber}'),
            Text('Remaining: ${task.remainingNumber}'),
            Text('Daily Goal: ${task.dailyGoal}'),
          ],
        ),
      ),
    );
  }
}
