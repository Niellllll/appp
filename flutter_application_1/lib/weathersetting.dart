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
  String? country;
  String? province;
  String? city;
  String? barangay;
  String? unit;

  double? _temperature;
  String? _description;

  final String apiKey =
      "37da1820467b4c7a9b48510b17b8e82c"; // ✅ OpenWeatherMap key

  // --- Sample Static Data ---
  final Map<String, List<String>> countryProvinces = {
    'Philippines': ['Tarlac', 'Pampanga', 'Bulacan'],
    'Japan': ['Tokyo', 'Osaka', 'Kyoto'],
  };

  final Map<String, List<String>> provinceCities = {
    'Tarlac': ['Capas', 'Tarlac City', 'Concepcion'],
    'Pampanga': ['San Fernando', 'Angeles', 'Mabalacat'],
    'Tokyo': ['Shibuya', 'Shinjuku'],
    'Osaka': ['Sakai', 'Higashiōsaka'],
  };

  final Map<String, List<String>> cityBarangays = {
    'Capas': ['Cutcut', 'O\'Donnell', 'Cubcub'],
    'Tarlac City': ['San Vicente', 'San Roque'],
    'Concepcion': ['San Jose', 'Malupa'],
    'San Fernando': ['Dolores', 'Santo Rosario'],
  };

  @override
  void initState() {
    super.initState();
    country = null;
    province = null;
    city = widget.initialLocation;
    barangay = null;
    unit = widget.initialUnit;
  }

  Future<void> fetchWeather(String city) async {
    final unitParam = unit == 'C' ? 'metric' : 'imperial';
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=$unitParam',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _temperature = data['main']['temp']?.toDouble();
        _description = data['weather'][0]['description'];
      });
    } else {
      setState(() {
        _description = 'Weather not found';
        _temperature = null;
      });
    }
  }

  Widget buildDropdown(
    String hint,
    List<String> items,
    String? value,
    void Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.black,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue),
        ),
      ),
      value: value,
      items: items
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e, style: const TextStyle(color: Colors.white)),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              Navigator.pop(context, {'location': city, 'unit': unit});
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            buildDropdown(
              "Select a Country",
              countryProvinces.keys.toList(),
              country,
              (val) {
                setState(() {
                  country = val;
                  province = null;
                  city = null;
                  barangay = null;
                });
              },
            ),
            const SizedBox(height: 10),
            buildDropdown(
              "Select a Province",
              country != null ? countryProvinces[country]! : [],
              province,
              (val) {
                setState(() {
                  province = val;
                  city = null;
                  barangay = null;
                });
              },
            ),
            const SizedBox(height: 10),
            buildDropdown(
              "Select a City",
              province != null ? provinceCities[province]! : [],
              city,
              (val) {
                setState(() {
                  city = val;
                  barangay = null;
                });
                if (val != null) fetchWeather(val);
              },
            ),
            const SizedBox(height: 10),
            buildDropdown(
              "Select a Barangay",
              city != null ? cityBarangays[city] ?? [] : [],
              barangay,
              (val) {
                setState(() {
                  barangay = val;
                });
              },
            ),
            const SizedBox(height: 20),
            if (_temperature != null && _description != null)
              Column(
                children: [
                  Text(
                    _description!,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  Text(
                    "${_temperature!.toStringAsFixed(1)}°${unit!}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
