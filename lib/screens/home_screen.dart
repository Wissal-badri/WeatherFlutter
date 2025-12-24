import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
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
    // Don't load location weather in initState, wait for didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if a city was passed as argument (from Favorites)
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.isNotEmpty) {
      // Load weather for the passed city
      _updateWeather(args);
    } else if (_weatherFuture == null) {
      // No argument, load current location weather
      _getCurrentLocationWeather();
    }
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
            const SizedBox(height: 60), // Reduced Spacing for AppBar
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
                      fillColor: prefs.isDarkMode ? Colors.white.withValues(alpha: 0.9) : Colors.white,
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
                      children: [
                        Icon(Icons.cloud_outlined, size: 80, color: prefs.isDarkMode ? Colors.white70 : Colors.black54),
                        const SizedBox(height: 10),
                        Text("Search for a city to start", style: TextStyle(color: prefs.isDarkMode ? Colors.white70 : Colors.black54, fontSize: 18)),
                      ],
                    ),
                  )
                : FutureBuilder<Weather>(
                  future: _weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: prefs.isDarkMode ? Colors.white : Colors.black)));
                    } else if (!snapshot.hasData) {
                      return Center(child: Text('No Data', style: TextStyle(color: prefs.isDarkMode ? Colors.white : Colors.black)));
                    }

                    final weather = snapshot.data!;
                    final textColor = prefs.isDarkMode ? Colors.white : Colors.black;
                    final subTextColor = prefs.isDarkMode ? Colors.white70 : Colors.black87;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Main Weather Display
                        Stack(
                          children: [
                            WeatherCard(
                              color: prefs.isDarkMode ? Colors.white.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.6),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(child: Text(weather.cityName, style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: textColor), overflow: TextOverflow.ellipsis)),
                                      if (weather.countryCode.isNotEmpty) ...[
                                        const SizedBox(width: 10),
                                        Image.network('https://flagcdn.com/w320/${weather.countryCode.toLowerCase()}.png', width: 40),
                                      ],
                                      // Favorite Toggle
                                      IconButton(
                                        icon: Icon(
                                          prefs.isFavorite(weather.cityName) ? Icons.favorite : Icons.favorite_border,
                                          color: prefs.isFavorite(weather.cityName) ? Colors.red : subTextColor,
                                        ),
                                        onPressed: () {
                                          prefs.toggleFavorite(weather.cityName);
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                            content: Text(prefs.isFavorite(weather.cityName) 
                                              ? '${weather.cityName} added to favorites' 
                                              : '${weather.cityName} removed from favorites'),
                                            duration: const Duration(seconds: 1),
                                          ));
                                        },
                                      ),
                                    ],
                                  ),
                                  Image.network('https://openweathermap.org/img/wn/${weather.iconCode}@2x.png', scale: 0.8),
                                  Text(
                                    '${weather.temperature.toStringAsFixed(1)}°${prefs.isCelsius ? 'C' : 'F'}', 
                                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: textColor),
                                  ),
                                  Text(weather.description.toUpperCase(), style: TextStyle(fontSize: 18, color: subTextColor)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Details Grid
                        GridView.count(
                          shrinkWrap: true,
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.2, // Increased to prevent overflow
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildDetailCard(Icons.wb_sunny, 'UV Index', weather.uvIndex.toStringAsFixed(1), color: Colors.orange, textColor: textColor, subTextColor: subTextColor),
                            _buildDetailCard(Icons.water_drop, 'Humidity', '${weather.humidity}%', color: Colors.blueAccent, textColor: textColor, subTextColor: subTextColor),
                            _buildDetailCard(Icons.air, 'Wind', '${weather.windSpeed} km/h', color: Colors.grey, textColor: textColor, subTextColor: subTextColor),
                            _buildDetailCard(Icons.speed, 'Pressure', '${weather.pressure} hPa', color: Colors.lightGreen, textColor: textColor, subTextColor: subTextColor), 
                             // Sunrise/Sunset Combined Card
                             WeatherCard(
                              color: prefs.isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.5),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      Column(
                                        children: [
                                          const Icon(Icons.wb_twilight, color: Colors.yellow, size: 24),
                                          const SizedBox(height: 5),
                                          Text('Sunrise', style: TextStyle(color: subTextColor, fontSize: 12)),
                                          Text(
                                            DateFormat('HH:mm').format(DateTime.fromMillisecondsSinceEpoch(weather.sunrise * 1000)),
                                            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                       Column(
                                        children: [
                                          const Icon(Icons.nightlight_round, color: Colors.orangeAccent, size: 24),
                                          const SizedBox(height: 5),
                                          Text('Sunset', style: TextStyle(color: subTextColor, fontSize: 12)),
                                          Text(
                                            DateFormat('HH:mm').format(DateTime.fromMillisecondsSinceEpoch(weather.sunset * 1000)),
                                            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                ],
                              ),
                             ),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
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

  Widget _buildDetailCard(IconData icon, String label, String value, {Color color = Colors.white, required Color textColor, required Color subTextColor}) {
    return WeatherCard(
      color: textColor == Colors.black ? Colors.white.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1), // Dynamic Card opacity
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(color: subTextColor, fontSize: 10)),
          const SizedBox(height: 1),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor)),
        ],
      ),
    );
  }
}
