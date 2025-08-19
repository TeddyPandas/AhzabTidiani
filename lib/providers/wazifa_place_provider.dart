import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zikr_app/models/wazifa_place.dart';

final wazifaPlaceProvider = StateNotifierProvider<WazifaPlaceNotifier, AsyncValue<List<WazifaPlace>>>((ref) {
  return WazifaPlaceNotifier();
});

class WazifaPlaceNotifier extends StateNotifier<AsyncValue<List<WazifaPlace>>> {
  final List<WazifaPlace> _mockPlaces = [];

  WazifaPlaceNotifier() : super(const AsyncValue.loading()) {
    loadWazifaPlaces();
  }

  Future<void> loadWazifaPlaces() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (_mockPlaces.isEmpty) {
      _mockPlaces.addAll(_getMockPlaces());
    }
    state = AsyncValue.data(List.from(_mockPlaces));
  }

  Future<void> addWazifaPlace(WazifaPlace place) async {
    final newPlace = WazifaPlace(
      id: Random().nextInt(10000).toString(),
      name: place.name,
      description: place.description,
      photoUrl: place.photoUrl,
      location: place.location,
      address: place.address,
    );
    _mockPlaces.add(newPlace);
    state = AsyncValue.data(List.from(_mockPlaces));
  }

  Future<List<WazifaPlace>> searchWazifaPlaces(String query) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (query.isEmpty) {
      return [];
    }
    final lowerCaseQuery = query.toLowerCase();
    return _mockPlaces
        .where((place) =>
            place.name.toLowerCase().contains(lowerCaseQuery) ||
            place.description.toLowerCase().contains(lowerCaseQuery))
        .toList();
  }

  List<WazifaPlace> _getMockPlaces() {
    return [
      WazifaPlace(
        id: 'wp1',
        name: 'Grand Mosque',
        description: 'A beautiful place for prayer.',
        photoUrl: 'https://example.com/mosque.jpg',
        location: const LatLng(21.4225, 39.8262), // Mecca
        address: 'Mecca, Saudi Arabia',
      ),
      WazifaPlace(
        id: 'wp2',
        name: 'Local Prayer Hall',
        description: 'A quiet and peaceful local hall.',
        photoUrl: 'https://example.com/hall.jpg',
        location: const LatLng(34.0522, -118.2437), // Los Angeles
        address: '123 Main St, Los Angeles, CA',
      ),
    ];
  }
}

