import 'package:flutter/material.dart';
import 'package:untitled/view/screens/home.dart';
import 'package:untitled/view/screens/register.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../assets/l10n/app_localizations.dart';
import '../../services/api_service.dart';

class DentalLoginScreen extends StatefulWidget {
  final Function(String)? onLanguageChanged; // ✅ إضافة لتغيير اللغة
  const DentalLoginScreen({super.key, this.onLanguageChanged});

  @override
  State<DentalLoginScreen> createState() => _DentalLoginScreenState();
}

class _DentalLoginScreenState extends State<DentalLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // للوصول للترجمة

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
                              child: Icon(Icons.medical_services,
                                  color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      t.translate('app_name'),
                      style: const TextStyle(
                        color: Color(0xFF1A6B7A),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInputField(
                      controller: _emailController,
                      icon: Icons.email_outlined,
                      hint: t.translate('email'),
                      obscureText: false,
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      controller: _passwordController,
                      icon: Icons.lock_outline,
                      hint: t.translate('password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final email = _emailController.text.trim();
                        final password = _passwordController.text;

                        try {
                          final response =
                          await ApiService.login(email, password);
                          if (!context.mounted) return;

                          final token = response['token'];
                          print('Token from UI after login: $token');

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HomeScreen(
                                isDarkMode: false,
                                onThemeChanged: (bool _) {},
                                onLanguageChanged: widget.onLanguageChanged ?? (String value) {},
                              ),
                            ),
                          );
                        } catch (e) {
                          print('Login error: $e');
                          if (!context.mounted) return;

                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(t.translate('login_failed')),
                              content: Text(t.translate('login_error_msg')),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(t.translate('ok')),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.login,
                        color: Colors.white,
                      ),
                      label: Text(
                        t.translate('login'),
                        style: const TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A6B7A),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 23),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle:
                        const TextStyle(fontWeight: FontWeight.w600),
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DentalRegisterScreen(
                                  onLanguageChanged: widget.onLanguageChanged,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.person_add_alt, size: 14),
                          label: Text(t.translate('create_account')),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            // forgot password logic here
                          },
                          icon: const Icon(Icons.vpn_key, size: 14),
                          label: Text(t.translate('forgot_password')),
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
  required TextEditingController controller,
  required IconData icon,
  required String hint,
  required bool obscureText,
}) {
  return TextField(
    controller: controller,
    obscureText: obscureText,
    style: const TextStyle(color: Colors.black),
    decoration: InputDecoration(
      prefixIcon: Icon(icon, color: Color(0xFF1A6B7A)),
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
//git remote add origin https://github.com/mayagrita/back_end_Dentproject.git
