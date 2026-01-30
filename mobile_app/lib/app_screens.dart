import 'package:flutter/material.dart';
import 'translations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'api_constants.dart';
import 'package:location/location.dart';

// --- Weather Screen ---
class WeatherDetailsScreen extends StatefulWidget {
  final LocationData? locationData;
  const WeatherDetailsScreen({super.key, this.locationData});
  @override
  State<WeatherDetailsScreen> createState() => _WeatherDetailsScreenState();
}

class _WeatherDetailsScreenState extends State<WeatherDetailsScreen> {
  late Future<Map<String, dynamic>> _weatherData;

  @override
  void initState() {
    super.initState();
    _weatherData = _fetchWeather();
  }

  Future<Map<String, dynamic>> _fetchWeather() async {
    if (widget.locationData == null) return {'error': true}; // Fallback
    try {
      final res = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/weather?lat=${widget.locationData!.latitude}&lon=${widget.locationData!.longitude}',
        ),
      );
      if (res.statusCode == 200) return json.decode(res.body);
      throw Exception('API Error');
    } catch (e) {
      return {'error': true};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('weather_report'))),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _weatherData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          if (!snapshot.hasData || snapshot.data!['error'] == true) {
            return Center(child: Text(tr('weather_error')));
          }

          var data = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Card(
                  color: Colors.blueAccent,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(
                          data['city_name'] ?? 'Unknown Location',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Icon(Icons.cloud, size: 80, color: Colors.white),
                        Text(
                          '${data['temp']}°C',
                          style: const TextStyle(
                            fontSize: 64,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          data['condition'],
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildInfoCard(
                      Icons.water_drop,
                      '${data['humidity']}%',
                      tr('humidity'),
                    ),
                    const SizedBox(width: 16),
                    _buildInfoCard(
                      Icons.air,
                      '${data['wind_speed']} m/s',
                      tr('wind'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String value, String label) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Colors.blueGrey),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Crop Results Screen  ---
class CropResultsScreen extends StatelessWidget {
  final String soilTypeKey;
  final String durationKey;

  const CropResultsScreen({
    super.key,
    required this.soilTypeKey,
    required this.durationKey,
  });

  @override
  Widget build(BuildContext context) {
    // Database of crops

    Map<String, Map<String, List<String>>> cropDb = {
      'soil_black': {
        '4_months': ['crop_maize', 'crop_wheat'],
        '6_months': ['crop_cotton', 'crop_soybean'],
        '12_months': ['crop_sugarcane'],
      },
      'soil_red': {
        '4_months': ['crop_ragi', 'crop_tomato', 'crop_potato'],
        '6_months': ['crop_groundnut'],
        '12_months': ['crop_coconut'],
      },
      'soil_alluvial': {
        '4_months': ['crop_rice', 'crop_mustard'],
        '6_months': ['crop_wheat'],
        '12_months': ['crop_sugarcane'],
      },
    };

    List<String> suggestions =
        cropDb[soilTypeKey]?[durationKey] ?? ['crop_tomato', 'crop_maize'];

    return Scaffold(
      appBar: AppBar(title: Text(tr('recommendations'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "${tr('showing_crops')} ${tr(durationKey)}",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ...suggestions.map(
            (crop) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(tr(crop)[0])),
                title: Text(
                  tr(crop),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(tr('market_rate_label')),
                trailing: ElevatedButton(
                  onPressed: () => Navigator.pop(context, crop),
                  child: Text(tr('select')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Guidelines Screen  ---
class GuidelinesScreen extends StatelessWidget {
  const GuidelinesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('guides'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGuideSection(tr('helpline'), Icons.support_agent, [
            ListTile(
              leading: const Icon(Icons.call, color: Colors.green),
              title: const Text('Kisan Call Center (Govt)'),
              subtitle: const Text('1800-180-1551'),
              trailing: const Icon(Icons.copy),
            ),
          ]),
          _buildGuideSection(tr('best_practices'), Icons.eco, [
            ListTile(
              title: Text(tr('soil_testing_title')),
              subtitle: Text(tr('soil_testing_desc')),
            ),
            ListTile(
              title: Text(tr('water_mgmt_title')),
              subtitle: Text(tr('water_mgmt_desc')),
            ),
            ListTile(
              title: Text(tr('organic_farming')),
              subtitle: Text(tr('organic_desc')),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildGuideSection(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.green),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}
