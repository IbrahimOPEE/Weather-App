class WeatherData {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String condition;
  final String conditionIcon;
  final int humidity;
  final double windSpeed;
  final String windDirection;
  final int uvIndex;
  final int pressure;
  final String sunrise;
  final String sunset;
  final double maxTemp;
  final double minTemp;
  final int? aqi;
  final String? aqiCategory;
  final double? pm10;
  final double? pm25;
  final List<HourlyForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;
  final DateTime? localTime;

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.conditionIcon,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.uvIndex,
    required this.pressure,
    required this.sunrise,
    required this.sunset,
    required this.maxTemp,
    required this.minTemp,
    this.aqi,
    this.aqiCategory,
    this.pm10,
    this.pm25,
    required this.hourlyForecast,
    required this.dailyForecast,
    this.localTime,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    final current = json['current'];
    final forecast = json['forecast'];

    // Debug: Print the entire location object
    print('=== LOCATION DATA DEBUG ===');
    print('Location JSON: $location');
    
    // Parse local time first so we can use it for hourly forecast
    DateTime? localTime;
    if (location != null && location['localtime'] != null) {
      try {
        final localtimeStr = location['localtime'] as String;
        print('Raw localtime string from API: "$localtimeStr"');
        
        // Weather API returns format "2024-01-15 14:30"
        // Parse as local time (no timezone conversion)
        final parts = localtimeStr.split(' ');
        final dateParts = parts[0].split('-');
        final timeParts = parts[1].split(':');
        
        localTime = DateTime(
          int.parse(dateParts[0]), // year
          int.parse(dateParts[1]), // month
          int.parse(dateParts[2]), // day
          int.parse(timeParts[0]), // hour
          int.parse(timeParts[1]), // minute
        );
        print('Parsed localtime: Year=${localTime.year}, Month=${localTime.month}, Day=${localTime.day}, Hour=${localTime.hour}, Minute=${localTime.minute}');
        print('Using gradient for hour: ${localTime.hour}');
      } catch (e) {
        print('Error parsing localtime: $e, using current time');
        localTime = DateTime.now();
      }
    } else {
      print('No localtime in location data, using current time');
      localTime = DateTime.now();
    }

    // Parse hourly forecast using location's local time
    List<HourlyForecast> hourlyList = [];
    if (forecast != null && forecast['forecastday'] != null && forecast['forecastday'].isNotEmpty) {
      final todayHours = forecast['forecastday'][0]['hour'] as List;
      final now = localTime ?? DateTime.now();

      // Get next 12 hours starting from current hour
      for (var hour in todayHours) {
        final hourTime = DateTime.parse(hour['time']);
        if (hourTime.isAfter(now) && hourlyList.length < 12) {
          hourlyList.add(HourlyForecast.fromJson(hour));
        }
      }

      // If we need more hours, get from tomorrow
      if (hourlyList.length < 12 && forecast['forecastday'].length > 1) {
        final tomorrowHours = forecast['forecastday'][1]['hour'] as List;
        for (var hour in tomorrowHours) {
          if (hourlyList.length < 12) {
            hourlyList.add(HourlyForecast.fromJson(hour));
          }
        }
      }
    }

    // Parse daily forecast
    List<DailyForecast> dailyList = [];
    if (forecast != null && forecast['forecastday'] != null) {
      final forecastDays = forecast['forecastday'] as List;
      for (var day in forecastDays) {
        dailyList.add(DailyForecast.fromJson(day));
      }
    }

    return WeatherData(
      cityName: location['name'] ?? 'Unknown',
      temperature: (current['temp_c'] as num).toDouble(),
      feelsLike: (current['feelslike_c'] as num).toDouble(),
      condition: current['condition']['text'] ?? 'Unknown',
      conditionIcon: current['condition']['icon'] ?? '',
      humidity: current['humidity'] ?? 0,
      windSpeed: (current['wind_kph'] as num).toDouble(),
      windDirection: current['wind_dir'] ?? 'N',
      uvIndex: (current['uv'] as num).toInt(),
      pressure: (current['pressure_mb'] as num).toInt(),
      sunrise: forecast != null && forecast['forecastday'] != null && forecast['forecastday'].isNotEmpty
          ? forecast['forecastday'][0]['astro']['sunrise'] ?? '06:00 AM'
          : '06:00 AM',
      sunset: forecast != null && forecast['forecastday'] != null && forecast['forecastday'].isNotEmpty
          ? forecast['forecastday'][0]['astro']['sunset'] ?? '06:00 PM'
          : '06:00 PM',
      aqi: current['air_quality'] != null ? (current['air_quality']['us-epa-index'] as num?)?.toInt() : null,
      aqiCategory: current['air_quality'] != null ? _getAQICategory(current['air_quality']['us-epa-index'] as num?) : null,
      pm10: current['air_quality'] != null ? (current['air_quality']['pm10'] as num?)?.toDouble() : null,
      pm25: current['air_quality'] != null ? (current['air_quality']['pm2_5'] as num?)?.toDouble() : null,
      maxTemp: forecast != null && forecast['forecastday'] != null && forecast['forecastday'].isNotEmpty
          ? (forecast['forecastday'][0]['day']['maxtemp_c'] as num).toDouble()
          : (current['temp_c'] as num).toDouble(),
      minTemp: forecast != null && forecast['forecastday'] != null && forecast['forecastday'].isNotEmpty
          ? (forecast['forecastday'][0]['day']['mintemp_c'] as num).toDouble()
          : (current['temp_c'] as num).toDouble(),
      hourlyForecast: hourlyList,
      dailyForecast: dailyList,
      localTime: localTime,
    );
  }

  static String? _getAQICategory(num? aqiIndex) {
    if (aqiIndex == null) return null;
    if (aqiIndex == 1) return 'Good';
    if (aqiIndex == 2) return 'Moderate';
    if (aqiIndex == 3) return 'Unhealthy for Sensitive';
    if (aqiIndex == 4) return 'Unhealthy';
    if (aqiIndex == 5) return 'Very Unhealthy';
    if (aqiIndex == 6) return 'Hazardous';
    return 'Unknown';
  }
}

class HourlyForecast {
  final String time;
  final double temperature;
  final String condition;
  final String conditionIcon;
  final int conditionCode;
  final bool isDay;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.conditionIcon,
    required this.conditionCode,
    required this.isDay,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    final timeStr = json['time'] as String;
    final dateTime = DateTime.parse(timeStr);
    final hour = dateTime.hour;
    final formattedTime = '${hour.toString().padLeft(2, '0')}:00';

    return HourlyForecast(
      time: formattedTime,
      temperature: (json['temp_c'] as num).toDouble(),
      condition: json['condition']['text'] ?? 'Unknown',
      conditionIcon: json['condition']['icon'] ?? '',
      conditionCode: json['condition']['code'] ?? 1000,
      isDay: json['is_day'] == 1,
    );
  }
}

class DailyForecast {
  final String date;
  final String dayName;
  final double maxTemp;
  final double minTemp;
  final String condition;
  final String conditionIcon;
  final int conditionCode;
  final double chanceOfRain;

  DailyForecast({
    required this.date,
    required this.dayName,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.conditionIcon,
    required this.conditionCode,
    required this.chanceOfRain,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    final dateStr = json['date'] as String;
    final dateTime = DateTime.parse(dateStr);
    final now = DateTime.now();

    String dayName;
    if (dateTime.day == now.day && dateTime.month == now.month) {
      dayName = 'Today';
    } else {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      dayName = days[dateTime.weekday - 1];
    }

    final day = json['day'];
    return DailyForecast(
      date: dateStr,
      dayName: dayName,
      maxTemp: (day['maxtemp_c'] as num).toDouble(),
      minTemp: (day['mintemp_c'] as num).toDouble(),
      condition: day['condition']['text'] ?? 'Unknown',
      conditionIcon: day['condition']['icon'] ?? '',
      conditionCode: day['condition']['code'] ?? 1000,
      chanceOfRain: (day['daily_chance_of_rain'] as num).toDouble() / 100,
    );
  }
}
