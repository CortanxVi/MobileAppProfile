import 'package:flutter/material.dart';
import 'package:mobilekakkak/models/weather_model.dart';
import 'package:mobilekakkak/services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  WeatherModel? weather;
  bool isLoading = false;
  String? errorMessage;

  // ฟังก์ชันค้นหาสภาพอากาศ
  Future<void> _searchWeather() async {
    if (_cityController.text.trim().isEmpty) {
      setState(() {
        errorMessage = 'Please enter city name';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      weather = null;
    });

    try {
      final result = await _weatherService.getWeatherByCity(
        _cityController.text.trim(),
      );

      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, const Color(0xFF1a0000), Colors.black],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Header
                const Text(
                  'WEATHER TRACKER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),

                Container(
                  height: 3,
                  width: 150,
                  color: Colors.red,
                  margin: const EdgeInsets.symmetric(vertical: 20),
                ),

                // Search Box
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _cityController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'ENTER CITY NAME',
                      hintStyle: TextStyle(
                        color: Colors.red.withOpacity(0.5),
                        letterSpacing: 2,
                      ),
                      filled: true,
                      fillColor: Colors.black,
                      border: InputBorder.none,
                      prefixIcon: const Icon(Icons.search, color: Colors.red),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: () => _cityController.clear(),
                      ),
                    ),
                    onSubmitted: (_) => _searchWeather(),
                  ),
                ),

                const SizedBox(height: 20),

                // Search Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _searchWeather,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'SEARCH',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 30),

                // Error Message
                if (errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Weather Info
                if (weather != null) ...[
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.red, width: 2),
                      color: const Color(0xFF1a0000),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // City Name
                        Text(
                          weather!.cityName.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Weather Icon
                        Image.network(
                          _weatherService.getIconUrl(weather!.icon),
                          width: 100,
                          height: 100,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.cloud,
                              size: 100,
                              color: Colors.red,
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Temperature
                        Text(
                          '${weather!.temperature.round()}°C',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 64,
                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        // Description
                        Text(
                          weather!.description.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 18,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Details
                        _buildDetailRow(
                          'FEELS LIKE',
                          '${weather!.feelsLike.round()}°C',
                        ),
                        const SizedBox(height: 12),
                        _buildDetailRow('HUMIDITY', '${weather!.humidity}%'),
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          'WIND SPEED',
                          '${weather!.windSpeed} m/s',
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                // Quick Cities
                const Text(
                  'QUICK ACCESS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildCityChip('Bangkok'),
                    _buildCityChip('Tokyo'),
                    _buildCityChip('London'),
                    _buildCityChip('New York'),
                    _buildCityChip('Paris'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
            letterSpacing: 1,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCityChip(String city) {
    return InkWell(
      onTap: () {
        _cityController.text = city;
        _searchWeather();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red, width: 2),
          color: Colors.black,
        ),
        child: Text(
          city.toUpperCase(),
          style: const TextStyle(
            color: Colors.red,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
