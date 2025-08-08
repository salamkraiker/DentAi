import 'package:flutter/material.dart';

class AboutContent extends StatelessWidget {
  const AboutContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'About DentAI',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF07BBBB)),
          ),
          SizedBox(height: 20),
          Text(
            'DentAI is an innovative application that leverages the power of Artificial Intelligence '
                'to assist dentists and patients in detecting dental issues quickly and accurately. '
                'Our goal is to enhance dental care by providing fast and reliable diagnostics.',
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 20),
          Text(
            'Developed by:  DentAI Team',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
          ),
          SizedBox(height: 20),
          Text(
            'Contact Us:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('Email: support@dentai.com'),
          SizedBox(height: 4),
          Text('Website: www.dentai.com'),
          SizedBox(height: 20),
          Text(
            '© 2025 DentAI. All rights reserved.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
