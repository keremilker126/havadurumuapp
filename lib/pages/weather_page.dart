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
  String? _selectedCity;

  // Türkiye şehirleri
  final List<String> _cities = [
    "Adana","Adıyaman","Afyonkarahisar","Ağrı","Amasya","Ankara","Antalya","Artvin","Aydın",
    "Balıkesir","Bilecik","Bingöl","Bitlis","Bolu","Burdur","Bursa","Çanakkale","Çankırı","Çorum",
    "Denizli","Diyarbakır","Edirne","Elazığ","Erzincan","Erzurum","Eskişehir","Gaziantep","Giresun",
    "Gümüşhane","Hakkari","Hatay","Isparta","Mersin","İstanbul","İzmir","Kahramanmaraş","Karabük",
    "Karaman","Kars","Kastamonu","Kayseri","Kırıkkale","Kırklareli","Kırşehir","Kilis","Kocaeli",
    "Konya","Kütahya","Malatya","Manisa","Mardin","Muğla","Muş","Nevşehir","Niğde","Ordu","Osmaniye",
    "Rize","Sakarya","Samsun","Siirt","Sinop","Sivas","Şanlıurfa","Şırnak","Tekirdağ","Tokat","Trabzon",
    "Tunceli","Uşak","Van","Yalova","Yozgat","Zonguldak","Aksaray","Bayburt","Bartın","Ardahan","Iğdır","Düzce"
  ];

  void _getWeather() async {
    if (_selectedCity == null) return;
    try {
      final coords = await _cityService.getCoordinates(_selectedCity!);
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
    if (code == 0) return Icons.wb_sunny;
    if (code == 1 || code == 2) return Icons.cloud;
    if (code == 3) return Icons.cloud_queue;
    if (code >= 45 && code <= 48) return Icons.blur_on;
    if (code >= 51 && code <= 67) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 95) return Icons.flash_on;
    return Icons.help_outline;
  }

  Widget _buildWeatherCard() {
    return Card(
      color: Colors.white.withOpacity(0.9),
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              _selectedCity!,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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
      appBar: AppBar(
        title: const Text("Türkiye Hava Durumu"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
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
              DropdownButtonFormField<String>(
                style: const TextStyle(color: Colors.black, fontSize: 16),
                dropdownColor: Colors.white,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.8),
                  labelText: "Şehir seçin",
                  labelStyle: const TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _cities
                    .map((city) => DropdownMenuItem(
                          value: city,
                          child: Text(city),
                        ))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedCity = val;
                  });
                  _getWeather();
                },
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
