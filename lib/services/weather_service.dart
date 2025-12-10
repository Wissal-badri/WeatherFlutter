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
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<List<Forecast>> fetchForecast(String city) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/forecast?q=$city&units=metric&appid=${ApiKeys.openWeatherMapApiKey}'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data['list'] as List;
      return list.map((e) => Forecast.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load forecast data');
    }
  }

  Future<Weather> fetchWeatherByLocation(double lat, double lon) async {
     final response = await http.get(
      Uri.parse('$_baseUrl/weather?lat=$lat&lon=$lon&units=metric&appid=${ApiKeys.openWeatherMapApiKey}'),
    );

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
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
