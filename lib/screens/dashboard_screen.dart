import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/providers/dashboard_provider.dart';
import 'package:zikr_app/providers/user_campaign_provider.dart'; // Import user campaign provider
import 'package:zikr_app/screens/campaign_details_screen.dart'; // Import CampaignDetailsScreen
import 'package:zikr_app/screens/discover_campaigns_screen.dart'; // Import DiscoverCampaignsScreen
import 'package:zikr_app/widgets/dashboard_item_list.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatCard({super.key, required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardData = ref.watch(dashboardProvider);
    final userCampaignsAsyncValue = ref.watch(userCampaignsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: dashboardData.when(
        data: (data) {
          final joinedCampaignIds = userCampaignsAsyncValue.value?.map((uc) => uc.campaignId).toSet() ?? {};
          final joinedCampaigns = data.campaigns.where((campaign) => joinedCampaignIds.contains(campaign.id)).toList();

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text('My Joined Campaigns', style: Theme.of(context).textTheme.headlineSmall),
              if (joinedCampaigns.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text('You have not joined any campaigns yet.'),
                )
              else
                DashboardItemList(
                  items: joinedCampaigns.map((e) => e.name).toList(),
                  onTap: (index) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CampaignDetailsScreen(campaignId: joinedCampaigns[index].id),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const DiscoverCampaignsScreen(),
                    ),
                  );
                },
                child: const Text('Discover More Campaigns'),
              ),
              const SizedBox(height: 20),
              Text('Wazifa Places', style: Theme.of(context).textTheme.headlineSmall),
              DashboardItemList(items: data.wazifaPlaces.map((e) => e.name).toList()),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Error loading dashboard data: $error')));
          });
          return Center(child: Text('Error: $error'));
        },
      ),
    );
  }
}
