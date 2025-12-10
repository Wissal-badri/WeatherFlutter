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
  late Future<List<Forecast>> _forecastFuture;
  final WeatherService _weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    _forecastFuture = _weatherService.fetchForecast('London'); // Default city logic needed or pass argument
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
        child: FutureBuilder<List<Forecast>>(
          future: _forecastFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
            if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No Data'));

            final forecastList = snapshot.data!;
            // Filter to get approx one per day or show all (every 3h). 
            // API returns every 3 hours. Let's just show standard list.
            
            return SingleChildScrollView(
              padding: const EdgeInsets.only(top: 80, left: 16, right: 16, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Temperature Trend', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
                            belowBarData: BarAreaData(show: true, color: Colors.yellow.withOpacity(0.2)),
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
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(DateFormat('E HH:mm').format(item.date), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                              Image.network('https://openweathermap.org/img/wn/${item.iconCode}.png'),
                              Text('${item.temperature.toStringAsFixed(1)}°', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(item.description, style: const TextStyle(color: Colors.white70, fontSize: 10)),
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
