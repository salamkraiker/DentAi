import 'package:flutter/material.dart';

class DarkThemeContent extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const DarkThemeContent({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dark Theme',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF07BBBB),
            ),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text('Enable Dark Mode'),
            value: isDarkMode,
            onChanged: onThemeChanged,
          ),
          const SizedBox(height: 20),
          const Text(
            'Switch between light and dark modes to reduce eye strain and save battery on supported devices.',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
