import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    switch (index) {
      case 0:
      // Already on Home screen, no navigation needed
        break;
      case 1:
        context.go('/dashboard'); // Campaigns screen
        break;
      case 2:
      // TODO: Navigate to Community screen when route is defined
        break;
      case 3:
      // TODO: Navigate to Profile screen when route is defined
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3A34), // Dark gray/green background
      appBar: AppBar(
        title: const Text('Zikr', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              context.go('/reminders'); // Navigate to Reminder Settings for now, assuming it's the settings page
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildUserProfileSummary(),
              const SizedBox(height: 24),
              _buildSectionTitle('Campaigns'),
              _buildCampaignsSection(),
              const SizedBox(height: 24),
              _buildSectionTitle('Daily Tracking'),
              _buildDailyTrackingSection(),
              const SizedBox(height: 24),
              _buildSectionTitle('Features'),
              _buildFeaturesSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildUserProfileSummary() {
    return Column(
      children: [
        const CircleAvatar(
          radius: 40,
          // backgroundImage: NetworkImage('https://placehold.co/100x100'), // Placeholder
          backgroundColor: Colors.white30,
        ),
        const SizedBox(height: 12),
        const Text(
          'Omar Hassan',
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Level 3', style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(width: 16),
            Text('1200 points', style: TextStyle(color: Colors.greenAccent[400], fontSize: 16)),
          ],
        ),
      ],
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildCampaignsSection() {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3, // Placeholder count
        itemBuilder: (context, index) {
          return Card(
            color: Colors.teal[700],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            margin: const EdgeInsets.only(right: 12),
            child: InkWell( // Added InkWell for tappable cards
              onTap: () {
                // TODO: Navigate to Campaign Details Screen with specific campaign ID
                context.go('/dashboard'); // For now, navigate to dashboard which was the previous campaign list
              },
              child: SizedBox(
                width: 220,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Placeholder for image
                      Container(height: 60, color: Colors.teal[600],),
                      const Spacer(),
                      const Text('Ramadan Zikr Challenge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const Text('Complete the daily zikr goals.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyTrackingSection() {
    return Card(
      color: Colors.grey[800],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell( // Added InkWell for tappable card
        onTap: () {
          context.go('/calendar'); // Navigate to Zikr Calendar Screen
        },
        child: ListTile(
          leading: const Icon(Icons.calendar_today, color: Colors.white, size: 30),
          title: const Text('Daily Zikr', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Completed 500/1000', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 5),
              LinearProgressIndicator(
                value: 0.5,
                backgroundColor: Colors.grey[700],
                valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent[400]!),
              ),
            ],
          ),
          trailing: Text('50%', style: TextStyle(color: Colors.greenAccent[400], fontSize: 20, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildFeatureCard(Icons.place, 'Wazifa Place Finder', '/wazifa-places'),
        _buildFeatureCard(Icons.badge, 'Badges', null), // TODO: Add route for Badges
        _buildFeatureCard(Icons.check_circle_outline, 'Tasks', null), // TODO: Add route for Tasks
        _buildFeatureCard(Icons.person, 'Profile', null), // TODO: Add route for Profile (feature card)
      ],
    );
  }

  Widget _buildFeatureCard(IconData icon, String label, String? route) {
    return Card(
      color: Colors.grey[800],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          if (route != null) {
            context.go(route);
          } else {
            // TODO: Handle cases where route is not defined (e.g., show a snackbar or log)
            print('Route for $label is not defined.');
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  BottomNavigationBar _buildBottomNavigationBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.grey[900],
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Campaigns'),
        BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Community'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.greenAccent[400],
      unselectedItemColor: Colors.grey,
      onTap: _onItemTapped,
    );
  }
}