import 'dart:convert';
import 'package:http/http.dart' as http;
import 'developer_settings_service.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.weatherapi.com/v1';
  static const String _apiKey = '70e6fb9c8bad4bc8986162005252105'; // Replace with your API key
  final DeveloperSettingsService _devSettings = DeveloperSettingsService();

  // Get current weather by city name
  Future<Map<String, dynamic>> getCurrentWeather(String city) async {
    // Check if developer mode is enabled
    if (_devSettings.isEnabled) {
      return _devSettings.getMockWeatherData();
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/current.json?key=$_apiKey&q=$city&aqi=no'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  // Get forecast weather by city name
  Future<Map<String, dynamic>> getForecastWeather(String city, {int days = 4}) async {
    // Check if developer mode is enabled
    if (_devSettings.isEnabled) {
      return _devSettings.getMockWeatherData();
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/forecast.json?key=$_apiKey&q=$city&days=$days&aqi=yes&alerts=no'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Error fetching forecast: $e');
    }
  }

  // Get weather by coordinates
  Future<Map<String, dynamic>> getWeatherByCoordinates(double lat, double lon) async {
    // Check if developer mode is enabled
    if (_devSettings.isEnabled) {
      return _devSettings.getMockWeatherData();
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/forecast.json?key=$_apiKey&q=$lat,$lon&days=4&aqi=yes&alerts=no'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  // Search for locations (autocomplete)
  Future<List<Map<String, dynamic>>> searchLocations(String query) async {
    if (query.isEmpty) {
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search.json?key=$_apiKey&q=$query'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => item as Map<String, dynamic>).toList();
      } else {
        throw Exception('Failed to search locations');
      }
    } catch (e) {
      throw Exception('Error searching locations: $e');
    }
  }
}
