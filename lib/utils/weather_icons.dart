import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

class WeatherIcons {
  static IconData getWeatherIcon(int code, [bool isDay = true]) {
    // WeatherAPI.com condition codes
    if (code == 1000) {
      // Clear - use sun for day, moon for night
      return isDay ? FluentIcons.weather_sunny_24_filled : FluentIcons.weather_moon_24_filled;
    }
    if (code >= 1003 && code <= 1009) return FluentIcons.weather_cloudy_24_filled; // Cloudy
    if (code >= 1063 && code <= 1072 || code >= 1150 && code <= 1201) {
      return FluentIcons.weather_rain_24_filled; // Rain
    }
    if (code >= 1210 && code <= 1225 || code >= 1255 && code <= 1264) {
      return FluentIcons.weather_snow_24_filled; // Snow
    }
    if (code >= 1273 && code <= 1282) {
      return FluentIcons.weather_thunderstorm_24_filled; // Thunderstorm
    }
    return FluentIcons.weather_cloudy_24_filled; // Default
  }

  static Color getIconColor(int code, [bool isDay = true]) {
    if (code == 1000) {
      // Clear - amber for day, light blue for night
      return isDay ? Colors.amber : Colors.lightBlue.shade200;
    }
    if (code >= 1003 && code <= 1009) return Colors.grey.shade300; // Cloudy
    if (code >= 1063 && code <= 1201) return Colors.blue.shade300; // Rain
    if (code >= 1210 && code <= 1264) return Colors.lightBlue.shade200; // Snow
    if (code >= 1273 && code <= 1282) return Colors.deepPurple.shade300; // Thunderstorm
    return Colors.grey.shade300; // Default
  }
}
