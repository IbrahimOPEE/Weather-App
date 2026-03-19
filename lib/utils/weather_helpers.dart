import 'package:flutter/material.dart';

class WeatherHelpers {
  static String getUVIndexLabel(int uv) {
    if (uv <= 2) return 'Low';
    if (uv <= 5) return 'Moderate';
    if (uv <= 7) return 'High';
    if (uv <= 10) return 'Very High';
    return 'Extreme';
  }

  static String getWindDirectionName(String dir) {
    const directions = {
      'N': 'North',
      'NNE': 'North-Northeast',
      'NE': 'Northeast',
      'ENE': 'East-Northeast',
      'E': 'East',
      'ESE': 'East-Southeast',
      'SE': 'Southeast',
      'SSE': 'South-Southeast',
      'S': 'South',
      'SSW': 'South-Southwest',
      'SW': 'Southwest',
      'WSW': 'West-Southwest',
      'W': 'West',
      'WNW': 'West-Northwest',
      'NW': 'Northwest',
      'NNW': 'North-Northwest',
    };
    return directions[dir] ?? dir;
  }

  static Color getAQIColor(int aqi) {
    if (aqi == 1) return Colors.green;
    if (aqi == 2) return Colors.yellow;
    if (aqi == 3) return Colors.orange;
    if (aqi == 4) return Colors.red;
    if (aqi == 5) return Colors.purple;
    if (aqi == 6) return Colors.brown;
    return Colors.grey;
  }

  static int parseSunriseHour(String sunrise) {
    // Parse time like "06:30 AM" to hour in 24-hour format
    final parts = sunrise.split(' ');
    final timeParts = parts[0].split(':');
    int hour = int.parse(timeParts[0]);
    final isPM = parts.length > 1 && parts[1].toUpperCase() == 'PM';

    if (isPM && hour != 12) {
      hour += 12;
    } else if (!isPM && hour == 12) {
      hour = 0;
    }

    return hour;
  }

  static int parseMinute(String time) {
    // Parse time like "06:30 AM" to minute
    final parts = time.split(' ');
    final timeParts = parts[0].split(':');
    return int.parse(timeParts[1]);
  }

  static double calculateSunPosition(String sunrise, String sunset) {
    final now = DateTime.now();
    final sunriseHour = parseSunriseHour(sunrise);
    final sunriseMinute = parseMinute(sunrise);
    final sunsetHour = parseSunriseHour(sunset);
    final sunsetMinute = parseMinute(sunset);

    final sunriseDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      sunriseHour,
      sunriseMinute,
    );

    final sunsetDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      sunsetHour,
      sunsetMinute,
    );

    // Check if it's nighttime
    if (now.isBefore(sunriseDateTime) || now.isAfter(sunsetDateTime)) {
      return now.isBefore(sunriseDateTime) ? 0.0 : 1.0;
    }

    // Calculate position during daytime
    final totalDaylightMinutes = sunsetDateTime.difference(sunriseDateTime).inMinutes;
    final minutesSinceSunrise = now.difference(sunriseDateTime).inMinutes;

    return (minutesSinceSunrise / totalDaylightMinutes).clamp(0.0, 1.0);
  }

  static bool isDaytime(String sunrise, String sunset) {
    final now = DateTime.now();
    final sunriseHour = parseSunriseHour(sunrise);
    final sunriseMinute = parseMinute(sunrise);
    final sunsetHour = parseSunriseHour(sunset);
    final sunsetMinute = parseMinute(sunset);

    final sunriseDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      sunriseHour,
      sunriseMinute,
    );

    final sunsetDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      sunsetHour,
      sunsetMinute,
    );

    return now.isAfter(sunriseDateTime) && now.isBefore(sunsetDateTime);
  }
}
