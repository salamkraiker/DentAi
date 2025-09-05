import 'package:flutter/material.dart';
import '../../assets/l10n/app_localizations.dart';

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
          Text(
            AppLocalizations.of(context)!.translate('dark_theme'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF07BBBB),
            ),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: Text(AppLocalizations.of(context)!.translate('enable_dark_mode')),
            value: isDarkMode,
            onChanged: onThemeChanged,
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('dark_theme_description'),
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}