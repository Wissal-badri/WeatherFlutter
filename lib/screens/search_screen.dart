import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/weather_card.dart';
import '../widgets/gradient_background.dart';
import '../services/preferences_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  Weather? _weather;
  bool _isLoading = false;
  String? _error;

  void _searchCity() async {
    if (_controller.text.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
      _weather = null;
    });

    try {
      final result = await _weatherService.fetchCurrentWeather(_controller.text);
      if (!mounted) return;
      setState(() {
        _weather = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not find city or connection error';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = Provider.of<PreferencesService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Search City'), backgroundColor: Colors.transparent, elevation: 0),
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        isDarkMode: prefs.isDarkMode,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 80),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Enter city name',
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.9),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                    suffixIcon: _isLoading 
                      ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)) 
                      : IconButton(
                          icon: const Icon(Icons.arrow_forward, color: Colors.blue),
                          onPressed: _searchCity,
                        ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  ),
                  style: const TextStyle(color: Colors.black87),
                  onSubmitted: (_) => _searchCity(),
                ),
                const SizedBox(height: 20),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16)),
                
                if (_weather != null) ...[
                  const SizedBox(height: 20),

                  FadeTransition(
                    opacity: const AlwaysStoppedAnimation(1),
                    child: WeatherCard(
                      child: Column(
                        children: [
                          Text(_weather!.cityName, style: Theme.of(context).textTheme.displayLarge),
                          if (_weather!.countryCode.isNotEmpty)
                             Image.network('https://flagcdn.com/w320/${_weather!.countryCode.toLowerCase()}.png', width: 60),
                          Image.network('https://openweathermap.org/img/wn/${_weather!.iconCode}@2x.png', scale: 0.8),
                          Text(
                            '${_weather!.temperature.toStringAsFixed(1)}°${prefs.isCelsius ? 'C' : 'F'}', 
                            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 10),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return Wrap(
                                spacing: 15,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  _buildDetailItem(Icons.water_drop, '${_weather!.humidity}%'),
                                  _buildDetailItem(Icons.air, '${_weather!.windSpeed} m/s'),
                                  _buildDetailItem(Icons.speed, '${_weather!.pressure} hPa'),
                                  _buildDetailItem(Icons.visibility, '${(_weather!.visibility / 1000).toStringAsFixed(1)} km'),
                                ],
                              );
                            }
                          )
                        ],
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}
