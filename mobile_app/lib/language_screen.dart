import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'app_state.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  void _onLanguageSelected(BuildContext context, String locale) {
    AppState.changeLocale(locale);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const DashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Language')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildLanguageTile(context, 'English', 'English', 'en'),
          _buildLanguageTile(context, 'हिन्दी', 'Hindi', 'hi'),
          _buildLanguageTile(context, 'ಕನ್ನಡ', 'Kannada', 'kn'),
          _buildLanguageTile(context, 'తెలుగు', 'Telugu', 'te'),
          _buildLanguageTile(context, 'தமிழ்', 'Tamil', 'ta'),
          _buildLanguageTile(context, 'മലയാളം', 'Malayalam', 'ml'),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    String nativeName,
    String englishName,
    String locale,
  ) {
    return Card(
      child: ListTile(
        title: Text(
          nativeName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(englishName),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _onLanguageSelected(context, locale),
      ),
    );
  }
}
