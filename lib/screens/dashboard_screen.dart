import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/providers/campaign_providers.dart';
import 'package:zikr_app/models/campaign.dart';
import 'package:zikr_app/models/user_task.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final createdCampaignsAsyncValue = ref.watch(createdCampaignsProvider);
    final subscribedCampaignsAsyncValue =
        ref.watch(subscribedCampaignsProvider);
    final userCampaignTasksAsyncValue = ref.watch(userCampaignTasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Dashboard'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Created Campaigns',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              createdCampaignsAsyncValue.when(
                loading: () => const CircularProgressIndicator(),
                error: (err, stack) => Text('Error: $err'),
                data: (campaigns) {
                  if (campaigns.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text('No campaigns created yet.'),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: campaigns.length,
                    itemBuilder: (context, index) {
                      final campaign = campaigns[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        child: ListTile(
                          title: Text(campaign.name),
                          subtitle: Text(
                              '${campaign.startDate.toLocal().toString().split(' ')[0]} - ${campaign.endDate.toLocal().toString().split(' ')[0]}'),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                'My Subscribed Campaigns',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              subscribedCampaignsAsyncValue.when(
                loading: () => const CircularProgressIndicator(),
                error: (err, stack) => Text('Error: $err'),
                data: (campaigns) {
                  if (campaigns.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text('No campaigns subscribed yet.'),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: campaigns.length,
                    itemBuilder: (context, index) {
                      final campaign = campaigns[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        child: ExpansionTile(
                          title: Text(campaign.name),
                          subtitle: Text(
                              'Created by: ${campaign.createdBy} | Dates: ${campaign.startDate.toLocal().toString().split(' ')[0]} - ${campaign.endDate.toLocal().toString().split(' ')[0]}'),
                          children: [
                            userCampaignTasksAsyncValue.when(
                              loading: () => const CircularProgressIndicator(),
                              error: (err, stack) =>
                                  Text('Error loading tasks: $err'),
                              data: (userTasks) {
                                final tasksForCampaign = userTasks
                                    .whereType<UserTask>()
                                    .where((uct) => campaign.tasks
                                        .any((t) => t.id == uct.taskId))
                                    .toList();
                                if (tasksForCampaign.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text(
                                        'No tasks subscribed in this campaign.'),
                                  );
                                }
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: tasksForCampaign.length,
                                  itemBuilder: (context, taskIndex) {
                                    final userTask =
                                        tasksForCampaign[taskIndex];
                                    final campaignTask = campaign.tasks
                                        .firstWhere(
                                            (t) => t.id == userTask.taskId);
                                    final remainingForUser =
                                        userTask.subscribedQuantity -
                                            userTask.completedQuantity;

                                    return ListTile(
                                      contentPadding: const EdgeInsets.only(
                                          left: 32.0, right: 16.0),
                                      title: Text(campaignTask.name),
                                      subtitle: Text(
                                          'Your Quota: ${userTask.subscribedQuantity} | Remaining: $remainingForUser'),
                                      trailing: Checkbox(
                                        value: userTask.isCompleted,
                                        onChanged: userTask.isCompleted
                                            ? null
                                            : (bool? value) async {
                                                // This simplified example marks all remaining as completed.
                                                // In a real app, you might have a dialog for partial completion.
                                                if (value == true) {
                                                  final notifier = ref.read(
                                                      campaignSubscriptionNotifierProvider
                                                          .notifier);
                                                  await notifier
                                                      .markTaskCompletion(
                                                          userCampaignTaskId:
                                                              userTask.id,
                                                          completedAmount:
                                                              remainingForUser);
                                                }
                                              },
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
