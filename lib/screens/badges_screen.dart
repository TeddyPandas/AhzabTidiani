import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/models/badge.dart' as my_badge;
import 'package:zikr_app/providers/badge_provider.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badgesAsyncValue = ref.watch(badgeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Badges')),
      body:  
          badgesAsyncValue.when(
            data: (badges) => GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: badges.length,
              itemBuilder: (context, index) => _buildBadgeItem(context, badges[index]),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
              });
              return Center(child: Text('Error: $error'));
            },
      ),
    );
  }

  Widget _buildBadgeItem(BuildContext context, my_badge.Badge badge) {
    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.network(badge.imageUrl, height: 80),
          const SizedBox(height: 8),
          Text(badge.name, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(badge.description, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

