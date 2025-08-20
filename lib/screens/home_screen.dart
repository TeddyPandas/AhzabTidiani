import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/campaign_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final campaignsAsyncValue = ref.watch(campaignProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zikr Campaigns'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(campaignProvider.notifier).reloadAllCampaigns(),
          ),
          IconButton(
            icon: const Icon(Icons.vpn_key),
            onPressed: () => _showAccessCodeDialog(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          _buildFilterAndSortOptions(),
          const SizedBox(height: 16),
          Expanded(
            child: campaignsAsyncValue.when(
              skipLoadingOnRefresh: false,
              data: (campaigns) {
                if (campaigns.isEmpty) {
                  return const Center(child: Text("No campaigns available."));
                } else {
                  return ListView.builder(
                    itemCount: campaigns.length,
                    itemBuilder: (context, index) {
                      final campaign = campaigns[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(campaign.name),
                          subtitle: Text(campaign.category),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () => GoRouter.of(context).push('/campaign/${campaign.id}'),
                        ),
                      );
                    },
                  );
                }
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
                });
                return Center(child: Text('Error: $error'));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterAndSortOptions() {
    final campaignNotifier = ref.read(campaignProvider.notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("Filters & Sort", style: Theme.of(context).textTheme.titleLarge),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildFilterDropdown("Category", campaignNotifier.currentFilter, campaignNotifier.setFilter, ["All", "Work", "Personal", "Family", "Health", "Education", "Other"]),
              const SizedBox(width: 16),
              _buildSortDropdown("Sort By", campaignNotifier.currentSort, campaignNotifier.setSort, ["Name", "Category", "Start Date", "End Date"]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, ValueChanged<String> onChanged, List<String> options) {
    return DropdownButton<String>(
      value: value,
      onChanged: (newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
      items: options.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
    );
  }

  Widget _buildSortDropdown(String label, String value, ValueChanged<String> onChanged, List<String> options) {
    return _buildFilterDropdown(label, value, onChanged, options);
  }

  void _showAccessCodeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final accessCodeController = TextEditingController();
        return AlertDialog(
          title: const Text('Enter Access Code'),
          content: TextField(
            controller: accessCodeController,
            decoration: const InputDecoration(labelText: 'Access Code'),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Submit'),
              onPressed: () {
                final accessCode = accessCodeController.text;
                if (accessCode.isNotEmpty) {
                  ref.read(campaignProvider.notifier).loadPrivateCampaign(accessCode);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }
}
