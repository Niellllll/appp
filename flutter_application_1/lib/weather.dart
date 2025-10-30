import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'weathersetting.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  String _location = 'Capas';
  String _unit = 'C'; // Celsius or Fahrenheit
  double _temperature = 0;
  String _description = '';
  String _icon = '';

  final String apiKey = '37da1820467b4c7a9b48510b17b8e82c';

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$_location&appid=$apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _temperature = data['main']['temp'].toDouble();
          _description = data['weather'][0]['description'];
          _icon = data['weather'][0]['icon'];
        });
      } else {
        print('Failed to load weather data');
      }
    } catch (e) {
      print('Error fetching weather: $e');
    }
  }

  Future<void> _openSettings() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SettingsPage(initialLocation: _location, initialUnit: _unit),
      ),
    );

    if (result != null && result is Map) {
      setState(() {
        _location = result['location'] ?? _location;
        _unit = result['unit'] ?? _unit;
      });
      fetchWeather(); // Refresh weather when user changes location
    }
  }

  @override
  Widget build(BuildContext context) {
    // Convert to Fahrenheit if needed
    double displayTemp = _unit == 'C'
        ? _temperature
        : (_temperature * 9 / 5) + 32;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Temperature + Location + Settings icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${displayTemp.toStringAsFixed(1)}°$_unit',
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _location,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.settings,
                                  color: Colors.white,
                                ),
                                onPressed: _openSettings,
                                iconSize: 20,
                              ),
                            ],
                          ),
                          Text(
                            _description.isNotEmpty
                                ? _description[0].toUpperCase() +
                                      _description.substring(1)
                                : 'Loading...',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Weather icon from API
                if (_icon.isNotEmpty)
                  Image.network(
                    'https://openweathermap.org/img/wn/$_icon@4x.png',
                    width: 120,
                    height: 120,
                  )
                else
                  const Icon(Icons.cloud, size: 100, color: Colors.yellow),

                const SizedBox(height: 16),

                // Placeholder hourly widgets
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    WeatherHourWidget(time: '13:00', temp: '23°'),
                    WeatherHourWidget(time: '14:00', temp: '25°'),
                    WeatherHourWidget(time: '15:00', temp: '27°'),
                    WeatherHourWidget(time: '16:00', temp: '28°'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WeatherHourWidget extends StatelessWidget {
  final String time;
  final String temp;

  const WeatherHourWidget({super.key, required this.time, required this.temp});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(time, style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 4),
        Text(temp, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
