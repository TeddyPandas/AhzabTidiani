import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/providers/dashboard_provider.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: dashboardData.when(
          data: (data) {
            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text('Campaigns', style: Theme.of(context).textTheme.headlineSmall),
                DashboardItemList(items: data.campaigns.map((e) => e.name).toList()),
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

