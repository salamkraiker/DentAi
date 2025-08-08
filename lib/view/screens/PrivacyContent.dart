import 'package:flutter/material.dart';

class PrivacyContent extends StatelessWidget {
  const PrivacyContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Privacy & Security',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF07BBBB)),
          ),
          SizedBox(height: 20),
          Text(
            '• Your data is stored securely and used only for analysis purposes.\n'
                '• We do not share your information with third parties.\n'
                '• You can request data deletion anytime.\n'
                '• Our application complies with data protection regulations to ensure your privacy.',
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 20),
          Text(
            'For more details, please review our privacy policy on our website.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
