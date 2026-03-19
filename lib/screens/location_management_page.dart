import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'dart:async';
import 'dart:ui';
import '../services/weather_service.dart';
import '../services/location_storage_service.dart';
import '../services/weather_cache_service.dart';
import '../models/location_model.dart';
import '../models/weather_data.dart';
import '../utils/background_colors.dart';

class LocationManagementPage extends StatefulWidget {
  const LocationManagementPage({super.key});

  @override
  State<LocationManagementPage> createState() => _LocationManagementPageState();
}

class _LocationManagementPageState extends State<LocationManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  final LocationStorageService _storageService = LocationStorageService();
  final WeatherCacheService _cacheService = WeatherCacheService();
  List<SavedLocation> _savedLocations = [];
  final Map<String, WeatherData> _weatherDataMap = {};

  List<LocationSearchResult> _searchResults = [];
  bool _isSearching = false;
  bool _isLoading = false;
  bool _isLoadingLocations = true;
  String? _errorMessage;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadSavedLocations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadSavedLocations() async {
    setState(() {
      _isLoadingLocations = true;
    });

    final locations = await _storageService.loadLocations();

    setState(() {
      _savedLocations = locations;
      _isLoadingLocations = false;
    });

    // Load weather data for each location
    _loadWeatherForLocations();
  }

  Future<void> _loadWeatherForLocations() async {
    for (final location in _savedLocations) {
      final cacheKey = _cacheService.generateLocationKey(
        location.isCurrentLocation ? null : location.name,
        location.lat,
        location.lon,
      );

      try {
        // Try cache first
        var cachedData = await _cacheService.getCachedWeatherData(cacheKey);
        
        if (cachedData != null) {
          if (mounted) {
            setState(() {
              _weatherDataMap[location.name] = WeatherData.fromJson(cachedData);
            });
          }
        }

        // Fetch fresh data
        final data = location.isCurrentLocation
            ? null // Skip current location for now
            : await _weatherService.getForecastWeather(location.name);

        if (data != null) {
          await _cacheService.cacheWeatherData(cacheKey, data);
          
          if (mounted) {
            setState(() {
              _weatherDataMap[location.name] = WeatherData.fromJson(data);
            });
          }
        }
      } catch (e) {
        print('Error loading weather for ${location.name}: $e');
      }
    }
  }

  void _performSearch(String query) {
    // Cancel previous timer
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoading = true;
      _errorMessage = null;
    });

    // Debounce the API call - wait 500ms after user stops typing
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final results = await _weatherService.searchLocations(query);

        if (mounted) {
          setState(() {
            _searchResults = results
                .map((json) => LocationSearchResult.fromJson(json))
                .toList();
            _isLoading = false;
            if (_searchResults.isEmpty) {
              _errorMessage = 'No locations found';
            }
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _searchResults = [];
            _isLoading = false;
            _errorMessage = 'Error searching locations';
          });
        }
      }
    });
  }

  Future<void> _addLocation(LocationSearchResult location) async {
    if (!_savedLocations.any((loc) => loc.name == location.displayName)) {
      final newLocation = SavedLocation(
        name: location.displayName,
        isCurrentLocation: false,
        lat: location.lat,
        lon: location.lon,
      );

      await _storageService.addLocation(newLocation);

      setState(() {
        _savedLocations.add(newLocation);
        _searchController.clear();
        _searchResults = [];
        _isSearching = false;
        _errorMessage = null;
      });

      // Load weather for newly added location
      _loadWeatherForLocations();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${location.displayName} added'),
            backgroundColor: Colors.black.withOpacity(0.8),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _removeLocation(int index) async {
    final location = _savedLocations[index];
    if (location.isCurrentLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cannot remove current location'),
          backgroundColor: Colors.red.withOpacity(0.8),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    await _storageService.removeLocation(location);

    setState(() {
      _savedLocations.removeAt(index);
      _weatherDataMap.remove(location.name);
    });
  }

  Future<void> _removeLocationWithAnimation(int index) async {
    final location = _savedLocations[index];
    if (location.isCurrentLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cannot remove current location'),
          backgroundColor: Colors.red.withOpacity(0.8),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    await _storageService.removeLocation(location);

    setState(() {
      _savedLocations.removeAt(index);
      _weatherDataMap.remove(location.name);
    });
  }

  void _selectLocation(SavedLocation location) {
    Navigator.pop(context, location);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF010101) : Colors.grey.shade50;
    final backgroundGradientEnd = isDark ? const Color(0xFF010101) : Colors.grey.shade100;
    final textColor = isDark ? Colors.white : Colors.black87;
    final iconColor = isDark ? Colors.white70 : Colors.black87;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cardColor = isDark ? Colors.grey.shade800 : Colors.white;
    final searchBarColor = isDark ? Colors.grey.shade800 : Colors.grey.shade100;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              backgroundColor,
              backgroundGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(FluentIcons.arrow_left_24_filled, color: iconColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Manage Locations',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: searchBarColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderColor,
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _performSearch,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: 'Search for a city...',
                      hintStyle: TextStyle(color: subtextColor),
                      prefixIcon: _isLoading
                          ? Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(subtextColor),
                                ),
                              ),
                            )
                          : Icon(FluentIcons.search_24_regular, color: subtextColor),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(FluentIcons.dismiss_24_regular, color: subtextColor),
                              onPressed: () {
                                _searchController.clear();
                                _performSearch('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Content
              Expanded(
                child: _isLoadingLocations
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
                        ),
                      )
                    : _isSearching
                        ? _buildSearchResults()
                        : _buildSavedLocations(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final lightSubtextColor = isDark ? Colors.grey.shade500 : Colors.grey.shade500;
    final cardColor = isDark ? Colors.grey.shade800 : Colors.white;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FluentIcons.error_circle_24_regular,
              color: Colors.red.shade400,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(
                color: subtextColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please try a different search',
              style: TextStyle(
                color: lightSubtextColor,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FluentIcons.search_24_regular,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(
                color: subtextColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final location = _searchResults[index];
        final isAlreadySaved = _savedLocations.any((loc) => loc.name == location.displayName);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: borderColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              leading: Icon(
                FluentIcons.location_24_filled,
                color: Colors.blue.shade600,
              ),
              title: Text(
                location.name,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                location.region.isNotEmpty
                    ? '${location.region}, ${location.country}'
                    : location.country,
                style: TextStyle(
                  color: subtextColor,
                  fontSize: 12,
                ),
              ),
              trailing: isAlreadySaved
                  ? Icon(
                      FluentIcons.checkmark_24_filled,
                      color: Colors.green.shade600,
                    )
                  : Icon(
                      FluentIcons.add_24_regular,
                      color: Colors.blue.shade600,
                    ),
              onTap: isAlreadySaved ? null : () => _addLocation(location),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSavedLocations() {
    final isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final lightSubtextColor = isDark ? Colors.grey.shade500 : Colors.grey.shade500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Saved Locations',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _savedLocations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        FluentIcons.location_off_24_regular,
                        color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No saved locations',
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Search and add locations above',
                        style: TextStyle(
                          color: lightSubtextColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _savedLocations.length,
                  itemBuilder: (context, index) {
                    final location = _savedLocations[index];
                    final weatherData = _weatherDataMap[location.name];
                    
                    return AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildLocationCard(location, weatherData, index),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLocationCard(SavedLocation location, WeatherData? weatherData, int index) {
    // Get gradient based on local time
    final decoration = weatherData != null
        ? BackgroundColors.getTimeBasedDecoration(
            weatherData.localTime ?? DateTime.now(),
            sunrise: weatherData.sunrise,
            sunset: weatherData.sunset,
          )
        : BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.grey.shade300,
                Colors.grey.shade400,
              ],
            ),
          );

    return Dismissible(
      key: Key(location.name),
      direction: location.isCurrentLocation ? DismissDirection.none : DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return true;
      },
      onDismissed: (direction) {
        _removeLocationWithAnimation(index);
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 32),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6B6B),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(
          FluentIcons.delete_24_filled,
          color: Colors.white,
          size: 28,
        ),
      ),
      child: GestureDetector(
        onTap: () => _selectLocation(location),
        child: Container(
          constraints: const BoxConstraints(minHeight: 100),
          decoration: decoration.copyWith(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left side - Location info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          location.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (weatherData?.localTime != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              _formatTime(weatherData!.localTime!),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        if (weatherData != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                weatherData.condition,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'H:${weatherData.maxTemp.round()}° L:${weatherData.minTemp.round()}°',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Right side - Temperature only
                  if (weatherData != null)
                    Text(
                      '${weatherData.temperature.round()}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                        height: 1.0,
                      ),
                    )
                  else
                    const SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
