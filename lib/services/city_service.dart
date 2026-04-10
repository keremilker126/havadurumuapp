import 'dart:convert';
import 'package:http/http.dart' as http;

class CityService {
  Future<Map<String, double>> getCoordinates(String city) async {
    final response = await http.get(
      Uri.parse("https://geocoding-api.open-meteo.com/v1/search?name=$city&count=1&language=tr&format=json"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['results'] != null && data['results'].isNotEmpty) {
        final result = data['results'][0];
        return {
          "latitude": result['latitude'],
          "longitude": result['longitude'],
        };
      } else {
        throw Exception("Şehir bulunamadı");
      }
    } else {
      throw Exception("Koordinatlar alınamadı");
    }
  }
}
