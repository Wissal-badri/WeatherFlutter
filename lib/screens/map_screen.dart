import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/weather_card.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final WeatherService _weatherService = WeatherService();
  static const LatLng _center = LatLng(51.509364, -0.128928); // London default
  GoogleMapController? _mapController;
  Weather? _tappedWeather;
  bool _isLoading = false;
  Set<Marker> _markers = {};

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _onTap(LatLng point) async {
    setState(() {
      _isLoading = true;
      _tappedWeather = null;
    });

    try {
      final weather = await _weatherService.fetchWeatherByLocation(point.latitude, point.longitude);
      
      if (!mounted) return;

      setState(() {
        _tappedWeather = weather;
        _markers = {
          Marker(
            markerId: const MarkerId('selected_loc'),
            position: point,
            infoWindow: InfoWindow(
              title: weather.cityName,
              snippet: '${weather.temperature}°C - ${weather.description}',
            ),
          ),
        };
      });
      
      // Optionally show the info window automatically
      _mapController?.showMarkerInfoWindow(const MarkerId('selected_loc'));

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  MapType _currentMapType = MapType.normal;

  void _toggleMapType() {
    setState(() {
      _currentMapType = _currentMapType == MapType.normal ? MapType.satellite : MapType.normal;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather Map'), backgroundColor: Colors.transparent, elevation: 0, flexibleSpace: Container(color: Colors.blue.withValues(alpha: 0.5))),
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: _center,
              zoom: 5.0,
            ),
            mapType: _currentMapType,
            markers: _markers,
            onTap: _onTap,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
          ),
          Positioned(
            top: 100,
            right: 16,
            child: FloatingActionButton(
              heroTag: "map_type",
              backgroundColor: Colors.white,
              onPressed: _toggleMapType,
              mini: true,
              child: const Icon(Icons.layers, color: Colors.blue),
            ),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
          
          if (_tappedWeather != null && !_isLoading)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: SingleChildScrollView(
                child: WeatherCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          if (_tappedWeather!.countryCode.isNotEmpty)
                             Image.network('https://flagcdn.com/w320/${_tappedWeather!.countryCode.toLowerCase()}.png', width: 40),
                          const SizedBox(width: 10),
                          Expanded(child: Text(_tappedWeather!.cityName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
                          IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => setState(() => _tappedWeather = null))
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.network('https://openweathermap.org/img/wn/${_tappedWeather!.iconCode}@2x.png'),
                          Text('${_tappedWeather!.temperature.toStringAsFixed(1)}°', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text(_tappedWeather!.description.toUpperCase(), style: const TextStyle(fontSize: 16, color: Colors.white70)),
                      const SizedBox(height: 15),
                      Wrap(
                        spacing: 20,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildDetailItem(Icons.water_drop, '${_tappedWeather!.humidity}%'),
                          _buildDetailItem(Icons.air, '${_tappedWeather!.windSpeed} m/s'),
                          _buildDetailItem(Icons.speed, '${_tappedWeather!.pressure} hPa'),
                           // Added visibility if available in model, ensuring consistency
                          if (_tappedWeather!.visibility > 0)
                            _buildDetailItem(Icons.visibility, '${(_tappedWeather!.visibility / 1000).toStringAsFixed(1)} km'),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }
}
