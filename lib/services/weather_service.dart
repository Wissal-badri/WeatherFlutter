import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../api_keys.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> fetchCurrentWeather(String city) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/weather?q=$city&units=metric&appid=${ApiKeys.openWeatherMapApiKey}'),
    );

    if (response.statusCode == 200) {
      // Basic weather data
      final weatherData = jsonDecode(response.body);
      var weather = Weather.fromJson(weatherData);

      // Attempt to fetch UV Index (requires separate call for 2.5 API)
      try {
        final uvResponse = await http.get(
           Uri.parse('$_baseUrl/uvi?lat=${weather.latitude}&lon=${weather.longitude}&appid=${ApiKeys.openWeatherMapApiKey}'),
        );
         // Note: The 'uvi' endpoint might be deprecated or require subscription. 
         // OneCall is preferred but requires different structure.
         // If standard UVI endpoint works:
        if (uvResponse.statusCode == 200) {
           final uvData = jsonDecode(uvResponse.body);
           weather = weather.copyWith(uvIndex: (uvData['value'] as num).toDouble());
        }
      } catch (_) {
        // Ignore UV error, default to 0
      }
      return weather;
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<ForecastData> fetchForecast(String city) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/forecast?q=$city&units=metric&appid=${ApiKeys.openWeatherMapApiKey}'),
    );

    if (response.statusCode == 200) {
      return ForecastData.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load forecast data');
    }
  }

  Future<Weather> fetchWeatherByLocation(double lat, double lon) async {
     final response = await http.get(
      Uri.parse('$_baseUrl/weather?lat=$lat&lon=$lon&units=metric&appid=${ApiKeys.openWeatherMapApiKey}'),
    );

    if (response.statusCode == 200) {
      final weatherData = jsonDecode(response.body);
      var weather = Weather.fromJson(weatherData);

      try {
         // Attempt separate UV fetch if possible
         // For now, simpler to leave 0 if endpoint fails.
      } catch (_) {}
      
      return weather;
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<List<String>> fetchCitySuggestions(String query) async {
    if (query.length < 3) return [];
    
    final response = await http.get(
      Uri.parse('http://api.openweathermap.org/geo/1.0/direct?q=$query&limit=5&appid=${ApiKeys.openWeatherMapApiKey}'),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map<String>((json) => '${json['name']}, ${json['country']}').toList();
    } else {
      return [];
    }
  }
}
