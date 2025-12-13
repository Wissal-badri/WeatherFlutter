import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.cloud, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    'Weather App',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          _buildDrawerItem(context, Icons.home, 'Home', '/'),
          _buildDrawerItem(context, Icons.search, 'Search City', '/search'),
          _buildDrawerItem(context, Icons.favorite, 'Favorites', '/favorites'),
          _buildDrawerItem(context, Icons.calendar_month, 'Forecast', '/forecast'),
          _buildDrawerItem(context, Icons.map, 'Weather Map', '/map'),
          _buildDrawerItem(context, Icons.settings, 'Settings', '/settings'),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, String route) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isSelected = currentRoute == route;

    return ListTile(
      leading: Icon(icon, color: isSelected ? Theme.of(context).primaryColor : null),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Theme.of(context).primaryColor : null,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        Navigator.pop(context); // Close drawer
        if (!isSelected) {
          // Use pushReplacement so we don't build a huge stack, assuming Home is root.
          // Or PushNamed. Let's use pushReplacementNamed to keep navigation clean, 
          // or pushNamed if we want back button to work naturally.
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }
}
