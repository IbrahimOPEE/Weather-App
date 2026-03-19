import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../models/weather_data.dart';
import '../utils/weather_icons.dart';
import '../utils/weather_helpers.dart';
import '../utils/background_colors.dart';

class HourlyForecastWidget extends StatelessWidget {
  final List<HourlyForecast> forecasts;
  final String sunrise;
  final String sunset;
  final DateTime? localTime;

  const HourlyForecastWidget({
    super.key,
    required this.forecasts,
    required this.sunrise,
    required this.sunset,
    this.localTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BackgroundColors.getWidgetBackgroundColor(localTime, 0.2, sunrise: sunrise, sunset: sunset),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading with clock icon
          Row(
            children: [
              Icon(
                FluentIcons.clock_24_filled,
                color: Colors.white.withOpacity(0.9),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Hourly Forecast',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Divider line
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 16),
          // Hourly forecast row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _buildHourlyForecastWithSunrise(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildHourlyForecastWithSunrise() {
    List<Widget> widgets = [];
    final sunriseHour = WeatherHelpers.parseSunriseHour(sunrise);
    final sunsetHour = WeatherHelpers.parseSunriseHour(sunset);
    final sunriseMinute = WeatherHelpers.parseMinute(sunrise);
    final sunsetMinute = WeatherHelpers.parseMinute(sunset);
    bool sunriseAdded = false;
    bool sunsetAdded = false;

    for (var forecast in forecasts) {
      final forecastHour = int.parse(forecast.time.split(':')[0]);

      // Add forecast hour first
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: _buildHourlyForecast(
            forecast.time,
            WeatherIcons.getWeatherIcon(forecast.conditionCode, forecast.isDay),
            '${forecast.temperature.round()}°',
            WeatherIcons.getIconColor(forecast.conditionCode, forecast.isDay),
          ),
        ),
      );

      // Add sunrise marker after the hour it occurs in (e.g., 6:36 shows after 6:00)
      if (!sunriseAdded && forecastHour == sunriseHour) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _buildSunriseIndicator(sunrise),
          ),
        );
        sunriseAdded = true;
      }

      // Add sunset marker after the hour it occurs in (e.g., 18:36 shows after 18:00)
      if (!sunsetAdded && forecastHour == sunsetHour) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _buildSunsetIndicator(sunset),
          ),
        );
        sunsetAdded = true;
      }
    }

    return widgets;
  }

  Widget _buildHourlyForecast(String time, IconData icon, String temp, Color iconColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        Icon(
          icon,
          color: iconColor,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          temp,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSunriseIndicator(String sunriseTime) {
    // Extract just the time without AM/PM for display
    final timeOnly = sunriseTime.split(' ')[0];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeOnly,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        Icon(
          FluentIcons.weather_sunny_low_24_filled,
          color: Colors.orange,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          'Sunrise',
          style: TextStyle(
            color: Colors.orange.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSunsetIndicator(String sunsetTime) {
    // Extract just the time without AM/PM for display
    final timeOnly = sunsetTime.split(' ')[0];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeOnly,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        Icon(
          FluentIcons.weather_haze_24_filled,
          color: Colors.deepOrange,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          'Sunset',
          style: TextStyle(
            color: Colors.deepOrange.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
