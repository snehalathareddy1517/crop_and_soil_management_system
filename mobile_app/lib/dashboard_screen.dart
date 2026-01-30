import 'package:flutter/material.dart';
import 'app_screens.dart';
import 'farm_log_screen.dart';
import 'disease_screens.dart';
import 'translations.dart';
import 'app_state.dart';
import 'package:location/location.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<String> soilTypes = [
    'soil_alluvial',
    'soil_black',
    'soil_red',
    'soil_laterite',
    'soil_arid',
    'soil_others',
  ];
  final List<String> cropDurations = ['4_months', '6_months', '12_months'];

  String? selectedSoilType;
  String? selectedDuration;
  String? _currentCropInLog;
  bool _locationLoading = false;
  LocationData? _locationData;

  Future<void> _getLocation() async {
    setState(() => _locationLoading = true);
    Location location = Location();

    bool _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        setState(() => _locationLoading = false);
        return;
      }
    }

    PermissionStatus _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        setState(() => _locationLoading = false);
        return;
      }
    }

    _locationData = await location.getLocation();
    setState(() => _locationLoading = false);
  }

  void _navigateToCropSuggestions() async {
    if (selectedSoilType == null || selectedDuration == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr('select_all_fields'))));
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CropResultsScreen(
          soilTypeKey: selectedSoilType!,
          durationKey: selectedDuration!,
        ),
      ),
    );

    if (result != null) {
      setState(() => _currentCropInLog = result);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              FarmLogScreen(cropName: result, locationData: _locationData),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppState.localeNotifier,
      builder: (context, locale, child) {
        return Scaffold(
          appBar: AppBar(title: Text(tr('kisan_sarathi'))),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location & Weather Header
                _buildHeaderCard(),
                const SizedBox(height: 20),

                // Crop Planning Section
                Text(
                  tr('new_crop_planning'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 10),
                _buildPlanningCard(),

                const SizedBox(height: 20),
                Text(
                  tr('quick_actions'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 10),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    _buildGridCard(
                      tr('detect_disease'),
                      Icons.center_focus_strong,
                      Colors.red,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CameraScreen()),
                      ),
                    ),
                    _buildGridCard(
                      tr('farm_log'),
                      Icons.history_edu,
                      Colors.blue,
                      _currentCropInLog != null
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FarmLogScreen(
                                  cropName: _currentCropInLog!,
                                  locationData: _locationData,
                                ),
                              ),
                            )
                          : () => ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(tr('log_empty'))),
                            ),
                    ),
                    _buildGridCard(
                      tr('guides'),
                      Icons.menu_book,
                      Colors.brown,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GuidelinesScreen(),
                        ),
                      ),
                    ),
                    _buildGridCard(
                      tr('helpline'),
                      Icons.phone_in_talk,
                      Colors.green,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GuidelinesScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade400],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('welcome_farmer'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _locationData != null
                    ? tr('location_active')
                    : tr('enable_location'),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
          if (_locationData == null)
            _locationLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : IconButton(
                    icon: const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: _getLocation,
                  )
          else
            IconButton(
              icon: const Icon(Icons.wb_sunny, color: Colors.yellow, size: 35),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      WeatherDetailsScreen(locationData: _locationData),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlanningCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: tr('select_soil'),
                border: const OutlineInputBorder(),
              ),
              value: selectedSoilType,
              items: soilTypes
                  .map((s) => DropdownMenuItem(value: s, child: Text(tr(s))))
                  .toList(),
              onChanged: (v) => setState(() => selectedSoilType = v),
            ),
            const SizedBox(height: 16),
            // ---Crop Duration---
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: tr('select_duration'),
                border: const OutlineInputBorder(),
              ),
              value: selectedDuration,
              items: cropDurations
                  .map((d) => DropdownMenuItem(value: d, child: Text(tr(d))))
                  .toList(),
              onChanged: (v) => setState(() => selectedDuration = v),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _navigateToCropSuggestions,
                child: Text(tr('get_suggestions')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
