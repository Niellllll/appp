import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SettingsPage extends StatefulWidget {
  final String initialLocation;
  final String initialUnit;

  const SettingsPage({
    super.key,
    required this.initialLocation,
    required this.initialUnit,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _cityController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _isLoadingWeather = false;
  String? selectedCity;
  String? unit;

  double? _temperature;
  String? _description;
  String? _icon;
  String? _errorMessage;

  final String apiKey = "37da1820467b4c7a9b48510b17b8e82c";

  @override
  void initState() {
    super.initState();
    selectedCity = widget.initialLocation;
    _cityController.text = widget.initialLocation;
    unit = widget.initialUnit;
    fetchWeather(selectedCity!);
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  // Search for cities using OpenWeatherMap Geocoding API
  Future<void> searchCities(String query) async {
    if (query.isEmpty || query.length < 2) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/geo/1.0/direct?q=$query&limit=10&appid=$apiKey',
      );
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Search timeout');
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _searchResults = data.map((item) {
              return {
                'name': item['name'],
                'country': item['country'],
                'state': item['state'] ?? '',
                'lat': item['lat'],
                'lon': item['lon'],
                'displayName': item['state'] != null 
                    ? '${item['name']}, ${item['state']}, ${item['country']}'
                    : '${item['name']}, ${item['country']}',
              };
            }).toList();
            _isSearching = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isSearching = false;
            _searchResults = [];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchResults = [];
        });
      }
      print('Error searching cities: $e');
    }
  }

  Future<void> fetchWeather(String cityName) async {
    setState(() {
      _isLoadingWeather = true;
      _errorMessage = null;
    });

    final unitParam = unit == 'C' ? 'metric' : 'imperial';
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=$unitParam',
    );

    try {
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _temperature = data['main']['temp']?.toDouble();
            _description = data['weather'][0]['description'];
            _icon = data['weather'][0]['icon'];
            _isLoadingWeather = false;
            _errorMessage = null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'Weather not found (${response.statusCode})';
            _temperature = null;
            _icon = null;
            _isLoadingWeather = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _temperature = null;
          _icon = null;
          _isLoadingWeather = false;
        });
      }
      print('Error fetching weather: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text("Weather Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              Navigator.pop(context, {
                'location': selectedCity ?? _cityController.text,
                'unit': unit
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // City Search Field
            const Text(
              "Search for any city worldwide",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _cityController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Enter city name',
                labelStyle: const TextStyle(color: Colors.white70),
                hintText: 'e.g., London, New York, Tokyo',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _cityController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: () {
                          _cityController.clear();
                          setState(() {
                            _searchResults = [];
                          });
                        },
                      )
                    : null,
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              onChanged: (value) {
                searchCities(value);
              },
            ),
            const SizedBox(height: 10),
            
            // Search Results
            if (_isSearching)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: Colors.blue),
                ),
              )
            else if (_searchResults.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 300),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final result = _searchResults[index];
                    return ListTile(
                      title: Text(
                        result['displayName'],
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        'Lat: ${result['lat'].toStringAsFixed(2)}, Lon: ${result['lon'].toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      leading: const Icon(Icons.location_on, color: Colors.blue),
                      onTap: () {
                        setState(() {
                          selectedCity = result['name'];
                          _cityController.text = result['displayName'];
                          _searchResults = [];
                        });
                        fetchWeather(result['name']);
                      },
                    );
                  },
                ),
              ),
            
            const SizedBox(height: 20),
            const Divider(color: Colors.white24),
            const SizedBox(height: 20),
            
            // Unit Selection
            const Text(
              "Temperature Unit",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text(
                      'Celsius (°C)',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: 'C',
                    groupValue: unit,
                    activeColor: Colors.blue,
                    onChanged: (val) {
                      setState(() {
                        unit = val;
                      });
                      if (selectedCity != null) fetchWeather(selectedCity!);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text(
                      'Fahrenheit (°F)',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: 'F',
                    groupValue: unit,
                    activeColor: Colors.blue,
                    onChanged: (val) {
                      setState(() {
                        unit = val;
                      });
                      if (selectedCity != null) fetchWeather(selectedCity!);
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            const Divider(color: Colors.white24),
            const SizedBox(height: 20),
            
            // Weather Preview
            if (_isLoadingWeather)
              Center(
                child: Column(
                  children: const [
                    CircularProgressIndicator(color: Colors.blue),
                    SizedBox(height: 10),
                    Text(
                      'Loading weather...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              )
            else if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red, width: 2),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (selectedCity != null) fetchWeather(selectedCity!);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else if (_temperature != null && _description != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue, width: 2),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Current Weather",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_icon != null)
                      Image.network(
                        'https://openweathermap.org/img/wn/$_icon@2x.png',
                        width: 80,
                        height: 80,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.cloud,
                            size: 80,
                            color: Colors.white70,
                          );
                        },
                      ),
                    Text(
                      _description!.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${_temperature!.toStringAsFixed(1)}°${unit!}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
