import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/models/wazifa_place.dart';

final wazifaPlaceProvider = StateNotifierProvider<WazifaPlaceNotifier, AsyncValue<List<WazifaPlace>>>((ref) {
  return WazifaPlaceNotifier();
});

class WazifaPlaceNotifier extends StateNotifier<AsyncValue<List<WazifaPlace>>> {
  WazifaPlaceNotifier() : super(const AsyncValue.loading()) {
    loadWazifaPlaces();
  }

  final _supabase = Supabase.instance.client;

  // Load all Wazifa places from the database
  Future<void> loadWazifaPlaces() async {
    try {
      final response = await _supabase.from('wazifa_places').select().order('name');
      final places = (response as List).map((json) => WazifaPlace.fromJson(json)).toList();
      state = AsyncValue.data(places);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // Add a new Wazifa place to the database
  Future<void> addWazifaPlace(WazifaPlace place) async {
    try {
      final response = await _supabase.from('wazifa_places').insert(place.toJson()).select().single();
      final newPlace = WazifaPlace.fromJson(response);
      state.whenData((places) => state = AsyncValue.data([...places, newPlace]));
    } catch (e) {
      // Handle error (you might want to show an error message to the user)
      print('Error adding Wazifa place: $e');
    }
  }

  // Search for Wazifa places based on a query string
  Future<List<WazifaPlace>> searchWazifaPlaces(String query) async {
    try {
      final response = await _supabase
          .from('wazifa_places')
          .select()
          .or('name.ilike.%$query%,description.ilike.%$query%')
          .order('name');
      return (response as List).map((json) => WazifaPlace.fromJson(json)).toList();
    } catch (e) {
      // Handle error (you might want to show an error message to the user)
      print('Error searching Wazifa places: $e');
      return [];
    }
  }
}

