import 'package:flutter/material.dart';
import '../utils/weather_painters.dart';

class WeatherGauges {
  static Widget buildUVGauge(int uvIndex) {
    return SizedBox(
      height: 50,
      child: CustomPaint(
        painter: UVGaugePainter(uvIndex),
        child: Container(),
      ),
    );
  }

  static Widget buildHumidityGauge(int humidity) {
    return SizedBox(
      height: 50,
      child: CustomPaint(
        painter: HumidityGaugePainter(humidity),
        child: Container(),
      ),
    );
  }

  static Widget buildRealFeelGauge(int temperature) {
    return SizedBox(
      height: 50,
      child: CustomPaint(
        painter: RealFeelGaugePainter(temperature),
        child: Container(),
      ),
    );
  }

  static Widget buildPressureGauge(int pressure) {
    return SizedBox(
      height: 50,
      child: CustomPaint(
        painter: PressureGaugePainter(pressure),
        child: Container(),
      ),
    );
  }
}
