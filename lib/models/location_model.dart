class LocationSearchResult {
  final int id;
  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;
  final String url;

  LocationSearchResult({
    required this.id,
    required this.name,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
    required this.url,
  });

  factory LocationSearchResult.fromJson(Map<String, dynamic> json) {
    return LocationSearchResult(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      region: json['region'] ?? '',
      country: json['country'] ?? '',
      lat: (json['lat'] ?? 0.0).toDouble(),
      lon: (json['lon'] ?? 0.0).toDouble(),
      url: json['url'] ?? '',
    );
  }

  String get displayName {
    if (region.isNotEmpty) {
      return '$name, $region, $country';
    }
    return '$name, $country';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'country': country,
      'lat': lat,
      'lon': lon,
      'url': url,
    };
  }
}

class SavedLocation {
  final String name;
  final bool isCurrentLocation;
  final double? lat;
  final double? lon;

  SavedLocation({
    required this.name,
    this.isCurrentLocation = false,
    this.lat,
    this.lon,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isCurrentLocation': isCurrentLocation,
      'lat': lat,
      'lon': lon,
    };
  }

  factory SavedLocation.fromJson(Map<String, dynamic> json) {
    return SavedLocation(
      name: json['name'] ?? '',
      isCurrentLocation: json['isCurrentLocation'] ?? false,
      lat: json['lat'],
      lon: json['lon'],
    );
  }
}
