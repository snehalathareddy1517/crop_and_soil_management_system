import 'package:flutter/material.dart';
import 'translations.dart';
import 'api_constants.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'main.dart';

class FarmLogScreen extends StatefulWidget {
  final String cropName;
  final LocationData? locationData;
  const FarmLogScreen({super.key, required this.cropName, this.locationData});

  @override
  State<FarmLogScreen> createState() => _FarmLogScreenState();
}

class _FarmLogScreenState extends State<FarmLogScreen> {
  DateTime? _suggestedDate;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _getBestDate();
  }

  Future<void> _getBestDate() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _suggestedDate = DateTime.now().add(const Duration(days: 2));
    });
  }

  Future<void> _confirm() async {
    setState(() => _confirmed = true);
    // Schedule Notification
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'farm_channel',
          'Farm Alerts',
          importance: Importance.max,
          priority: Priority.high,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      'Planting Confirmed!',
      'Time to plant ${tr(widget.cropName)}!',
      details,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${tr(widget.cropName)} Log")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.green[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('confirm_planting_date'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_suggestedDate == null)
                    const CircularProgressIndicator()
                  else ...[
                    Text(
                      "${tr('good_day_to_plant')} ${_suggestedDate.toString().split(' ')[0]}",
                    ),
                    const SizedBox(height: 10),
                    if (!_confirmed)
                      ElevatedButton(
                        onPressed: _confirm,
                        child: Text(tr('confirm_this_date')),
                      )
                    else
                      const Chip(
                        label: Text("✅ Alarm Set"),
                        backgroundColor: Colors.greenAccent,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
