import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../utils/weather_painters.dart';
import '../utils/background_colors.dart';

class SunriseCard extends StatelessWidget {
  final String sunrise;
  final String sunset;
  final DateTime? localTime;

  const SunriseCard({
    super.key,
    required this.sunrise,
    required this.sunset,
    this.localTime,
  });

  @override
  Widget build(BuildContext context) {
    // Parse times and determine if it's after sunset
    // Use localTime from the selected location, not device time
    final now = localTime ?? DateTime.now();
    final sunriseTime = _parseTime(sunrise, now);
    final sunsetTime = _parseTime(sunset, now);

    // Check if current time is after sunset or before sunrise
    final isAfterSunset = now.isAfter(sunsetTime) || now.isBefore(sunriseTime);

    // Determine if it's day or night and calculate position
    bool isDaytime = now.isAfter(sunriseTime) && now.isBefore(sunsetTime);
    double position;

    if (isDaytime) {
      // Day time - calculate sun position between sunrise and sunset
      final totalDayMinutes = sunsetTime.difference(sunriseTime).inMinutes;
      final elapsedMinutes = now.difference(sunriseTime).inMinutes;
      position = (elapsedMinutes / totalDayMinutes).clamp(0.0, 1.0);
    } else {
      // Night time - calculate moon position
      // From sunset to next sunrise
      DateTime nextSunrise = sunriseTime;
      if (now.isAfter(sunsetTime)) {
        // After sunset today, next sunrise is tomorrow
        nextSunrise = sunriseTime.add(const Duration(days: 1));
      }

      final totalNightMinutes = nextSunrise.difference(sunsetTime).inMinutes;
      final elapsedNightMinutes = now.difference(sunsetTime).inMinutes;
      position = (elapsedNightMinutes / totalNightMinutes).clamp(0.0, 1.0);
    }

    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BackgroundColors.getWidgetBackgroundColor(localTime, 0.2, sunrise: sunrise, sunset: sunset),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                FluentIcons.weather_sunny_24_filled,
                color: Colors.amber.withOpacity(0.9),
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Sun',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 80,
            child: CustomPaint(
              painter: SunPathPainter(position, isDaytime),
              child: Container(),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAfterSunset ? sunset : sunrise,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                isAfterSunset ? sunrise : sunset,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  DateTime _parseTime(String timeStr, DateTime date) {
    // Parse time like "06:35 AM" or "6:35 AM"
    try {
      final parts = timeStr.trim().split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final isPM = parts.length > 1 && parts[1].toUpperCase() == 'PM';

      if (isPM && hour != 12) hour += 12;
      if (!isPM && hour == 12) hour = 0;

      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      // Fallback to default times
      return DateTime(date.year, date.month, date.day, 6, 0);
    }
  }
}
