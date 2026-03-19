import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../models/weather_data.dart';
import '../utils/weather_icons.dart';
import '../utils/weather_helpers.dart';
import '../utils/background_colors.dart';

class DailyForecastWidget extends StatelessWidget {
  final List<DailyForecast> forecasts;
  final DateTime? localTime;
  final String? sunrise;
  final String? sunset;

  const DailyForecastWidget({
    super.key,
    required this.forecasts,
    this.localTime,
    this.sunrise,
    this.sunset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BackgroundColors.getWidgetBackgroundColor(localTime, 0.2, sunrise: sunrise, sunset: sunset),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading with calendar icon
          Row(
            children: [
              Icon(
                FluentIcons.calendar_24_filled,
                color: Colors.white.withOpacity(0.9),
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '3-Day Forecast',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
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
          // Daily forecast rows
          ...forecasts.map((forecast) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildDailyForecast(
                forecast.dayName,
                WeatherIcons.getWeatherIcon(forecast.conditionCode),
                '${forecast.minTemp.round()}°',
                '${forecast.maxTemp.round()}°',
                forecast.chanceOfRain,
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDailyForecast(String day, IconData icon, String lowTemp, String highTemp, double progress) {
    return Row(
      children: [
        // Day name
        SizedBox(
          width: 50,
          child: Text(
            day,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Weather icon
        Icon(
          icon,
          color: Colors.amber,
          size: 24,
        ),
        const SizedBox(width: 16),
        // Low temp
        Text(
          lowTemp,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        // Temperature bar
        Expanded(
          child: Stack(
            children: [
              // Background bar
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Progress bar
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.amber.withOpacity(0.9),
                        Colors.orange.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // High temp
        Text(
          highTemp,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
