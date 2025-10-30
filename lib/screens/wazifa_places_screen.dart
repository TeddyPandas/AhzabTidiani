import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zikr_app/models/wazifa_place.dart';
import 'package:zikr_app/providers/wazifa_place_provider.dart';
import 'package:zikr_app/screens/add_wazifa_place_screen.dart';
import 'package:zikr_app/screens/wazifa_place_details_screen.dart';

class WazifaPlacesScreen extends ConsumerStatefulWidget {
  const WazifaPlacesScreen({super.key});

  @override
  _WazifaPlacesScreenState createState() => _WazifaPlacesScreenState();
}

class _WazifaPlacesScreenState extends ConsumerState<WazifaPlacesScreen> {
  String _searchQuery = '';
  int _selectedIndex = 2; // Wazifa is the third item (index 2)

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
      // TODO: Navigate to Ahzabs screen when route is defined
        break;
      case 2:
      // Already on Wazifa screen, no navigation needed
        break;
      case 3:
      // TODO: Navigate to Notifications screen when route is defined
        break;
      case 4:
      // TODO: Navigate to Profile screen when route is defined
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // For now, using mock data based on the image provided and the WazifaPlace model
    final List<WazifaPlace> mockWazifaPlaces = [
      WazifaPlace(
        id: '1',
        name: 'Zawiya Tidjaniya de Dakar',
        description: 'A place for spiritual gatherings and prayers.',
        photoUrl: 'https://placehold.co/100x100',
        location: const LatLng(14.7167, -17.4677),
        address: 'Dakar, Senegal • 0.5km',
      ),
      WazifaPlace(
        id: '2',
        name: 'Grande Mosquée de Touba',
        description: 'A grand mosque, central to the community.',
        photoUrl: 'https://placehold.co/100x100',
        location: const LatLng(14.8819, -14.7865),
        address: 'Touba, Senegal • 1.2km',
      ),
      WazifaPlace(
        id: '3',
        name: 'Zawiya El Hamel',
        description: 'An ancient Zawiya with rich history.',
        photoUrl: 'https://placehold.co/100x100',
        location: const LatLng(35.0333, 3.8833),
        address: 'El Hamel, Algérie • 2.8km',
      ),
      WazifaPlace(
        id: '4',
        name: 'Masjid Al-Tidjani',
        description: 'A significant mosque for the Tijani order.',
        photoUrl: 'https://placehold.co/100x100',
        location: const LatLng(34.0333, -5.0000),
        address: 'Fès, Maroc • 4.1km',
      ),
      WazifaPlace(
        id: '5',
        name: 'Lieu de Wazifa Paris',
        description: 'A local gathering spot for Wazifa in Paris.',
        photoUrl: 'https://placehold.co/100x100',
        location: const LatLng(48.8566, 2.3522),
        address: 'Paris, France • 8.5km',
      ),
    ];

    final filteredPlaces = mockWazifaPlaces.where((place) {
      return place.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          place.address.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white, // White background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Lieux de Wazifa',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un lieu...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[100], // Light grey background for search bar
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none, // No border
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredPlaces.length,
              itemBuilder: (context, index) {
                final place = filteredPlaces[index];
                Color iconColor;
                switch (index % 5) { // Assign different colors based on index for visual variety
                  case 0:
                    iconColor = Colors.purple;
                    break;
                  case 1:
                    iconColor = Colors.green;
                    break;
                  case 2:
                    iconColor = Colors.orange;
                    break;
                  case 3:
                    iconColor = Colors.blue;
                    break;
                  case 4:
                    iconColor = Colors.red;
                    break;
                  default:
                    iconColor = Colors.grey;
                }
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  color: Colors.grey[100], // Light grey card background
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: InkWell(
                    onTap: () {
                      context.go('/wazifa-place-details/${place.id}');
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.1), // Lighter shade of the icon color
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.location_on, color: iconColor, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  place.address, // Displaying address here
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                context.go('/add-wazifa-place');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // Green button background
                foregroundColor: Colors.white, // White text color
                minimumSize: const Size(double.infinity, 50), // Full width button
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Add Place',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  BottomNavigationBar _buildBottomNavigationBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      items: <BottomNavigationBarItem>[
        BottomNavigationBarItem(
            icon: Icon(Icons.home, color: _selectedIndex == 0 ? Colors.green : Colors.grey),
            label: 'Accueil'
        ),
        BottomNavigationBarItem(
            icon: Icon(Icons.book, color: _selectedIndex == 1 ? Colors.green : Colors.grey),
            label: 'Ahzabs'
        ),
        BottomNavigationBarItem(
            icon: Icon(Icons.location_on, color: _selectedIndex == 2 ? Colors.green : Colors.grey),
            label: 'Wazifa'
        ),
        BottomNavigationBarItem(
            icon: Icon(Icons.notifications, color: _selectedIndex == 3 ? Colors.green : Colors.grey),
            label: 'Notifs'
        ),
        BottomNavigationBarItem(
            icon: Icon(Icons.person, color: _selectedIndex == 4 ? Colors.green : Colors.grey),
            label: 'Profil'
        ),
      ],
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.green,
      unselectedItemColor: Colors.grey,
      onTap: _onItemTapped,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
    );
  }
}