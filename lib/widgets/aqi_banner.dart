import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../utils/weather_helpers.dart';
import '../utils/background_colors.dart';

class AQIBanner extends StatelessWidget {
  final int aqi;
  final String category;
  final DateTime? localTime;
  final String? sunrise;
  final String? sunset;
  final double? pm10;
  final double? pm25;

  const AQIBanner({
    super.key,
    required this.aqi,
    required this.category,
    this.localTime,
    this.sunrise,
    this.sunset,
    this.pm10,
    this.pm25,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BackgroundColors.getWidgetBackgroundColor(localTime, 0.2, sunrise: sunrise, sunset: sunset),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Left side - AQI Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      FluentIcons.leaf_one_24_filled,
                      color: Colors.white.withOpacity(0.9),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Air Quality',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      aqi.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Level',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // AQI Level Bar
                _buildAQILevelBar(context),
                const SizedBox(height: 6),
                Text(
                  category,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Right side - Chevron
          Icon(
            FluentIcons.chevron_right_24_filled,
            color: Colors.white.withOpacity(0.5),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildAQILevelBar(BuildContext context) {
    // AQI levels: 1=Good, 2=Moderate, 3=Unhealthy for Sensitive, 4=Unhealthy, 5=Very Unhealthy, 6=Hazardous
    final colors = [
      const Color(0xFF4CAF50), // Green - Good
      const Color(0xFFFFEB3B), // Yellow - Moderate
      const Color(0xFFFF9800), // Orange - Unhealthy for Sensitive
      const Color(0xFFF44336), // Red - Unhealthy
      const Color(0xFF9C27B0), // Purple - Very Unhealthy
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = constraints.maxWidth;
        final normalizedLevel = (aqi - 1).clamp(0, 4); // Map 1-6 to 0-4
        final segmentWidth = barWidth / 5;
        final arrowPosition = (normalizedLevel * segmentWidth) + (segmentWidth / 2) - 8; // 8 = half icon width

        return Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Bar with 5 distinct segments
                Row(
                  children: List.generate(5, (index) {
                    return Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: colors[index],
                          borderRadius: BorderRadius.horizontal(
                            left: index == 0 ? const Radius.circular(3) : Radius.zero,
                            right: index == 4 ? const Radius.circular(3) : Radius.zero,
                          ),
                        ),
                        margin: EdgeInsets.only(
                          right: index < 4 ? 2 : 0,
                        ),
                      ),
                    );
                  }),
                ),
                // Arrow indicator pointing to current level
                Positioned(
                  left: arrowPosition,
                  top: -10,
                  child: const Icon(
                    FluentIcons.caret_down_24_filled,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
