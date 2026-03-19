import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WeatherCacheService {
  static const String _cachePrefix = 'weather_cache_';
  static const String _timestampPrefix = 'weather_timestamp_';
  static const Duration _cacheExpiration = Duration(minutes: 30);

  // Save weather data to cache
  Future<void> cacheWeatherData(String locationKey, Map<String, dynamic> weatherData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String cacheKey = '$_cachePrefix$locationKey';
      final String timestampKey = '$_timestampPrefix$locationKey';
      
      // Save weather data
      await prefs.setString(cacheKey, json.encode(weatherData));
      
      // Save timestamp
      await prefs.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
      
      print('Weather data cached for: $locationKey');
    } catch (e) {
      print('Error caching weather data: $e');
    }
  }

  // Load cached weather data
  Future<Map<String, dynamic>?> getCachedWeatherData(String locationKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String cacheKey = '$_cachePrefix$locationKey';
      final String timestampKey = '$_timestampPrefix$locationKey';
      
      final String? cachedData = prefs.getString(cacheKey);
      final int? timestamp = prefs.getInt(timestampKey);
      
      if (cachedData == null || timestamp == null) {
        return null;
      }
      
      // Check if cache is still valid
      final DateTime cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final bool isExpired = DateTime.now().difference(cacheTime) > _cacheExpiration;
      
      if (isExpired) {
        print('Cache expired for: $locationKey');
        return null;
      }
      
      print('Cache hit for: $locationKey');
      return json.decode(cachedData) as Map<String, dynamic>;
    } catch (e) {
      print('Error loading cached weather data: $e');
      return null;
    }
  }

  // Check if cache exists and is valid
  Future<bool> isCacheValid(String locationKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String timestampKey = '$_timestampPrefix$locationKey';
      final int? timestamp = prefs.getInt(timestampKey);
      
      if (timestamp == null) {
        return false;
      }
      
      final DateTime cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final bool isExpired = DateTime.now().difference(cacheTime) > _cacheExpiration;
      
      return !isExpired;
    } catch (e) {
      return false;
    }
  }

  // Clear cache for a specific location
  Future<void> clearCache(String locationKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String cacheKey = '$_cachePrefix$locationKey';
      final String timestampKey = '$_timestampPrefix$locationKey';
      
      await prefs.remove(cacheKey);
      await prefs.remove(timestampKey);
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  // Clear all weather caches
  Future<void> clearAllCaches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      for (final key in keys) {
        if (key.startsWith(_cachePrefix) || key.startsWith(_timestampPrefix)) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      print('Error clearing all caches: $e');
    }
  }

  // Generate a cache key based on location
  String generateLocationKey(String? cityName, double? lat, double? lon) {
    if (cityName != null && cityName.isNotEmpty) {
      return 'city_${cityName.toLowerCase().replaceAll(' ', '_')}';
    } else if (lat != null && lon != null) {
      return 'coords_${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
    } else {
      return 'current_location';
    }
  }
}
