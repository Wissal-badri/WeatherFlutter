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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Enter city name',
                    filled: true,
                    fillColor: prefs.isDarkMode ? Colors.white.withValues(alpha: 0.9) : Colors.white,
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
                
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_weather != null) ...[
                          const SizedBox(height: 30),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.elasticOut,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: child,
                              );
                            },
                            child: WeatherCard(
                              color: prefs.isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.6),
                              child: Column(
                                children: [
                                  // City Name and Flag
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _weather!.cityName,
                                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: prefs.isDarkMode ? Colors.white : Colors.black),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (_weather!.countryCode.isNotEmpty) ...[
                                        const SizedBox(width: 10),
                                        Image.network(
                                          'https://flagcdn.com/w320/${_weather!.countryCode.toLowerCase()}.png',
                                          width: 40,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Weather Icon (Larger)
                                  Image.network(
                                    'https://openweathermap.org/img/wn/${_weather!.iconCode}@4x.png',
                                    scale: 1.2,
                                  ),
                                  // Temperature (Larger)
                                  Text(
                                    '${_weather!.temperature.toStringAsFixed(1)}°${prefs.isCelsius ? 'C' : 'F'}',
                                    style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: prefs.isDarkMode ? Colors.white : Colors.black),
                                  ),
                                  // Description (Accent Color)
                                  Text(
                                    _weather!.description.toUpperCase(),
                                    style: TextStyle(fontSize: 20, color: prefs.isDarkMode ? Colors.cyanAccent : Colors.blue, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 20),
                                  Divider(color: Colors.white.withValues(alpha: 0.3)),
                                  const SizedBox(height: 20),
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      return Wrap(
                                        spacing: 20,
                                        runSpacing: 20,
                                        alignment: WrapAlignment.center,
                                        children: [
                                           _buildDetailItem(Icons.water_drop, '${_weather!.humidity}%', Colors.blueAccent, prefs.isDarkMode),
                                           _buildDetailItem(Icons.air, '${_weather!.windSpeed} m/s', Colors.grey, prefs.isDarkMode),
                                           _buildDetailItem(Icons.speed, '${_weather!.pressure} hPa', Colors.lightGreen, prefs.isDarkMode),
                                           _buildDetailItem(Icons.visibility, '${(_weather!.visibility / 1000).toStringAsFixed(1)} km', Colors.white70, prefs.isDarkMode),
                                        ],
                                      );
                                    }
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton.icon(
                                    onPressed: () => Navigator.pushNamed(context, '/forecast', arguments: _weather!.cityName),
                                    icon: const Icon(Icons.calendar_today),
                                    label: const Text('View 5-Day Forecast'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text, Color color, bool isDarkMode) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
