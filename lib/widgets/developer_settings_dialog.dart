import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/developer_settings_service.dart';

class DeveloperSettingsDialog extends StatefulWidget {
  const DeveloperSettingsDialog({super.key});

  @override
  State<DeveloperSettingsDialog> createState() => _DeveloperSettingsDialogState();
}

class _DeveloperSettingsDialogState extends State<DeveloperSettingsDialog> {
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _temperatureController = TextEditingController();
  final TextEditingController _humidityController = TextEditingController();
  final TextEditingController _windSpeedController = TextEditingController();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedWeatherCondition = 'Sunny';
  bool _isDeveloperModeEnabled = false;

  final List<String> _weatherConditions = [
    'Sunny',
    'Partly Cloudy',
    'Cloudy',
    'Overcast',
    'Mist/Fog',
    'Patchy Rain',
    'Light Rain',
    'Moderate Rain',
    'Heavy Rain',
    'Freezing Rain',
    'Sleet',
    'Patchy Snow',
    'Light Snow',
    'Moderate Snow',
    'Heavy Snow',
    'Ice Pellets',
    'Thunderstorm',
  ];

  @override
  void initState() {
    super.initState();
    final devSettings = DeveloperSettingsService();
    _isDeveloperModeEnabled = devSettings.isEnabled;
  }

  @override
  void dispose() {
    _cityController.dispose();
    _temperatureController.dispose();
    _humidityController.dispose();
    _windSpeedController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2674FF),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _applySettings() {
    final devSettings = DeveloperSettingsService();

    // Parse the input values
    final cityName = _cityController.text.trim().isEmpty ? null : _cityController.text.trim();
    final temperature = _temperatureController.text.trim().isEmpty
        ? null
        : double.tryParse(_temperatureController.text.trim());
    final humidity = _humidityController.text.trim().isEmpty
        ? null
        : int.tryParse(_humidityController.text.trim());
    final windSpeed = _windSpeedController.text.trim().isEmpty
        ? null
        : double.tryParse(_windSpeedController.text.trim());

    // Convert TimeOfDay to DateTime
    final now = DateTime.now();
    final mockTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    // Enable developer mode with the settings
    devSettings.enableDeveloperMode(
      cityName: cityName,
      temperature: temperature,
      humidity: humidity,
      windSpeed: windSpeed,
      weatherCondition: _selectedWeatherCondition,
      time: mockTime,
    );

    Navigator.pop(context, true); // Return true to indicate refresh needed
  }

  void _resetSettings() {
    // Disable developer mode
    final devSettings = DeveloperSettingsService();
    devSettings.disableDeveloperMode();

    setState(() {
      _cityController.clear();
      _temperatureController.clear();
      _humidityController.clear();
      _windSpeedController.clear();
      _selectedTime = TimeOfDay.now();
      _selectedWeatherCondition = 'Sunny';
    });

    Navigator.pop(context, true); // Return true to indicate refresh needed
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2674FF),
                    Color(0xFF1E5DD8),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.developer_mode, color: Colors.white),
                  const SizedBox(width: 12),
                  const Text(
                    'Developer Settings',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Developer Mode Status Indicator
            if (_isDeveloperModeEnabled)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.green[50],
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Developer Mode Active',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // City Name
                    _buildSectionTitle('Location'),
                    TextField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        labelText: 'City Name',
                        hintText: 'e.g., London',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.location_city),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Time
                    _buildSectionTitle('Time'),
                    InkWell(
                      onTap: () => _selectTime(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time),
                            const SizedBox(width: 12),
                            Text(
                              _selectedTime.format(context),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Weather Condition
                    _buildSectionTitle('Weather Condition'),
                    DropdownButtonFormField<String>(
                      value: _selectedWeatherCondition,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.wb_sunny),
                      ),
                      items: _weatherConditions.map((condition) {
                        return DropdownMenuItem(
                          value: condition,
                          child: Text(condition),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedWeatherCondition = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // Temperature
                    _buildSectionTitle('Temperature'),
                    TextField(
                      controller: _temperatureController,
                      decoration: InputDecoration(
                        labelText: 'Temperature (°C)',
                        hintText: 'e.g., 25',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.thermostat),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Humidity
                    _buildSectionTitle('Humidity'),
                    TextField(
                      controller: _humidityController,
                      decoration: InputDecoration(
                        labelText: 'Humidity (%)',
                        hintText: 'e.g., 65',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.water_drop),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Wind Speed
                    _buildSectionTitle('Wind Speed'),
                    TextField(
                      controller: _windSpeedController,
                      decoration: InputDecoration(
                        labelText: 'Wind Speed (km/h)',
                        hintText: 'e.g., 15',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.air),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _resetSettings,
                    child: Text(
                      _isDeveloperModeEnabled ? 'Disable & Reset' : 'Reset',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _applySettings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2674FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Apply Settings'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}
