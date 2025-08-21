import 'package:google_maps_flutter/google_maps_flutter.dart';

class WazifaPlace {
  final String id;
  final String name;
  final String description;
  final String photoUrl;
  final LatLng location;
  final String address;

  WazifaPlace({
    required this.id,
    required this.name,
    required this.description,
    required this.photoUrl,
    required this.location,
    required this.address,
  });
  
  // Validation function for location
  // ignore: unused_element
  void _validateLocation(LatLng location) {
    if (location.latitude < -90 || location.latitude > 90) {
      throw Exception('Invalid latitude: ${location.latitude}');
    }
    if (location.longitude < -180 || location.longitude > 180) {
      throw Exception('Invalid longitude: ${location.longitude}');
    }
  }

  // Factory constructor to create a WazifaPlace object from a JSON map
  factory WazifaPlace.fromJson(Map<String, dynamic> json) {
    final location = LatLng(json['latitude'], json['longitude']);
    return WazifaPlace(      
      id: json['id'],
      name: json['name'],
      description: json['description'],
      photoUrl: json['photo_url'],
      location: location,
      address: json['address'],
    );
  }

  // Convert the WazifaPlace object to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'photo_url': photoUrl,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'address': address,
    };
  }
}

