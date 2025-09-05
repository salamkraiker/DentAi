import 'package:flutter/material.dart';

class LanguageContent extends StatefulWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageChanged;

  const LanguageContent({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
  });

  @override
  State<LanguageContent> createState() => _LanguageContentState();
}

class _LanguageContentState extends State<LanguageContent> {
  late String currentLanguage;

  @override
  void initState() {
    super.initState();
    currentLanguage = widget.currentLanguage;
  }

  void _changeLanguage(String languageCode) {
    setState(() {
      currentLanguage = languageCode;
    });
    widget.onLanguageChanged(languageCode);
  }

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
          _changeLanguage(value);
        }
      },
      activeColor: Colors.teal,
    );
  }
}
