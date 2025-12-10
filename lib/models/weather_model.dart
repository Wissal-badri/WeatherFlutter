class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final double latitude;
  final double longitude;
  final int pressure;
  final String countryCode;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.latitude,
    required this.longitude,
    required this.pressure,
    required this.countryCode,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      iconCode: json['weather'][0]['icon'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      visibility: json['visibility'] ?? 0,
      latitude: (json['coord']['lat'] as num).toDouble(),
      longitude: (json['coord']['lon'] as num).toDouble(),
      pressure: json['main']['pressure'] ?? 0,
      countryCode: json['sys']['country'] ?? '',
    );
  }
}

class Forecast {
  final DateTime date;
  final double temperature;
  final String iconCode;
  final String description;

  Forecast({
    required this.date,
    required this.temperature,
    required this.iconCode,
    required this.description,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: (json['main']['temp'] as num).toDouble(),
      iconCode: json['weather'][0]['icon'] ?? '',
      description: json['weather'][0]['description'] ?? '',
    );
  }
}
