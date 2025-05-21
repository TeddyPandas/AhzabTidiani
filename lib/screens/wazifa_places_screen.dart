// ignore_for_file: library_private_types_in_public_api, unused_local_variable, unused_field, unused_import

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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


  @override
  Widget build(BuildContext context) {
    final wazifaPlacesAsyncValue = ref.watch(wazifaPlaceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wazifa Places'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Wazifa Places',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: Container(), // Placeholder for the list of wazifa places
          ),
        ],
      ),
    );
  }
}

