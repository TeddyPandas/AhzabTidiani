import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zikr_app/providers/auth_provider.dart';
import 'package:zikr_app/providers/campaign_provider.dart';
import 'package:zikr_app/screens/badges_screen.dart';
import 'package:zikr_app/services/sharing_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final userCampaignsAsyncValue = ref.watch(userCampaignsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Picture
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(user.photoURL ?? ''),
                    onBackgroundImageError: (exception, stackTrace) {
                      // Fallback image or error handling
                    },
                    child: user.photoURL == null ? const Icon(Icons.person, size: 50) : null,
                  ),
                  const SizedBox(height: 16),
                  // User Name
                  Text(
                    user.displayName ?? 'No Name',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  // User Email
                  Text(
                    user.email ?? 'No Email',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  // Action Buttons
                  Expanded(
                    child: ListView(
                      children: [
                        _buildProfileButton(context, 'View My Badges', () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BadgesScreen()));
                        }),
                        _buildProfileButton(context, 'Zikr Calendar', () {
                          context.push('/calendar');
                        }),
                        _buildProfileButton(context, 'Reminder Settings', () {
                          context.push('/reminders');
                        }),
                        _buildProfileButton(context, 'Silsila', () {
                          context.push('/silsila');
                        }),
                        _buildProfileButton(context, 'Share My Achievements', () {
                          SharingService.shareAchievement('completing 1000 Zikr');
                        }),
                        // Display User Campaigns
                        const SizedBox(height: 16),
                        Text('Your Campaigns', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        userCampaignsAsyncValue.when(
                          data: (campaigns) => Column(
                            children: campaigns.map((campaign) => ListTile(
                                  title: Text(campaign.name),
                                  subtitle: Text(
                                      '${campaign.startDate.toLocal()} - ${campaign.endDate.toLocal()}'),
                                  onTap: () {
                                    // Navigate to campaign details
                                  },
                                ))
                                .toList(),
                          ),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (error, stack) => Text('Error: $error'),
                        ),
                        const SizedBox(height: 24),
                        _buildProfileButton(context, 'Sign Out', () async {
                          try {
                            await ref.read(firebaseAuthServiceProvider).signOut();
                            context.go('/auth');
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileButton(BuildContext context, String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ElevatedButton(
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }
}

