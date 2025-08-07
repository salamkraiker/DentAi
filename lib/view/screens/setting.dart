/*
import 'package:flutter/material.dart';

import 'PrivacyContent.dart';
import 'about.dart';
import 'DarkTheme.dart';

class SettingsScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String selectedSettingOption = 'your_profile';
  bool isLoadingProfile = true;
  String? userName;
  String? userEmail;

  @override
  void initState() {
    super.initState();
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      userName = 'Ahmed';
      userEmail = 'ahmed@example.com';
      isLoadingProfile = false;
    });
  }

  Widget buildSettingsSidebar() {
    List<Map<String, String>> options = [
      {'id': 'your_profile', 'label': 'Your Profile'},
      {'id': 'privacy_security', 'label': 'Privacy & Security'},
      {'id': 'dark_theme', 'label': 'Dark Theme'},
      {'id': 'language', 'label': 'Language'},
      {'id': 'about', 'label': 'About'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.all(15.0),
          child: Text(
            'DentAI',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
        ),
        const SizedBox(height: 50),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: options.map((option) {
              bool isSelected = selectedSettingOption == option['id'];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: isSelected
                    ? BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5CE1E6), Color(0xFF1A6B7A)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                )
                    : null,
                child: ListTile(
                  title: Text(
                    option['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      selectedSettingOption = option['id']!;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildSettingsContent() {
    switch (selectedSettingOption) {
      case 'your_profile':
        if (isLoadingProfile) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildProfileContent();
      case 'privacy_security':
        return const PrivacyContent();
      case 'dark_theme':
        return DarkThemeContent(
          isDarkMode: widget.isDarkMode,
          onThemeChanged: widget.onThemeChanged,
        );
      case 'language':
        return const Center(child: Text('Language Content'));
      case 'about':
        return const AboutContent();
      default:
        return const Center(child: Text('Select an option'));
    }
  }

  Widget _buildProfileContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your profile',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 30),
        Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.brown,
              child: Text(
                userName != null && userName!.isNotEmpty
                    ? userName![0].toUpperCase()
                    : '',
                style: const TextStyle(fontSize: 30, color: Colors.white),
              ),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userName ?? 'User Name',
                    style: const TextStyle(fontSize: 18)),
                Text(userEmail ?? 'Email',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 250,
          color: Colors.grey[200],
          child: buildSettingsSidebar(),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: buildSettingsContent(),
          ),
        ),
      ],
    );
  }
}
*/
