import 'package:flutter/material.dart';
import 'package:untitled/view/screens/login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../assets/l10n/app_localizations.dart';

class DentalRegisterScreen extends StatefulWidget {
  final void Function(String)? onLanguageChanged;

  const DentalRegisterScreen({super.key, this.onLanguageChanged});

  @override
  State<DentalRegisterScreen> createState() => _DentalRegisterScreenState();
}

class _DentalRegisterScreenState extends State<DentalRegisterScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> _registerUser() async {
    final loc = AppLocalizations.of(context)!;

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate("please_fill_fields"))),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate("passwords_dont_match"))),
      );
      return;
    }

    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/user_api/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "name": name,
        "phone": phone,
        "email": email,
        "password": password,
        "confirm_password": confirmPassword,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DentalLoginScreen(
            onLanguageChanged: widget.onLanguageChanged,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
            Text('${loc.translate("registration_failed")}: ${response.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "lib/assets/images/robot.jpg",
              fit: BoxFit.cover,
            ),
          ),
          Container(color: Colors.black.withOpacity(0.3)),
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x3307f2f2)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 25,
                    offset: Offset(0, 10),
                  )
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 120,
                      width: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F0),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                                bottomLeft: Radius.circular(40),
                                bottomRight: Radius.circular(40),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                          ),
                          Container(
                            width: 50,
                            height: 50,
                            decoration: const BoxDecoration(
                              color: Color(0xFF5CE1E6),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child:
                              Icon(Icons.medical_services, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      loc.translate('app_name'),
                      style: const TextStyle(
                        color: Color(0xFF1A6B7A),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInputField(
                        icon: Icons.person,
                        hint: loc.translate('full_name'),
                        obscureText: false,
                        controller: nameController),
                    const SizedBox(height: 16),
                    _buildInputField(
                        icon: Icons.phone,
                        hint: loc.translate('phone_number'),
                        obscureText: false,
                        controller: phoneController),
                    const SizedBox(height: 16),
                    _buildInputField(
                        icon: Icons.email,
                        hint: loc.translate('email'),
                        obscureText: false,
                        controller: emailController),
                    const SizedBox(height: 16),
                    _buildInputField(
                        icon: Icons.lock,
                        hint: loc.translate('password'),
                        obscureText: true,
                        controller: passwordController),
                    const SizedBox(height: 16),
                    _buildInputField(
                        icon: Icons.lock_outline,
                        hint: loc.translate('confirm_password'),
                        obscureText: true,
                        controller: confirmPasswordController),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _registerUser,
                      icon: const Icon(
                        Icons.app_registration,
                        color: Colors.white,
                      ),
                      label: Text(
                        loc.translate('register'),
                        style: const TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A6B7A),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 23),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.w600),
                        shadowColor: const Color(0x665CE1E6),
                        elevation: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.login, size: 14),
                          label: Text(loc.translate("login")),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

Widget _buildInputField({
  required IconData icon,
  required String hint,
  required bool obscureText,
  required TextEditingController controller,
}) {
  return TextField(
    controller: controller,
    obscureText: obscureText,
    style: const TextStyle(color: Colors.black),
    decoration: InputDecoration(
      prefixIcon: Icon(icon, color: const Color(0xFF1A6B7A)),
      hintText: hint,
      filled: true,
      fillColor: Colors.transparent,
      hintStyle: const TextStyle(color: Colors.black87),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.black12),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF5CE1E6)),
      ),
    ),
  );
}
