import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/gradient_background.dart';
import '../widgets/weather_card.dart';
import '../services/preferences_service.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  late Future<ForecastData> _forecastFuture;
  final WeatherService _weatherService = WeatherService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    // Handle both String (city name) and potentially Map or other types if we expand later
    final city = args is String ? args : 'Casablanca'; // Default to Casablanca or handle empty
    _forecastFuture = _weatherService.fetchForecast(city);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = Provider.of<PreferencesService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('5-Day Forecast'), backgroundColor: Colors.transparent, elevation: 0),
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        isDarkMode: prefs.isDarkMode,
        child: FutureBuilder<ForecastData>(
          future: _forecastFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
            if (!snapshot.hasData) return const Center(child: Text('No Data'));

            final forecastData = snapshot.data!;
            final forecastList = forecastData.list;
            
            return SingleChildScrollView(
              padding: const EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   // City Header
                  Center(
                    child: Column(
                      children: [
                        Text(forecastData.cityName, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: prefs.isDarkMode ? Colors.white : Colors.black)),
                        if (forecastData.countryCode.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(forecastData.countryCode, style: TextStyle(fontSize: 18, color: prefs.isDarkMode ? Colors.white70 : Colors.black87)),
                              const SizedBox(width: 8),
                              Image.network('https://flagcdn.com/w320/${forecastData.countryCode.toLowerCase()}.png', width: 30),
                            ],
                          )
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  Text('Temperature Trend', style: TextStyle(color: prefs.isDarkMode ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: forecastList.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(), e.value.temperature);
                            }).toList(),
                            isCurved: true,
                            color: Colors.yellow,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(show: true, color: Colors.yellow.withValues(alpha: 0.2)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: forecastList.length,
                      itemBuilder: (context, index) {
                        final item = forecastList[index];
                        return WeatherCard(
                          margin: const EdgeInsets.only(right: 10),
                          color: prefs.isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.5),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(DateFormat('E HH:mm').format(item.date), style: TextStyle(color: prefs.isDarkMode ? Colors.white70 : Colors.black87, fontSize: 12)),
                              Image.network('https://openweathermap.org/img/wn/${item.iconCode}.png'),
                              Text('${item.temperature.toStringAsFixed(1)}°', style: TextStyle(color: prefs.isDarkMode ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(item.description, style: TextStyle(color: prefs.isDarkMode ? Colors.white70 : Colors.black87, fontSize: 10)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
