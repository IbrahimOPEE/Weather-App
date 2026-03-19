class DeveloperSettingsService {
  static final DeveloperSettingsService _instance = DeveloperSettingsService._internal();

  factory DeveloperSettingsService() {
    return _instance;
  }

  DeveloperSettingsService._internal();

  bool _isEnabled = false;
  String? _mockCityName;
  double? _mockTemperature;
  int? _mockHumidity;
  double? _mockWindSpeed;
  String? _mockWeatherCondition;
  DateTime? _mockTime;

  bool get isEnabled => _isEnabled;
  String? get mockCityName => _mockCityName;
  double? get mockTemperature => _mockTemperature;
  int? get mockHumidity => _mockHumidity;
  double? get mockWindSpeed => _mockWindSpeed;
  String? get mockWeatherCondition => _mockWeatherCondition;
  DateTime? get mockTime => _mockTime;

  void enableDeveloperMode({
    String? cityName,
    double? temperature,
    int? humidity,
    double? windSpeed,
    String? weatherCondition,
    DateTime? time,
  }) {
    _isEnabled = true;
    _mockCityName = cityName;
    _mockTemperature = temperature;
    _mockHumidity = humidity;
    _mockWindSpeed = windSpeed;
    _mockWeatherCondition = weatherCondition;
    _mockTime = time;
  }

  void disableDeveloperMode() {
    _isEnabled = false;
    _mockCityName = null;
    _mockTemperature = null;
    _mockHumidity = null;
    _mockWindSpeed = null;
    _mockWeatherCondition = null;
    _mockTime = null;
  }

  Map<String, dynamic> getMockWeatherData() {
    final now = _mockTime ?? DateTime.now();
    final temp = _mockTemperature ?? 25.0;
    final condition = _mockWeatherCondition ?? 'Sunny';
    final cityName = _mockCityName ?? 'Mock City';
    final humidity = _mockHumidity ?? 65;
    final windSpeed = _mockWindSpeed ?? 15.0;

    // Generate hourly forecast (mock data for next 24 hours)
    final List<Map<String, dynamic>> hourlyForecast = List.generate(24, (index) {
      final hourTime = now.add(Duration(hours: index));
      final tempVariation = (index % 6 - 3) * 2; // Temperature varies ±6°C
      return {
        'time': hourTime.toIso8601String(),
        'temp_c': temp + tempVariation,
        'condition': {
          'text': condition,
          'icon': _getWeatherIcon(condition),
          'code': _getWeatherCode(condition),
        },
        'is_day': hourTime.hour >= 6 && hourTime.hour < 19 ? 1 : 0,
      };
    });

    // Generate daily forecast (mock data for next 4 days)
    final List<Map<String, dynamic>> dailyForecast = List.generate(4, (index) {
      final dayTime = now.add(Duration(days: index));
      final tempVariation = (index % 3 - 1) * 3; // Temperature varies ±3°C
      return {
        'date': '${dayTime.year}-${dayTime.month.toString().padLeft(2, '0')}-${dayTime.day.toString().padLeft(2, '0')}',
        'day': {
          'maxtemp_c': temp + tempVariation + 5,
          'mintemp_c': temp + tempVariation - 5,
          'condition': {
            'text': condition,
            'icon': _getWeatherIcon(condition),
            'code': _getWeatherCode(condition),
          },
          'daily_chance_of_rain': _shouldHaveRain(condition) ? 80 : 10,
        },
        'astro': {
          'sunrise': '06:00 AM',
          'sunset': '06:30 PM',
        },
        'hour': index == 0 ? hourlyForecast : [],
      };
    });

    return {
      'location': {
        'name': cityName,
        'region': 'Mock Region',
        'country': 'Mock Country',
        'lat': 0.0,
        'lon': 0.0,
        'tz_id': 'UTC',
        'localtime_epoch': now.millisecondsSinceEpoch ~/ 1000,
        'localtime': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      },
      'current': {
        'temp_c': temp,
        'temp_f': temp * 9 / 5 + 32,
        'is_day': now.hour >= 6 && now.hour < 19 ? 1 : 0,
        'condition': {
          'text': condition,
          'icon': _getWeatherIcon(condition),
          'code': _getWeatherCode(condition),
        },
        'wind_kph': windSpeed,
        'wind_mph': windSpeed * 0.621371,
        'wind_degree': 180,
        'wind_dir': 'S',
        'pressure_mb': 1013.0,
        'pressure_in': 29.91,
        'precip_mm': _shouldHaveRain(condition) ? 5.0 : 0.0,
        'precip_in': _shouldHaveRain(condition) ? 0.2 : 0.0,
        'humidity': humidity,
        'cloud': _getCloudCoverage(condition),
        'feelslike_c': temp - 2,
        'feelslike_f': (temp - 2) * 9 / 5 + 32,
        'vis_km': 10.0,
        'vis_miles': 6.0,
        'uv': 5.0,
        'gust_kph': windSpeed * 1.5,
        'gust_mph': windSpeed * 1.5 * 0.621371,
        'air_quality': {
          'us-epa-index': 1,
          'pm2_5': 5.0,
          'pm10': 10.0,
        },
      },
      'forecast': {
        'forecastday': dailyForecast,
      },
    };
  }

  bool _shouldHaveRain(String condition) {
    final lowerCondition = condition.toLowerCase();
    return lowerCondition.contains('rain') || lowerCondition.contains('sleet');
  }

  int _getCloudCoverage(String condition) {
    final lowerCondition = condition.toLowerCase();
    if (lowerCondition == 'sunny') return 0;
    if (lowerCondition == 'partly cloudy') return 40;
    if (lowerCondition == 'cloudy') return 75;
    if (lowerCondition == 'overcast') return 100;
    return 10;
  }

  String _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return '//cdn.weatherapi.com/weather/64x64/day/113.png';
      case 'partly cloudy':
        return '//cdn.weatherapi.com/weather/64x64/day/116.png';
      case 'cloudy':
        return '//cdn.weatherapi.com/weather/64x64/day/119.png';
      case 'overcast':
        return '//cdn.weatherapi.com/weather/64x64/day/122.png';
      case 'mist/fog':
        return '//cdn.weatherapi.com/weather/64x64/day/248.png';
      case 'patchy rain':
        return '//cdn.weatherapi.com/weather/64x64/day/176.png';
      case 'light rain':
        return '//cdn.weatherapi.com/weather/64x64/day/266.png';
      case 'moderate rain':
        return '//cdn.weatherapi.com/weather/64x64/day/296.png';
      case 'heavy rain':
        return '//cdn.weatherapi.com/weather/64x64/day/308.png';
      case 'freezing rain':
        return '//cdn.weatherapi.com/weather/64x64/day/311.png';
      case 'sleet':
        return '//cdn.weatherapi.com/weather/64x64/day/362.png';
      case 'patchy snow':
        return '//cdn.weatherapi.com/weather/64x64/day/179.png';
      case 'light snow':
        return '//cdn.weatherapi.com/weather/64x64/day/326.png';
      case 'moderate snow':
        return '//cdn.weatherapi.com/weather/64x64/day/332.png';
      case 'heavy snow':
        return '//cdn.weatherapi.com/weather/64x64/day/338.png';
      case 'ice pellets':
        return '//cdn.weatherapi.com/weather/64x64/day/350.png';
      case 'thunderstorm':
        return '//cdn.weatherapi.com/weather/64x64/day/200.png';
      default:
        return '//cdn.weatherapi.com/weather/64x64/day/113.png';
    }
  }

  int _getWeatherCode(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return 1000;
      case 'partly cloudy':
        return 1003;
      case 'cloudy':
        return 1006;
      case 'overcast':
        return 1009;
      case 'mist/fog':
        return 1030;
      case 'patchy rain':
        return 1063;
      case 'light rain':
        return 1183;
      case 'moderate rain':
        return 1189;
      case 'heavy rain':
        return 1195;
      case 'freezing rain':
        return 1072;
      case 'sleet':
        return 1069;
      case 'patchy snow':
        return 1066;
      case 'light snow':
        return 1213;
      case 'moderate snow':
        return 1219;
      case 'heavy snow':
        return 1225;
      case 'ice pellets':
        return 1237;
      case 'thunderstorm':
        return 1087;
      default:
        return 1000;
    }
  }
}
