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
  final int sunrise;
  final int sunset;
  final double uvIndex;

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
    required this.sunrise,
    required this.sunset,
    this.uvIndex = 0.0,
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
      sunrise: json['sys']['sunrise'] ?? 0,
      sunset: json['sys']['sunset'] ?? 0,
      // UV Index is typically not in the standard 'weather' response, 
      // it handles optional passing or default 0.0 if not present
      uvIndex: 0.0, 
    );
  }

  Weather copyWith({double? uvIndex}) {
    return Weather(
      cityName: cityName,
      temperature: temperature,
      description: description,
      iconCode: iconCode,
      humidity: humidity,
      windSpeed: windSpeed,
      visibility: visibility,
      latitude: latitude,
      longitude: longitude,
      pressure: pressure,
      countryCode: countryCode,
      sunrise: sunrise,
      sunset: sunset,
      uvIndex: uvIndex ?? this.uvIndex,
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

class ForecastData {
  final List<Forecast> list;
  final String cityName;
  final String countryCode;

  ForecastData({
    required this.list,
    required this.cityName,
    required this.countryCode,
  });

  factory ForecastData.fromJson(Map<String, dynamic> json) {
     final list = (json['list'] as List).map((e) => Forecast.fromJson(e)).toList();
     final city = json['city'];
     return ForecastData(
       list: list,
       cityName: city['name'] ?? '',
       countryCode: city['country'] ?? '',
     );
  }
}
