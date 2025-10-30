import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/task.dart';
import 'package:zikr_app/providers/campaign_provider.dart';
import 'package:zikr_app/screens/create_campaign_screen.dart';
import 'package:zikr_app/screens/campaign_qr_screen.dart';
import 'package:zikr_app/widgets/campaign_progress_bar.dart';
import 'package:zikr_app/providers/user_campaign_provider.dart'; // Import user campaign provider
import 'package:zikr_app/providers/user_contribution_provider.dart'; // Import user contribution provider
import 'package:zikr_app/widgets/subscribe_dialog.dart';
import 'package:zikr_app/services/user_campaign_task_service.dart';

class CampaignDetailsScreen extends ConsumerStatefulWidget {
  const CampaignDetailsScreen({super.key, required this.campaignId});
  final String campaignId;

  @override
  ConsumerState<CampaignDetailsScreen> createState() =>
      _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends ConsumerState<CampaignDetailsScreen> {
  bool _isCampaignActive = true;
  final TextEditingController _accessCodeController =
      TextEditingController(); // Controller for access code

  @override
  void dispose() {
    _accessCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final campaignAsyncValue = ref.watch(campaignProvider);
    final userCampaignsAsyncValue =
        ref.watch(userCampaignsProvider); // Watch user campaigns

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaign Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final campaign = campaignAsyncValue.value
                  ?.firstWhere((c) => c.id == widget.campaignId);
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
          final campaign =
              campaigns.firstWhere((c) => c.id == widget.campaignId);
          final bool isJoined = userCampaignsAsyncValue.value
                  ?.any((uc) => uc.campaignId == campaign.id) ??
              false; // Check if joined

          return CampaignDetailsView(
            campaign: campaign,
            isCampaignActive: _isCampaignActive,
            onToggleCampaignState: _toggleCampaignState,
            isJoined: isJoined,
            onJoinCampaign: () =>
                _joinCampaign(campaign, isJoined), // Pass join/leave handler
            accessCodeController:
                _accessCodeController, // Pass access code controller
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('Error: $error')));
          });
          return Center(child: Text('Error: $error'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.edit),
        onPressed: () {
          final campaign = ref
              .read(campaignProvider)
              .value
              ?.firstWhere((c) => c.id == widget.campaignId);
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

  // Handler for joining/leaving a campaign
  void _joinCampaign(Campaign campaign, bool isJoined) async {
    if (isJoined) {
      await ref.read(userCampaignsProvider.notifier).leaveCampaign(campaign.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Left \'${campaign.name}\' campaign.')), // Fixed string interpolation
        );
      }
    } else {
      if (!campaign.isPublic) {
        // Handle private campaign joining with access code
        showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
                  title: const Text('Enter Access Code'),
                  content: TextField(
                    controller: _accessCodeController,
                    decoration: const InputDecoration(labelText: 'Access Code'),
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () async {
                          if (_accessCodeController.text ==
                              campaign.accessCode) {
                            await ref
                                .read(userCampaignsProvider.notifier)
                                .joinCampaign(campaign.id);
                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Joined \'${campaign.name}\' campaign!')), // Fixed string interpolation
                              );
                            }
                          } else {
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                    content: Text('Invalid Access Code')),
                              );
                            }
                          }
                        },
                        child: const Text('Join')),
                  ],
                ));
      } else {
        await ref
            .read(userCampaignsProvider.notifier)
            .joinCampaign(campaign.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Joined \'${campaign.name}\' campaign!')), // Fixed string interpolation
          );
        }
      }
    }
  }
}

class ContributeToTaskDialog extends ConsumerStatefulWidget {
  const ContributeToTaskDialog({
    super.key,
    required this.campaignId,
    required this.task,
  });

  final String campaignId;
  final Task task;

  @override
  ConsumerState<ContributeToTaskDialog> createState() =>
      _ContributeToTaskDialogState();
}

class _ContributeToTaskDialogState
    extends ConsumerState<ContributeToTaskDialog> {
  final TextEditingController _contributionController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _contributionController.dispose();
    super.dispose();
  }

  void _submitContribution() async {
    final int? amount = int.tryParse(_contributionController.text);

    if (amount == null || amount <= 0) {
      setState(() {
        _errorMessage = 'Please enter a valid positive number.';
      });
      return;
    }

    if (amount > widget.task.remainingNumber) {
      setState(() {
        _errorMessage =
            'You cannot contribute more than the remaining number (${widget.task.remainingNumber}).';
      });
      return;
    }

    try {
      await ref.read(userContributionProvider.notifier).contributeToTask(
            campaignId: widget.campaignId,
            taskId: widget.task.id,
            amount: amount,
          );
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Contributed $amount to ${widget.task.name}!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _errorMessage = 'Failed to contribute: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Contribute to ${widget.task.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Remaining: ${widget.task.remainingNumber}'),
          TextField(
            controller: _contributionController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Amount to contribute',
              errorText: _errorMessage,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitContribution,
          child: const Text('Contribute'),
        ),
      ],
    );
  }
}

class CampaignDetailsView extends ConsumerWidget {
  const CampaignDetailsView({
    super.key,
    required this.campaign,
    required this.isCampaignActive,
    required this.onToggleCampaignState,
    required this.isJoined,
    required this.onJoinCampaign,
    required this.accessCodeController,
  });

  final Campaign campaign;
  final bool isCampaignActive;
  final VoidCallback onToggleCampaignState;
  final bool isJoined;
  final VoidCallback onJoinCampaign;
  final TextEditingController accessCodeController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalTasks = campaign.tasks.length;
    final completedTasks =
        campaign.tasks.where((task) => task.remainingNumber == 0).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(campaign.name, style: Theme.of(context).textTheme.headlineSmall),
        if (campaign.description != null && campaign.description!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(campaign.description!), // Display description
          ),
        const SizedBox(height: 8),
        Text(
            'Created By: ${campaign.createdBy}'), // Removed TODO, using mock_user_id
        Text('Category: ${campaign.category}'),
        Text('Start Date: ${campaign.startDate.toLocal()}'),
        Text('End Date: ${campaign.endDate.toLocal()}'),
        Text('Type: ${campaign.isPublic ? 'Public' : 'Private'}'),
        Text('Frequency: ${campaign.isWeekly ? 'Weekly' : 'One-time'}'),
        const SizedBox(height: 16),
        CampaignProgressBar(total: totalTasks, completed: completedTasks),
        const SizedBox(height: 16),
        Text('Tasks', style: Theme.of(context).textTheme.titleLarge),
        ...campaign.tasks
            .map((task) => TaskCard(
                  campaignId: campaign.id,
                  task: task,
                  isCampaignJoined: isJoined,
                ))
            .toList(),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: onToggleCampaignState,
          child: Text(
              isCampaignActive ? 'Deactivate Campaign' : 'Activate Campaign'),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: onJoinCampaign,
          child: Text(isJoined ? 'Leave Campaign' : 'Join Campaign'),
        ),
        ElevatedButton(
          onPressed: () async {
            final campaign = /* obtain campaign instance being shown in this screen */;
            final selections = await showDialog<Map<String, int>?>(
              context: context,
              builder: (_) => SubscribeDialog(campaign: campaign),
            );

            if (selections == null) return;

            final currentUserId = ref.read(currentUserIdProvider);
            if (currentUserId == null) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Utilisateur non connecté')),
              );
              return;
            }

            try {
              final uctService = ref.read(userCampaignTaskService);
              await uctService.registerAndSubscribe(
                userId: currentUserId,
                campaignId: campaign.id,
                selections: selections,
              );

              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Subscription successful')),
              );
              ref.refresh(userCampaignsProvider);
              ref.refresh(campaignProvider);
            } on SubscriptionException catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Subscription failed: ${e.message}')),
              );
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Subscription failed: $e')),
              );
            }
          },
          child: const Text('Subscribe'),
        ),
      ],
    );
  }
}

class TaskCard extends ConsumerWidget {
  const TaskCard({
    super.key,
    required this.campaignId,
    required this.task,
    required this.isCampaignJoined,
  });

  final String campaignId;
  final Task task;
  final bool isCampaignJoined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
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
            if (isCampaignJoined && task.remainingNumber > 0)
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => ContributeToTaskDialog(
                        campaignId: campaignId,
                        task: task,
                      ),
                    );
                  },
                  child: const Text('Contribute'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
