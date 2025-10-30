import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart'; // Import go_router
import 'package:zikr_app/providers/campaign_providers.dart';
import 'package:zikr_app/models/task.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsyncValue = ref.watch(campaignsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Campaigns'),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard),
            onPressed: () {
              context.go('/dashboard'); // Use context.go for navigation
            },
          ),
        ],
      ),
      body: campaignsAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (campaigns) {
          return ListView.builder(
            itemCount: campaigns.length,
            itemBuilder: (context, index) {
              final campaign = campaigns[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        campaign.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text('Created by: ${campaign.createdBy}'),
                      Text(
                          'Dates: ${campaign.startDate.toLocal().toString().split(' ')[0]} - ${campaign.endDate.toLocal().toString().split(' ')[0]}'),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: ElevatedButton(
                          onPressed: () => _showSubscribeDialog(
                              context, ref, campaign.id, campaign.tasks),
                          child: const Text('Subscribe'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showSubscribeDialog(BuildContext context, WidgetRef ref,
      String campaignId, List<Task> tasks) {
    final quantities = <String, TextEditingController>{};
    for (var task in tasks) {
      quantities[task.id] = TextEditingController();
    }
    // State for checkboxes
    final selectedTasks = <String, bool>{};
    for (var task in tasks) {
      selectedTasks[task.id] = false;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Subscribe to Tasks'),
          content: SingleChildScrollView(
            // Use a StatefulWidget to manage checkbox state
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: tasks.map((task) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Checkbox(
                            value: selectedTasks[task.id],
                            onChanged: (bool? value) {
                              setState(() {
                                selectedTasks[task.id] = value ?? false;
                              });
                            },
                          ),
                          Expanded(
                              child: Text(
                                  '${task.name} (Restant: ${task.remainingNumber})')),
                          if (selectedTasks[task.id] == true)
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: quantities[task.id],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Qté',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final Map<String, int> tasksToSubscribe = {};
                for (var task in tasks) {
                  // Only consider tasks that are checked
                  if (selectedTasks[task.id] == true) {
                    final text = quantities[task.id]?.text;
                    if (text == null || text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Veuillez entrer une quantité pour ${task.name}.')),
                      );
                      return; // Stop submission
                    }
                    final quantity = int.tryParse(text);
                    if (quantity != null && quantity > 0) {
                      tasksToSubscribe[task.id] = quantity;
                    }
                  }
                }

                if (tasksToSubscribe.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Veuillez sélectionner au moins une tâche et entrer une quantité.')),
                  );
                  return;
                }

                final notifier =
                    ref.read(campaignSubscriptionNotifierProvider.notifier);
                await notifier.registerAndSubscribe(
                  campaignId: campaignId,
                  taskQuantities: tasksToSubscribe,
                );

                notifier.state.whenOrNull(
                  error: (err, st) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Subscription failed: $err')),
                    );
                  },
                  data: (_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Successfully subscribed to tasks!')),
                    );
                    Navigator.of(context).pop();
                  },
                );
              },
              child: const Text('Subscribe'),
            ),
          ],
        );
      },
    );
  }
}
