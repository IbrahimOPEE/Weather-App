import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:geolocator/geolocator.dart';
import 'services/weather_service.dart';
import 'services/weather_cache_service.dart';
import 'models/weather_data.dart';
import 'screens/weather_home_screen.dart';
import 'screens/location_management_page.dart';
import 'models/location_model.dart';
import 'widgets/weather_detail_card.dart';
import 'widgets/weather_gauges.dart';
import 'widgets/wind_card.dart';
import 'widgets/sunrise_card.dart';
import 'widgets/aqi_banner.dart';
import 'widgets/hourly_forecast_widget.dart';
import 'widgets/daily_forecast_widget.dart';
import 'widgets/developer_settings_dialog.dart';
import 'widgets/weather_animations/clear_night_animation.dart';
import 'widgets/weather_animations/cloudy_animation.dart';
import 'utils/weather_helpers.dart';
import 'utils/background_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure status bar to be transparent with white icons
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const WeatherHomeWithNavigation(),
    );
  }
}

class WeatherHome extends StatefulWidget {
  final String? cityName;
  final int currentPageIndex;
  final int totalPages;
  final VoidCallback? onLocationsUpdated;
  final Function(SavedLocation?)? onLocationSelected;
  final bool showHeader;
  final Function(BoxDecoration)? onBackgroundChanged;

  const WeatherHome({
    super.key,
    this.cityName,
    this.currentPageIndex = 0,
    this.totalPages = 1,
    this.onLocationsUpdated,
    this.onLocationSelected,
    this.showHeader = true,
    this.onBackgroundChanged,
  });

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  final WeatherService _weatherService = WeatherService();
  final WeatherCacheService _cacheService = WeatherCacheService();
  WeatherData? _weatherData;
  WeatherData? _previousWeatherData; // Keep previous data for smooth transitions
  bool _isLoading = true;
  bool _isLoadingFromCache = false;
  String _errorMessage = '';
  Timer? _sunPositionTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (mounted) {
        setState(() {
          _scrollOffset = _scrollController.offset;
        });
      }
    });
    _fetchWeatherData();

    // Update sun position every minute
    _sunPositionTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  bool _isWeatherConditionSunny() {
    if (_weatherData == null) return false;
    final condition = _weatherData!.condition.toLowerCase();
    return condition.contains('sunny') || condition.contains('clear');
  }

  bool _isNightTime() {
    if (_weatherData == null) return false;
    final hour = (_weatherData!.localTime ?? DateTime.now()).hour;
    return hour >= 18 || hour < 6;
  }

  bool _isClearNight() {
    return _isWeatherConditionSunny() && _isNightTime();
  }

  bool _isCloudyCondition() {
    if (_weatherData == null) return false;
    final c = _weatherData!.condition.toLowerCase();
    return c.contains('cloud') || c.contains('overcast') || c.contains('fog') || c.contains('mist');
  }

  Future<void> _fetchWeatherData() async {
    if (!mounted) return;
    
    // Generate cache key
    final String cacheKey = _cacheService.generateLocationKey(
      widget.cityName,
      null,
      null,
    );

    // Try to load from cache first
    final cachedData = await _cacheService.getCachedWeatherData(cacheKey);
    
    if (cachedData != null) {
      // Load cached data immediately
      if (!mounted) return;
      setState(() {
        _previousWeatherData = _weatherData;
        _weatherData = WeatherData.fromJson(cachedData);
        _isLoading = false;
        _isLoadingFromCache = true;
      });
      
      // Fetch fresh data in background
      _fetchFreshWeatherData(cacheKey);
      return;
    }
    
    // No cache available, show loading
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    // Fetch fresh data
    await _fetchFreshWeatherData(cacheKey);
  }

  Future<void> _fetchFreshWeatherData(String cacheKey) async {
    try {
      Map<String, dynamic> data;

      // Check if a specific city is provided
      if (widget.cityName != null && widget.cityName!.isNotEmpty) {
        // Fetch weather for the specified city
        data = await _weatherService.getForecastWeather(widget.cityName!);
      } else {
        // Try to get current location
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          if (!mounted) return;
          setState(() {
            _errorMessage = 'Location services are disabled. Please enable location services in your device settings.';
            _isLoading = false;
            _isLoadingFromCache = false;
          });
          return;
        }

        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            if (!mounted) return;
            setState(() {
              _errorMessage = 'Location permission denied. Please grant location permission to use this app.';
              _isLoading = false;
              _isLoadingFromCache = false;
            });
            return;
          }
        }

        if (permission == LocationPermission.deniedForever) {
          if (!mounted) return;
          setState(() {
            _errorMessage = 'Location permission permanently denied. Please enable location permission in app settings.';
            _isLoading = false;
            _isLoadingFromCache = false;
          });
          return;
        }

        // Get current position
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        );

        // Fetch weather by coordinates
        data = await _weatherService.getWeatherByCoordinates(
          position.latitude,
          position.longitude,
        );
      }

      // Cache the fresh data
      await _cacheService.cacheWeatherData(cacheKey, data);

      if (!mounted) return;
      setState(() {
        _previousWeatherData = _weatherData; // Store previous data
        _weatherData = WeatherData.fromJson(data);
        _isLoading = false;
        _isLoadingFromCache = false;
      });
      
      // Notify parent about background change
      if (widget.onBackgroundChanged != null) {
        final decoration = BackgroundColors.getTimeBasedDecoration(
          _weatherData?.localTime ?? DateTime.now(),
          sunrise: _weatherData?.sunrise,
          sunset: _weatherData?.sunset,
        );
        widget.onBackgroundChanged!(decoration);
      }
    } catch (e) {
      print('Weather fetch error: $e');
      if (!mounted) return;
      setState(() {
        // Only show error if we don't have cached data
        if (!_isLoadingFromCache) {
          _errorMessage = 'Failed to fetch weather data: ${e.toString()}';
        }
        _isLoading = false;
        _isLoadingFromCache = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _sunPositionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate opacity based on scroll with smooth easing
    final scrollProgress = (_scrollOffset / 300).clamp(0.0, 1.0);

    // Apply easing curve for smooth animation
    final easedProgress = Curves.easeOutCubic.transform(scrollProgress);

    // Fade out smoothly
    final opacity = 1.0 - easedProgress;

    // Only show loading if we don't have any data (not even cached)
    if (_isLoading && _weatherData == null) {
      // Use previous gradient if available, otherwise use current time
      final loadingDecoration = _previousWeatherData != null
          ? BackgroundColors.getTimeBasedDecoration(
              _previousWeatherData!.localTime ?? DateTime.now(),
              sunrise: _previousWeatherData!.sunrise,
              sunset: _previousWeatherData!.sunset,
            )
          : BackgroundColors.getTimeBasedDecoration(
              DateTime.now(),
            );

      return Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
          decoration: loadingDecoration,
          child: const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty && _weatherData == null) {
      // Use previous gradient if available during error state
      final errorDecoration = _previousWeatherData != null
          ? BackgroundColors.getTimeBasedDecoration(
              _previousWeatherData!.localTime ?? DateTime.now(),
              sunrise: _previousWeatherData!.sunrise,
              sunset: _previousWeatherData!.sunset,
            )
          : BackgroundColors.getTimeBasedDecoration(
              DateTime.now(),
            );

      return Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
          decoration: errorDecoration,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage.isNotEmpty
                    ? _errorMessage
                    : 'Loading weather data...',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _fetchWeatherData,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Get the decoration for smooth transitions
    final decoration = BackgroundColors.getTimeBasedDecoration(
      _weatherData?.localTime ?? DateTime.now(),
      sunrise: _weatherData?.sunrise,
      sunset: _weatherData?.sunset,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: widget.showHeader ? decoration : const BoxDecoration(color: Colors.transparent),
          ),
          // Weather animations layer
          if (_weatherData != null && _isCloudyCondition())
            CloudyAnimation(
              localTime: _weatherData!.localTime,
              sunrise: _weatherData!.sunrise,
              sunset: _weatherData!.sunset,
              condition: _weatherData!.condition,
            ),
          if (_weatherData != null && _isClearNight())
            ClearNightAnimation(
              localTime: _weatherData!.localTime ?? DateTime.now(),
              sunset: _weatherData!.sunset,
            ),
          // Content layer
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _fetchWeatherData,
              backgroundColor: Colors.white,
              color: const Color(0xFF2674FF),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 70),
                    const SizedBox(height: 50),

                    // City name with smooth fade effect
                    AnimatedOpacity(
                      duration: Duration.zero,
                      opacity: opacity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          _weatherData?.cityName ?? 'Unknown',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),

                    // Location indicator dots
                    AnimatedOpacity(
                      duration: Duration.zero,
                      opacity: opacity,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 24.0, top: 8.0),
                        child: Row(
                          children: List.generate(widget.totalPages, (index) {
                            return Padding(
                              padding: EdgeInsets.only(right: index < widget.totalPages - 1 ? 6.0 : 0.0),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: widget.currentPageIndex == index ? Colors.white : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: widget.currentPageIndex == index
                                      ? null
                                      : Border.all(color: Colors.white, width: 1.5),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Main temperature with smooth fade effect and blend mode
                    AnimatedOpacity(
                      duration: Duration.zero,
                      opacity: opacity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withOpacity(0.9),
                                Colors.white.withOpacity(0.7),
                              ],
                            ).createShader(bounds);
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_weatherData?.temperature.round() ?? 0}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 120,
                                  fontWeight: FontWeight.bold,
                                  height: 0.9,
                                ),
                              ),
                              const Text(
                                '°',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 70,
                                  fontWeight: FontWeight.bold,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Weather description with smooth fade effect
                    AnimatedOpacity(
                      duration: Duration.zero,
                      opacity: opacity,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 8.0),
                        child: Text(
                          '${_weatherData?.condition ?? 'Unknown'}  ${_weatherData?.maxTemp.round() ?? 0}° ${_weatherData?.minTemp.round() ?? 0}°',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 80),

                    // Hourly forecast widget
                    HourlyForecastWidget(
                      forecasts: _weatherData?.hourlyForecast ?? [],
                      sunrise: _weatherData?.sunrise ?? '06:00 AM',
                      sunset: _weatherData?.sunset ?? '06:00 PM',
                      localTime: _weatherData?.localTime,
                    ),

                    // 4-day forecast widget
                    DailyForecastWidget(
                      forecasts: _weatherData?.dailyForecast ?? [],
                      localTime: _weatherData?.localTime,
                      sunrise: _weatherData?.sunrise,
                      sunset: _weatherData?.sunset,
                    ),

                    // Weather details grid
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          // Row 1: UV and Humidity
                          Row(
                            children: [
                              Expanded(
                                child: WeatherDetailCard(
                                  title: 'UV',
                                  value: WeatherHelpers.getUVIndexLabel(_weatherData?.uvIndex ?? 0),
                                  gauge: WeatherGauges.buildUVGauge(_weatherData?.uvIndex ?? 0),
                                  localTime: _weatherData?.localTime,
                                  sunrise: _weatherData?.sunrise,
                                  sunset: _weatherData?.sunset,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: WeatherDetailCard(
                                  title: 'Humidity',
                                  value: '${_weatherData?.humidity ?? 0}%',
                                  gauge: WeatherGauges.buildHumidityGauge(_weatherData?.humidity ?? 0),
                                  localTime: _weatherData?.localTime,
                                  sunrise: _weatherData?.sunrise,
                                  sunset: _weatherData?.sunset,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Row 2: Real Feel and Wind
                          Row(
                            children: [
                              Expanded(
                                child: WeatherDetailCard(
                                  title: 'Real feel',
                                  value: '${_weatherData?.feelsLike.round() ?? 0}°',
                                  gauge: WeatherGauges.buildRealFeelGauge(_weatherData?.feelsLike.round() ?? 0),
                                  localTime: _weatherData?.localTime,
                                  sunrise: _weatherData?.sunrise,
                                  sunset: _weatherData?.sunset,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: WindCard(
                                  windSpeed: _weatherData?.windSpeed ?? 0,
                                  windDirection: _weatherData?.windDirection ?? 'N',
                                  localTime: _weatherData?.localTime,
                                  sunrise: _weatherData?.sunrise,
                                  sunset: _weatherData?.sunset,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Row 3: Sun and Pressure
                          Row(
                            children: [
                              Expanded(
                                child: SunriseCard(
                                  sunrise: _weatherData?.sunrise ?? '06:00 AM',
                                  sunset: _weatherData?.sunset ?? '06:00 PM',
                                  localTime: _weatherData?.localTime,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: WeatherDetailCard(
                                  title: 'Pressure',
                                  value: '${_weatherData?.pressure ?? 0} mb',
                                  gauge: WeatherGauges.buildPressureGauge(_weatherData?.pressure ?? 0),
                                  localTime: _weatherData?.localTime,
                                  sunrise: _weatherData?.sunrise,
                                  sunset: _weatherData?.sunset,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // AQI Banner
                          if (_weatherData?.aqi != null)
                            AQIBanner(
                              aqi: _weatherData!.aqi!,
                              category: _weatherData!.aqiCategory ?? 'Unknown',
                              localTime: _weatherData?.localTime,
                              sunrise: _weatherData?.sunrise,
                              sunset: _weatherData?.sunset,
                              pm10: _weatherData?.pm10,
                              pm25: _weatherData?.pm25,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            ),
          // Fixed header with icons and animated location
          if (widget.showHeader)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Animated location name and dots that appear on scroll
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: 1.0 - opacity, // Inverse of main content opacity
                      child: AnimatedSlide(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        offset: opacity > 0.5 ? const Offset(-0.3, 0) : Offset.zero,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: BackgroundColors.getWidgetBackgroundColor(_weatherData?.localTime, 0.2, sunrise: _weatherData?.sunrise, sunset: _weatherData?.sunset),
                                borderRadius: BorderRadius.circular(50),
                                border: Border.all(
                                  color: BackgroundColors.getWidgetBorderColor(_weatherData?.localTime, 0.2, sunrise: _weatherData?.sunrise, sunset: _weatherData?.sunset),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _weatherData?.cityName ?? 'Unknown',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Dots indicator
                                  Row(
                                    children: List.generate(widget.totalPages, (index) {
                                      return Padding(
                                        padding: EdgeInsets.only(right: index < widget.totalPages - 1 ? 5.0 : 0.0),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: widget.currentPageIndex == index ? Colors.white : Colors.transparent,
                                            shape: BoxShape.circle,
                                            border: widget.currentPageIndex == index
                                                ? null
                                                : Border.all(color: Colors.white, width: 1.5),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Right side - Action buttons
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: BackgroundColors.getWidgetBackgroundColor(_weatherData?.localTime, 0.2, sunrise: _weatherData?.sunrise, sunset: _weatherData?.sunset),
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: BackgroundColors.getWidgetBorderColor(_weatherData?.localTime, 0.2, sunrise: _weatherData?.sunrise, sunset: _weatherData?.sunset),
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

                                  // Refresh locations after returning from location management
                                  if (widget.onLocationsUpdated != null) {
                                    widget.onLocationsUpdated!();
                                  }

                                  // Navigate to selected location if one was chosen
                                  if (selectedLocation != null && widget.onLocationSelected != null) {
                                    widget.onLocationSelected!(selectedLocation);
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
                                    value: 'coming_soon',
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline, size: 20, color: Colors.grey),
                                        SizedBox(width: 12),
                                        Text('Coming Soon'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'developer',
                                    child: Row(
                                      children: [
                                        Icon(Icons.developer_mode, size: 20, color: Color(0xFF2674FF)),
                                        SizedBox(width: 12),
                                        Text('Developer'),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (String value) {
                                  if (value == 'coming_soon') {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('This feature is coming soon!'),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(10)),
                                        ),
                                      ),
                                    );
                                  } else if (value == 'developer') {
                                    showDialog<bool>(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return const DeveloperSettingsDialog();
                                      },
                                    ).then((shouldRefresh) {
                                      if (shouldRefresh == true) {
                                        _fetchWeatherData();
                                      }
                                    });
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
          ),
        ],
      ),
    );
  }
}
