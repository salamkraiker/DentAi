import 'package:flutter/material.dart';
import '../../assets/l10n/app_localizations.dart';

class AboutContent extends StatelessWidget {
  const AboutContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.translate('about_dentai'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF07BBBB)),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('about_content_1'),
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('developed_by'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('contact_us'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(AppLocalizations.of(context)!.translate('email_contact')),
          const SizedBox(height: 4),
          Text(AppLocalizations.of(context)!.translate('website_contact')),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.translate('copyright'),
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}