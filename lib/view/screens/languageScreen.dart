import 'package:flutter/material.dart';

class LanguageContent extends StatelessWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageChanged;

  const LanguageContent({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Language',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF07BBBB),
            ),
          ),
          const SizedBox(height: 20),
          _buildLanguageTile('العربية', 'ar'),
          _buildLanguageTile('English', 'en'),
          const SizedBox(height: 20),
          const Text(
            'Change the application language according to your preferences. The change will be applied immediately to all screens.',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(String languageName, String languageCode) {
    return RadioListTile<String>(
      title: Text(languageName),
      value: languageCode,
      groupValue: currentLanguage,
      onChanged: (value) {
        if (value != null) {
          onLanguageChanged(value);
        }
      },
      activeColor: Colors.teal,
    );
  }
}