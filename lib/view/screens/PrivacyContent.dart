import 'package:flutter/material.dart';
import '../../assets/l10n/app_localizations.dart';

class PrivacyContent extends StatelessWidget {
  const PrivacyContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.translate('privacy_security'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF07BBBB)),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('privacy_content_1'),
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('privacy_content_2'),
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}