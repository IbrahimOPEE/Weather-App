import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/location_model.dart';

class LocationStorageService {
  static const String _storageKey = 'saved_locations';

  // Save locations to local storage
  Future<void> saveLocations(List<SavedLocation> locations) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationsJson = locations
          .map((location) => json.encode(location.toJson()))
          .toList();
      await prefs.setStringList(_storageKey, locationsJson);
    } catch (e) {
      print('Error saving locations: $e');
    }
  }

  // Load locations from local storage
  Future<List<SavedLocation>> loadLocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationsJson = prefs.getStringList(_storageKey);

      if (locationsJson == null || locationsJson.isEmpty) {
        // Return default current location if no saved locations
        return [
          SavedLocation(name: 'Current Location', isCurrentLocation: true),
        ];
      }

      final locations = locationsJson
          .map((jsonStr) => SavedLocation.fromJson(json.decode(jsonStr)))
          .toList();

      // Ensure "Current Location" is always first
      final hasCurrentLocation = locations.any((loc) => loc.isCurrentLocation);
      if (!hasCurrentLocation) {
        locations.insert(0, SavedLocation(name: 'Current Location', isCurrentLocation: true));
      }

      return locations;
    } catch (e) {
      print('Error loading locations: $e');
      // Return default current location on error
      return [
        SavedLocation(name: 'Current Location', isCurrentLocation: true),
      ];
    }
  }

  // Add a new location
  Future<void> addLocation(SavedLocation location) async {
    final locations = await loadLocations();

    // Check if location already exists
    final exists = locations.any((loc) => loc.name == location.name);
    if (!exists) {
      locations.add(location);
      await saveLocations(locations);
    }
  }

  // Remove a location
  Future<void> removeLocation(SavedLocation location) async {
    // Don't allow removing current location
    if (location.isCurrentLocation) {
      return;
    }

    final locations = await loadLocations();
    locations.removeWhere((loc) => loc.name == location.name);
    await saveLocations(locations);
  }

  // Clear all locations except current location
  Future<void> clearAllLocations() async {
    await saveLocations([
      SavedLocation(name: 'Current Location', isCurrentLocation: true),
    ]);
  }

  // Check if a location exists
  Future<bool> locationExists(String locationName) async {
    final locations = await loadLocations();
    return locations.any((loc) => loc.name == locationName);
  }
}
