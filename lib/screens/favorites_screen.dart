import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/preferences_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/gradient_background.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = Provider.of<PreferencesService>(context);
    final favorites = prefs.favorites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Cities'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        isDarkMode: prefs.isDarkMode,
        child: favorites.isEmpty
            ? Center(
                child: Text(
                  'No favorites yet',
                  style: TextStyle(
                    color: prefs.isDarkMode ? Colors.white : Colors.black,
                    fontSize: 20,
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(top: 100, left: 16, right: 16),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final city = favorites[index];
                  return Dismissible(
                    key: Key(city),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (direction) {
                      prefs.toggleFavorite(city);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$city removed from favorites')),
                      );
                    },
                    child: Card(
                      color: (prefs.isDarkMode ? Colors.white : Colors.black).withValues(alpha: 0.1),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text(
                          city,
                          style: TextStyle(
                            color: prefs.isDarkMode ? Colors.white : Colors.black, // Adapts to theme
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                        onTap: () {
                          // Navigate back to Home and update weather for this city
                          Navigator.pushNamedAndRemoveUntil(
                            context, 
                            '/', 
                            (route) => false,
                            arguments: city,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
