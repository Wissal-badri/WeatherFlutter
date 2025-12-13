import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/weather_card.dart';
import '../widgets/gradient_background.dart';
import '../services/preferences_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<Weather>? _weatherFuture; // Make nullable
  final WeatherService _weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    _getCurrentLocationWeather();
  }

  Future<void> _getCurrentLocationWeather() async {
    setState(() {
      _weatherFuture = null; // Show loading
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied, we cannot request permissions.');
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _weatherFuture = _weatherService.fetchWeatherByLocation(position.latitude, position.longitude);
      });
    } catch (e) {
      if (!mounted) return;
        // Fallback or show error
         setState(() {
        _weatherFuture = Future.error(e.toString());
      });
    }
  }

  void _updateWeather(String city) {
    setState(() {
      _weatherFuture = _weatherService.fetchCurrentWeather(city);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = Provider.of<PreferencesService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        isDarkMode: prefs.isDarkMode,
        child: Column(
          children: [
            const SizedBox(height: 100), // Spacing for AppBar
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return _weatherService.fetchCitySuggestions(textEditingValue.text);
                },
                onSelected: (String selection) {
                  final city = selection.split(',')[0].trim();
                  _updateWeather(city);
                },
                fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                  return TextField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      hintText: 'Search City...',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    style: const TextStyle(color: Colors.black87),
                  );
                },
              ),
            ),
            Expanded(
              child: _weatherFuture == null 
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.cloud_outlined, size: 80, color: Colors.white70),
                        SizedBox(height: 10),
                        Text("Search for a city to start", style: TextStyle(color: Colors.white70, fontSize: 18)),
                      ],
                    ),
                  )
                : FutureBuilder<Weather>(
                  future: _weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
                    } else if (!snapshot.hasData) {
                      return const Center(child: Text('No Data', style: TextStyle(color: Colors.white)));
                    }

                    final weather = snapshot.data!;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Main Weather Display
                        WeatherCard(
                          color: Colors.white.withOpacity(0.2),
                          child: Column(
                            children: [
                              Text(weather.cityName, style: Theme.of(context).textTheme.displayLarge),
                              if (weather.countryCode.isNotEmpty)
                                Image.network('https://flagcdn.com/w320/${weather.countryCode.toLowerCase()}.png', width: 50),
                              Image.network('https://openweathermap.org/img/wn/${weather.iconCode}@2x.png', scale: 0.8),
                              Text(
                                '${weather.temperature.toStringAsFixed(1)}°${prefs.isCelsius ? 'C' : 'F'}', 
                                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              Text(weather.description.toUpperCase(), style: const TextStyle(fontSize: 18, color: Colors.white70)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Details Grid
                        GridView.count(
                          shrinkWrap: true,
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildDetailCard(Icons.water_drop, 'Humidity', '${weather.humidity}%'),
                            _buildDetailCard(Icons.air, 'Wind', '${weather.windSpeed} m/s'),
                            _buildDetailCard(Icons.speed, 'Pressure', '${weather.pressure} hPa'),
                            _buildDetailCard(Icons.visibility, 'Visibility', '${(weather.visibility / 1000).toStringAsFixed(1)} km'),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
                        // Navigation Buttons (Removed Search button as it's now embedded)
                        _buildNavButton(context, '5-Day Forecast', Icons.calendar_today, '/forecast'),
                        _buildNavButton(context, 'Weather Map', Icons.map, '/map'),
                        _buildNavButton(context, 'Settings', Icons.settings, '/settings'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(IconData icon, String label, String value) {
    return WeatherCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: Colors.white),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String label, IconData icon, String route) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
      ),
    );
  }
}
