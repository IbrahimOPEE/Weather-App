import 'package:flutter/material.dart';

class BackgroundColors {
  // Define gradient colors for each hour of the day
  static List<Color> getGradientColors(int hour) {
    switch (hour) {
      case 0:
      case 1:
      case 2:
      case 3:
        return [const Color(0xFF040612), const Color(0xFF0D0F1E)];

      case 4:
        return [const Color(0xFF0F1428), const Color(0xFF1C2540)];

      case 5:
        return [const Color(0xFF1A1C35), const Color(0xFF3B2F4A)];

      case 6:
        return [const Color(0xFF3A3F78), const Color(0xFFE89C57)];

      case 7:
        return [const Color(0xFF6789B5), const Color(0xFFD79A58)];

      case 8:
        return [const Color(0xFF3B6FE8), const Color(0xFFC5DCF4)];

      case 9:
      case 10:
      case 11:
      case 12:
      case 13:
      case 14:
      case 15:
      case 16:
        return [const Color(0xFF2674FF), const Color(0xFFB9DAF2)];

      case 17:
        return [const Color(0xFF4F8FEA), const Color(0xFFC7D8F5)];

      case 18:
        return [const Color(0xFF3A75D1), const Color(0xFFB8C8E6)];

      case 19:
        // This hour has 3 colors, we'll use a more complex gradient
        return [const Color(0xFF0D061F), const Color(0xFF3A2F5C), const Color(0xFFB87F5A)];

      case 20:
        return [const Color(0xFF000010), const Color(0xFF0A1A3D)];

      case 21:
        return [const Color(0xFF00000D), const Color(0xFF06132A)];

      case 22:
      case 23:
        return [const Color(0xFF01010A), const Color(0xFF000014)];

      default:
        return [const Color(0xFF2674FF), const Color(0xFFB9DAF2)];
    }
  }

  // Get gradient decoration based on current time and optional sunrise/sunset
  static BoxDecoration getTimeBasedDecoration(DateTime? localTime, {String? sunrise, String? sunset}) {
    final now = localTime ?? DateTime.now();
    final hour = now.hour;
    
    // If sunrise/sunset are provided, use sun-based gradient selection
    if (sunrise != null && sunset != null) {
      try {
        final sunriseHour = _parseSunriseHour(sunrise);
        final sunsetHour = _parseSunriseHour(sunset);
        final sunriseMinute = _parseMinute(sunrise);
        final sunsetMinute = _parseMinute(sunset);
        
        final currentMinutes = hour * 60 + now.minute;
        final sunriseMinutes = sunriseHour * 60 + sunriseMinute;
        final sunsetMinutes = sunsetHour * 60 + sunsetMinute;
        
        print('BackgroundColors: Using time $now (hour: $hour)');
        print('Sunrise: $sunrise ($sunriseHour:$sunriseMinute), Sunset: $sunset ($sunsetHour:$sunsetMinute)');
        print('Current: ${hour}:${now.minute} ($currentMinutes min), Sunrise: $sunriseMinutes min, Sunset: $sunsetMinutes min');
        
        // Before sunrise - night
        if (currentMinutes < sunriseMinutes - 60) {
          print('Before sunrise - using night gradient (hour 0)');
          final colors = getGradientColors(0);
          return _buildGradient(colors, 0);
        }
        // 1 hour before sunrise - pre-dawn
        else if (currentMinutes < sunriseMinutes) {
          print('Pre-dawn - using early morning gradient (hour 5)');
          final colors = getGradientColors(5);
          return _buildGradient(colors, 5);
        }
        // Sunrise hour
        else if (currentMinutes < sunriseMinutes + 60) {
          print('Sunrise period - using sunrise gradient (hour 6)');
          final colors = getGradientColors(6);
          return _buildGradient(colors, 6);
        }
        // 1 hour after sunrise
        else if (currentMinutes < sunriseMinutes + 120) {
          print('Morning - using morning gradient (hour 7)');
          final colors = getGradientColors(7);
          return _buildGradient(colors, 7);
        }
        // Daytime (until 2 hours before sunset)
        else if (currentMinutes < sunsetMinutes - 120) {
          print('Daytime - using day gradient (hour 12)');
          final colors = getGradientColors(12);
          return _buildGradient(colors, 12);
        }
        // 2 hours before sunset - late afternoon
        else if (currentMinutes < sunsetMinutes - 60) {
          print('Late afternoon - using afternoon gradient (hour 17)');
          final colors = getGradientColors(17);
          return _buildGradient(colors, 17);
        }
        // 1 hour before sunset - golden hour
        else if (currentMinutes < sunsetMinutes) {
          print('Golden hour - using pre-sunset gradient (hour 18)');
          final colors = getGradientColors(18);
          return _buildGradient(colors, 18);
        }
        // Sunset period (1 hour after sunset)
        else if (currentMinutes < sunsetMinutes + 60) {
          print('Sunset - using sunset gradient (hour 19)');
          final colors = getGradientColors(19);
          return _buildGradient(colors, 19);
        }
        // Early night
        else if (currentMinutes < sunsetMinutes + 120) {
          print('Early night - using dusk gradient (hour 20)');
          final colors = getGradientColors(20);
          return _buildGradient(colors, 20);
        }
        // Night
        else {
          print('Night - using night gradient (hour 22)');
          final colors = getGradientColors(22);
          return _buildGradient(colors, 22);
        }
      } catch (e) {
        print('Error parsing sunrise/sunset times: $e, falling back to hour-based');
        // Fall through to hour-based logic
      }
    }
    
    // Fallback to hour-based gradient
    print('BackgroundColors: Using time $now (hour: $hour)');
    final colors = getGradientColors(hour);
    print('BackgroundColors: Selected colors for hour $hour: ${colors.map((c) => c.value.toRadixString(16)).join(", ")}');
    return _buildGradient(colors, hour);
  }
  
  static BoxDecoration _buildGradient(List<Color> colors, int hour) {
    print('BackgroundColors: Selected colors for hour $hour: ${colors.map((c) => c.value.toRadixString(16)).join(", ")}');
    
    // Special case for 19:00 with 3 colors
    if (hour == 19 || colors.length == 3) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
          stops: const [0.0, 0.5, 1.0],
        ),
      );
    }

    // Standard 2-color gradient
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ),
    );
  }
  
  static int _parseSunriseHour(String time) {
    final parts = time.split(' ');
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

  static int _parseMinute(String time) {
    final parts = time.split(' ');
    final timeParts = parts[0].split(':');
    return int.parse(timeParts[1]);
  }

  // Get local time from timezone offset (in seconds)
  static DateTime getLocalTimeFromOffset(int timezoneOffsetSeconds) {
    final utcNow = DateTime.now().toUtc();
    return utcNow.add(Duration(seconds: timezoneOffsetSeconds));
  }

  // Parse timezone offset from location data if available
  static DateTime? parseLocalTime(Map<String, dynamic>? locationData) {
    if (locationData == null) return null;

    // WeatherAPI returns localtime as a string in format "2024-01-15 14:30"
    if (locationData.containsKey('localtime')) {
      try {
        final localtimeStr = locationData['localtime'] as String;
        return DateTime.parse(localtimeStr);
      } catch (e) {
        print('Error parsing localtime: $e');
      }
    }

    // Fallback: use timezone offset if available (tz_id)
    if (locationData.containsKey('tz_id')) {
      // This would require more complex timezone handling
      // For now, we'll just return null and use device time
      return null;
    }

    return null;
  }

  // Determine if it's after sunset (nighttime)
  // Uses actual sunrise/sunset times if provided, otherwise falls back to hour-based logic
  static bool isNighttime(DateTime? localTime, {String? sunrise, String? sunset}) {
    final now = localTime ?? DateTime.now();
    final hour = now.hour;
    
    // If sunrise/sunset are provided, use them for accurate determination
    if (sunrise != null && sunset != null) {
      try {
        final sunriseHour = _parseSunriseHour(sunrise);
        final sunsetHour = _parseSunriseHour(sunset);
        final sunriseMinute = _parseMinute(sunrise);
        final sunsetMinute = _parseMinute(sunset);
        
        final currentMinutes = hour * 60 + now.minute;
        final sunriseMinutes = sunriseHour * 60 + sunriseMinute;
        final sunsetMinutes = sunsetHour * 60 + sunsetMinute;
        
        // It's nighttime if before sunrise or after sunset
        return currentMinutes < sunriseMinutes || currentMinutes >= sunsetMinutes;
      } catch (e) {
        print('Error determining nighttime from sunrise/sunset: $e');
        // Fall through to hour-based logic
      }
    }
    
    // Fallback: Nighttime is from 6 PM (18:00) to 5 AM (05:59)
    return hour >= 18 || hour < 6;
  }

  // Get widget background color based on time (for semi-transparent containers)
  // During day: black with opacity
  // During night: white with opacity
  static Color getWidgetBackgroundColor(DateTime? localTime, double opacity, {String? sunrise, String? sunset}) {
    if (isNighttime(localTime, sunrise: sunrise, sunset: sunset)) {
      return Colors.white.withOpacity(opacity);
    } else {
      return Colors.black.withOpacity(opacity);
    }
  }

  // Get widget border color based on time
  static Color getWidgetBorderColor(DateTime? localTime, double opacity, {String? sunrise, String? sunset}) {
    if (isNighttime(localTime, sunrise: sunrise, sunset: sunset)) {
      return Colors.white.withOpacity(opacity);
    } else {
      return Colors.white.withOpacity(opacity);
    }
  }
}
