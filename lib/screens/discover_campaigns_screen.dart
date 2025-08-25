import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/providers/campaign_provider.dart';
import 'package:zikr_app/providers/user_campaign_provider.dart';
import 'package:zikr_app/screens/campaign_details_screen.dart';

class DiscoverCampaignsScreen extends ConsumerStatefulWidget {
  const DiscoverCampaignsScreen({super.key});

  @override
  ConsumerState<DiscoverCampaignsScreen> createState() => _DiscoverCampaignsScreenState();
}

class _DiscoverCampaignsScreenState extends ConsumerState<DiscoverCampaignsScreen> {
  // For now, simple filter and sort state. This can be expanded later.
  String _selectedCategoryFilter = 'All';
  String _selectedSortOrder = 'Name';

  @override
  Widget build(BuildContext context) {
    final allCampaignsAsyncValue = ref.watch(campaignProvider);
    final userCampaignsAsyncValue = ref.watch(userCampaignsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Campaigns'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                // Category Filter
                DropdownButton<String>(
                  value: _selectedCategoryFilter,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedCategoryFilter = newValue;
                        ref.read(campaignProvider.notifier).setFilter(newValue);
                      });
                    }
                  },
                  items: <String>['All', 'Personal', 'Community', 'Health'] // Mock categories for now
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
                const SizedBox(width: 16),
                // Sort Order
                DropdownButton<String>(
                  value: _selectedSortOrder,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedSortOrder = newValue;
                        ref.read(campaignProvider.notifier).setSort(newValue);
                      });
                    }
                  },
                  items: <String>['Name', 'Start Date', 'End Date', 'Category'] // Mock sort options
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: allCampaignsAsyncValue.when(
              data: (allCampaigns) {
                final joinedCampaignIds = userCampaignsAsyncValue.value?.map((uc) => uc.campaignId).toSet() ?? {};
                final availableCampaigns = allCampaigns.where((campaign) => !joinedCampaignIds.contains(campaign.id)).toList();

                if (availableCampaigns.isEmpty) {
                  return const Center(child: Text('No campaigns available to discover.'));
                }

                return ListView.builder(
                  itemCount: availableCampaigns.length,
                  itemBuilder: (context, index) {
                    final campaign = availableCampaigns[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                      child: ListTile(
                        title: Text(campaign.name),
                        subtitle: Text('By: ${campaign.createdBy} - Category: ${campaign.category}'),
                        trailing: ElevatedButton(
                          onPressed: () async {
                            // Simulate join process - this will use the same logic as CampaignDetailsScreen
                            if (!campaign.isPublic) {
                              // For private campaigns, we'd ideally have an access code entry here
                              // For now, we'll just show a snackbar if it's private and not directly joinable
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('This is a private campaign. Access code required.')),
                              );
                            } else {
                              await ref.read(userCampaignsProvider.notifier).joinCampaign(campaign.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Joined \'${campaign.name}\' campaign!')),
                                );
                              }
                            }
                          },
                          child: const Text('Join'),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CampaignDetailsScreen(campaignId: campaign.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) {
                return Center(child: Text('Error loading campaigns: $error'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
