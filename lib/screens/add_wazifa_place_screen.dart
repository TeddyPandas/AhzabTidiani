import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/models/wazifa_place.dart';
import 'package:zikr_app/providers/wazifa_place_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

class AddWazifaPlaceScreen extends ConsumerStatefulWidget {
  const AddWazifaPlaceScreen({super.key});

  @override
  _AddWazifaPlaceScreenState createState() => _AddWazifaPlaceScreenState();
}

class _AddWazifaPlaceScreenState extends ConsumerState<AddWazifaPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  LatLng? _selectedLocation;
  String? _photoUrl;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Wazifa Place')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Address'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an address';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _selectLocation,
              child: const Text('Select Location'),
            ),
            if (_selectedLocation != null)
              Text('Selected: ${_selectedLocation!.latitude}, ${_selectedLocation!.longitude}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _pickImage,
              child: const Text('Pick Image'),
            ),
            if (_photoUrl != null && !_isUploading)
              Image.network(_photoUrl!, height: 100, width: 100, fit: BoxFit.cover)
            else if (_isUploading)
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: () async {
                  try {
                    await _submitForm();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                }, child: const Text('Add Place')),
          ],
        ),
      ),
    );
  }

  // Select the current location of the device
  Future<void> _selectLocation() async {
    try {
      // Check for location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied')),
          );
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions are permanently denied, we cannot request permissions.')),
        );
        return;
      }

      // Get the current position
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get current location: $e')),
      );
    }
  }

  // Pick an image from the gallery
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final file = XFile(pickedFile.path);
      final fileName = '${const Uuid().v4()}.jpg'; // Use UUID for unique file names
      final filePath = 'wazifa_places/$fileName';

      // Upload the image to Supabase storage
      await Supabase.instance.client.storage.from('images').upload(filePath, file as File);

      // Get the public URL of the uploaded image
      final publicUrl = Supabase.instance.client.storage.from('images').getPublicUrl(filePath);

      setState(() {
        _photoUrl = publicUrl;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image upload failed: $e')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  // Submit the form and add the new Wazifa place
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _selectedLocation != null && _photoUrl != null) {
      final newPlace = WazifaPlace(
        id: const Uuid().v4(), // Generate a unique ID
        name: _nameController.text,
        description: _descriptionController.text,
        photoUrl: _photoUrl!,
        location: _selectedLocation!,
        address: _addressController.text,
      );

      await ref.read(wazifaPlaceProvider.notifier).addWazifaPlace(newPlace);
        Navigator.of(context).pop();
    } else if (_selectedLocation == null) {
        throw Exception('Please fill all fields and select a location');
    } else if (_photoUrl == null) {
        throw Exception('Please fill all fields and select an image');
    }
  }

}