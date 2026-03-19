import 'package:flutter/material.dart';
import '../utils/background_colors.dart';

class WeatherDetailCard extends StatelessWidget {
  final String title;
  final String value;
  final Widget gauge;
  final DateTime? localTime;
  final String? sunrise;
  final String? sunset;

  const WeatherDetailCard({
    super.key,
    required this.title,
    required this.value,
    required this.gauge,
    this.localTime,
    this.sunrise,
    this.sunset,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          gauge,
        ],
      ),
    );
  }
}
