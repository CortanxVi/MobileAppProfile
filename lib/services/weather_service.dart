import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobilekakkak/models/weather_model.dart';

class WeatherService {
  // ใส่ API Key ที่ได้จากการสมัคร
  static const String apiKey =
      '23e161a671b6e6840be1dbfdfa9af340'; // ← เปลี่ยนตรงนี้!
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  // ดึงข้อมูลสภาพอากาศตามชื่อเมือง
  Future<WeatherModel> getWeatherByCity(String cityName) async {
    try {
      // สร้าง URL พร้อม query parameters
      final url = Uri.parse(
        '$baseUrl/weather?q=$cityName&appid=$apiKey&units=metric',
      );

      print('Calling API: $url'); // Debug

      // เรียก API
      final response = await http.get(url);

      print('Status Code: ${response.statusCode}'); // Debug
      print('Response Body: ${response.body}'); // Debug

      // ตรวจสอบ status code
      if (response.statusCode == 200) {
        // แปลง JSON string เป็น Map
        final data = json.decode(response.body);

        // แปลง Map เป็น WeatherModel
        return WeatherModel.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('City not found');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      } else {
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ดึงข้อมูลสภาพอากาศตาม GPS (latitude, longitude)
  Future<WeatherModel> getWeatherByLocation(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Failed to load weather');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ดึง URL ของไอคอนสภาพอากาศ
  String getIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
}
