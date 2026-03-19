import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'dart:ui';
import '../main.dart' as main_file;
import 'location_management_page.dart';
import '../models/location_model.dart';
import '../services/location_storage_service.dart';
import '../utils/background_colors.dart';
import '../widgets/developer_settings_dialog.dart';

class WeatherHomeScreen extends StatelessWidget {
  const WeatherHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WeatherHomeWithNavigation();
  }
}

// Extension to add navigation to the existing WeatherHome
class WeatherHomeWithNavigation extends StatefulWidget {
  const WeatherHomeWithNavigation({super.key});

  @override
  State<WeatherHomeWithNavigation> createState() => _WeatherHomeWithNavigationState();
}

class _WeatherHomeWithNavigationState extends State<WeatherHomeWithNavigation> {
  final LocationStorageService _locationStorage = LocationStorageService();
  List<SavedLocation> _locations = [];
  late PageController _pageController;
  int _currentPage = 0;
  bool _isLoading = true;
  BoxDecoration? _currentDecoration;
  Map<int, BoxDecoration> _pageDecorations = {}; // Store decorations for each page
  int _refreshKey = 0; // Key to force rebuild of weather widgets

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    final locations = await _locationStorage.loadLocations();
    setState(() {
      _locations = locations;
      _isLoading = false;
    });
  }

  void _navigateToLocation(SavedLocation? selectedLocation) {
    if (selectedLocation != null) {
      final index = _locations.indexWhere((loc) => loc.name == selectedLocation.name);
      if (index != -1 && _pageController.hasClients) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  /// Reload all weather data
  void _reloadWeatherData() {
    setState(() {
      _refreshKey++;
      _pageDecorations.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Refreshing weather data...'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
          decoration: _currentDecoration ?? BackgroundColors.getTimeBasedDecoration(DateTime.now()),
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Shared animated background
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
          decoration: _currentDecoration ?? BackgroundColors.getTimeBasedDecoration(DateTime.now()),
          child: const SizedBox.expand(),
        ),
        // PageView with weather content (header hidden in each page)
        PageView.builder(
          controller: _pageController,
          physics: const ClampingScrollPhysics(),
          pageSnapping: true,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
            // Apply the decoration for the new page after a delay to let page settle
            Future.delayed(const Duration(milliseconds: 150), () {
              if (mounted && _pageDecorations.containsKey(index)) {
                setState(() {
                  _currentDecoration = _pageDecorations[index];
                });
              }
            });
          },
          itemCount: _locations.length,
          itemBuilder: (context, index) {
            final location = _locations[index];
            return main_file.WeatherHome(
              key: ValueKey('${location.name}_$_refreshKey'),
              cityName: location.isCurrentLocation ? null : location.name,
              currentPageIndex: _currentPage,
              totalPages: _locations.length,
              onLocationsUpdated: _loadLocations,
              onLocationSelected: _navigateToLocation,
              showHeader: false, // Hide individual headers
              onBackgroundChanged: (decoration) {
                // Store the decoration for this page
                _pageDecorations[index] = decoration;
                // Only immediately update if this is the current page and page is settled
                if (index == _currentPage && mounted) {
                  // Check if we're not currently swiping
                  final currentPagePosition = _pageController.hasClients ? _pageController.page : null;
                  if (currentPagePosition != null && (currentPagePosition - _currentPage).abs() < 0.1) {
                    setState(() {
                      _currentDecoration = decoration;
                    });
                  }
                }
              },
            );
          },
        ),
        // Fixed header that stays on top
        _buildFixedHeader(),
      ],
    );
  }

  Widget _buildFixedHeader() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        IconButton(
                          icon: const Icon(FluentIcons.add_24_filled, color: Colors.white, size: 20),
                          onPressed: () async {
                            final selectedLocation = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LocationManagementPage(),
                              ),
                            );

                            await _loadLocations();

                            if (selectedLocation != null) {
                              _navigateToLocation(selectedLocation);
                            }
                          },
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints(),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(FluentIcons.more_vertical_24_filled, color: Colors.white, size: 20),
                          padding: const EdgeInsets.all(6),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          offset: const Offset(0, 40),
                          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'developer_tools',
                              child: Row(
                                children: [
                                  Icon(Icons.developer_mode, size: 20, color: Color(0xFF2674FF)),
                                  SizedBox(width: 12),
                                  Text('Developer Tools'),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (String value) async {
                            if (value == 'developer_tools') {
                              final shouldRefresh = await showDialog<bool>(
                                context: context,
                                builder: (context) => const DeveloperSettingsDialog(),
                              );
                              
                              if (shouldRefresh == true && mounted) {
                                setState(() {
                                  // Increment refresh key to force rebuild all weather widgets
                                  _refreshKey++;
                                  _pageDecorations.clear(); // Clear cached decorations
                                });
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
