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
  List<Map<String, dynamic>> _hourlyForecast = [];
  bool _isLoading = true;
  String? _errorMessage;

  final String apiKey = '37da1820467b4c7a9b48510b17b8e82c';

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final unitParam = _unit == 'C' ? 'metric' : 'imperial';
      
      // Fetch current weather
      final currentUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$_location&appid=$apiKey&units=$unitParam',
      );
      final currentResponse = await http.get(currentUrl).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      // Fetch 5-day forecast (includes hourly data)
      final forecastUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$_location&appid=$apiKey&units=$unitParam',
      );
      final forecastResponse = await http.get(forecastUrl).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      if (currentResponse.statusCode == 200 && forecastResponse.statusCode == 200) {
        final currentData = json.decode(currentResponse.body);
        final forecastData = json.decode(forecastResponse.body);
        
        if (mounted) {
          setState(() {
            _temperature = currentData['main']['temp'].toDouble();
            _description = currentData['weather'][0]['description'];
            _icon = currentData['weather'][0]['icon'];
            
            // Get next 4 hourly forecasts
            _hourlyForecast = [];
            for (int i = 0; i < 4 && i < forecastData['list'].length; i++) {
              final item = forecastData['list'][i];
              final dateTime = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
              _hourlyForecast.add({
                'time': '${dateTime.hour.toString().padLeft(2, '0')}:00',
                'temp': item['main']['temp'].toDouble(),
                'icon': item['weather'][0]['icon'],
              });
            }
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'Failed to load weather data (${currentResponse.statusCode})';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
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
    // Temperature is already in the correct unit from API
    double displayTemp = _temperature;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(color: Colors.blue),
                  SizedBox(height: 16),
                  Text(
                    'Loading weather data...',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 60,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: fetchWeather,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Center(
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
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.cloud,
                        size: 100,
                        color: Colors.yellow,
                      );
                    },
                  )
                else
                  const Icon(Icons.cloud, size: 100, color: Colors.yellow),

                const SizedBox(height: 16),

                // Real hourly forecast widgets
                if (_hourlyForecast.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _hourlyForecast.map((forecast) =>
                      WeatherHourWidget(
                        time: forecast['time'],
                        temp: '${forecast['temp'].toStringAsFixed(0)}°$_unit',
                        icon: forecast['icon'],
                      )
                    ).toList(),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Loading forecast...',
                      style: TextStyle(color: Colors.white70),
                    ),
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
  final String? icon;

  const WeatherHourWidget({
    super.key, 
    required this.time, 
    required this.temp,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(time, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        if (icon != null)
          Image.network(
            'https://openweathermap.org/img/wn/$icon.png',
            width: 32,
            height: 32,
            errorBuilder: (context, error, stackTrace) => 
              const Icon(Icons.cloud, color: Colors.white, size: 20),
          )
        else
          const Icon(Icons.cloud, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(temp, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
