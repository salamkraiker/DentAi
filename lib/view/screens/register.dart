import 'package:flutter/material.dart';
import 'package:untitled/view/screens/login.dart';

class DentalRegisterScreen extends StatelessWidget {
  const DentalRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // الصورة كخلفية تغطي الشاشة بالكامل
          Positioned.fill(
            child: Image.asset(
              "lib/assets/images/robot.jpg",
              fit: BoxFit.cover,
            ),
          ),
          // طبقة تغطية شفافة
          Container(color: Colors.black.withOpacity(0.3)),

          // واجهة تسجيل الدخول
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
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
                    // Logo and title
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
                    const Text(
                      'DENTAL AI PRO',
                      style: TextStyle(
                        color: Color(0xFF1A6B7A),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInputField(
                      icon: Icons.person,
                      hint: 'Full Name',
                      obscureText: false,
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      icon: Icons.phone,
                      hint: 'Phone Number',
                      obscureText: false,
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      icon: Icons.email_outlined,
                      hint: 'Email',
                      obscureText: false,
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      icon: Icons.lock_outline,
                      hint: 'Password',
                      obscureText: true,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Navigate to Register Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const DentalLoginScreen()),
                        );
                      },
                      icon: const Icon(
                        Icons.app_registration,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Register',
                        style: TextStyle(color: Colors.white),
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
                            // Navigate to Login Screen
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.login, size: 14),
                          label: const Text("Log In"),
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
}) {
  return TextField(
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
