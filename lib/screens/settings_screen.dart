import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/preferences_service.dart';
import '../widgets/gradient_background.dart';
import '../widgets/app_drawer.dart';
import '../widgets/weather_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = Provider.of<PreferencesService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), backgroundColor: Colors.transparent, elevation: 0),
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        isDarkMode: prefs.isDarkMode,
        child: Padding(
          padding: const EdgeInsets.only(top: 100, left: 16, right: 16),
          child: Column(
            children: [
              WeatherCard(
                child: SwitchListTile(
                  title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                  secondary: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(prefs.isDarkMode ? Icons.dark_mode : Icons.light_mode, key: ValueKey(prefs.isDarkMode)),
                  ),
                  value: prefs.isDarkMode,
                  onChanged: (val) => prefs.toggleTheme(val),
                ),
              ),
              const SizedBox(height: 10),
              WeatherCard(
                child: SwitchListTile(
                  title: const Text('Use Celsius (°C)', style: TextStyle(fontWeight: FontWeight.bold)),
                  secondary: const Icon(Icons.thermostat),
                  value: prefs.isCelsius,
                  onChanged: (val) => prefs.toggleUnit(val),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
