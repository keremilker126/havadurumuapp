import 'package:flutter/material.dart';
import '../services/city_service.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final CityService _cityService = CityService();
  final WeatherService _weatherService = WeatherService();
  Weather? _weather;
  final TextEditingController _controller = TextEditingController();

  void _getWeather() async {
    try {
      final coords = await _cityService.getCoordinates(_controller.text);
      final weather = await _weatherService.fetchWeather(
        coords['latitude']!,
        coords['longitude']!,
      );
      setState(() {
        _weather = weather;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e")),
      );
    }
  }

  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny; // açık
    if (code == 1 || code == 2) return Icons.cloud; // bulutlu
    if (code == 3) return Icons.cloud_queue; // parçalı bulutlu
    if (code >= 45 && code <= 48) return Icons.foggy; // sis
    if (code >= 51 && code <= 67) return Icons.grain; // yağmur
    if (code >= 71 && code <= 77) return Icons.ac_unit; // kar
    if (code >= 80 && code <= 82) return Icons.grain; // sağanak
    if (code >= 95) return Icons.flash_on; // fırtına
    return Icons.help_outline;
  }

  Widget _buildWeatherCard() {
    return Card(
      color: Colors.white.withOpacity(0.85),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              _controller.text,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Icon(
              _getWeatherIcon(_weather!.weatherCode),
              size: 60,
              color: Colors.orangeAccent,
            ),
            const SizedBox(height: 10),
            Text(
              "${_weather!.temperature}°C",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),
            Text(
              "Rüzgar: ${_weather!.windSpeed} km/h",
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: const Text("Türkiye Hava Durumu"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent, Colors.blue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.2),
                  labelText: "Şehir adı girin (örn: İstanbul)",
                  labelStyle: const TextStyle(color: Colors.white),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: _getWeather,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (_) => _getWeather(),
              ),
              const SizedBox(height: 30),
              _weather == null
                  ? const Text(
                      "Henüz veri yok",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    )
                  : _buildWeatherCard(),
            ],
          ),
        ),
      ),
    );
  }
}
