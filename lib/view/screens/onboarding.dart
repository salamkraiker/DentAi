import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled/view/screens/login.dart';
import '../../services/language_service.dart';
import '../../assets/l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  final Function(String)? onLanguageChanged; // دالة تغيير اللغة
  const OnboardingScreen({super.key, this.onLanguageChanged});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  late List<Map<String, String>> onboardingData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final t = AppLocalizations.of(context)!;

    onboardingData = [
      {
        "image": "lib/assets/images/robot.jpg",
        "title": t.translate("onboarding_title_1"),
        "subtitle": t.translate("onboarding_subtitle_1"),
      },
      {
        "image": "lib/assets/images/ai_tooth.jpg",
        "title": t.translate("onboarding_title_2"),
        "subtitle": t.translate("onboarding_subtitle_2"),
      },
      {
        "image": "lib/assets/images/data_security.jpg",
        "title": t.translate("onboarding_title_3"),
        "subtitle": t.translate("onboarding_subtitle_3"),
      },
    ];
  }

  // دالة تغيير اللغة
  Future<void> _selectLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', code);
    LanguageService.setLanguage(code);

    // إعادة بناء الشاشة لتطبيق اللغة الجديدة
    setState(() {
      final t = AppLocalizations.of(context)!;
      onboardingData = [
        {
          "image": "lib/assets/images/robot.jpg",
          "title": t.translate("onboarding_title_1"),
          "subtitle": t.translate("onboarding_subtitle_1"),
        },
        {
          "image": "lib/assets/images/ai_tooth.jpg",
          "title": t.translate("onboarding_title_2"),
          "subtitle": t.translate("onboarding_subtitle_2"),
        },
        {
          "image": "lib/assets/images/data_security.jpg",
          "title": t.translate("onboarding_title_3"),
          "subtitle": t.translate("onboarding_subtitle_3"),
        },
      ];
    });

    // إعلام الأب بتغيير اللغة إذا كانت الدالة متوفرة
    if (widget.onLanguageChanged != null) {
      widget.onLanguageChanged!(code);
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DentalLoginScreen(
          onLanguageChanged: widget.onLanguageChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: onboardingData.length,
            itemBuilder: (_, index) {
              final item = onboardingData[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFB2EBF2), Color(0xFFE0F7FA)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          item["image"]!,
                          height: 250,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      item["title"]!,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00796B),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      item["subtitle"]!,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),

          // زر تغيير اللغة
          Positioned(
            top: 40,
            right: 20,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.language, color: Colors.black87),
              onSelected: _selectLanguage, // استخدام الدالة الجديدة مباشرة
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'en',
                  child: Text(AppLocalizations.of(context)!.translate('english')),
                ),
                PopupMenuItem(
                  value: 'ar',
                  child: Text(AppLocalizations.of(context)!.translate('arabic')),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    onboardingData.length,
                        (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      height: 10,
                      width: _currentPage == index ? 24 : 10,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? const Color(0xFF00796B)
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _goToLogin,
                      child: Text(
                        t.translate("skip"),
                        style: const TextStyle(color: Color(0xFF00796B)),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (_currentPage == onboardingData.length - 1) {
                          _goToLogin();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 8,
                        shadowColor: Colors.tealAccent,
                      ),
                      child: Text(
                        _currentPage == onboardingData.length - 1
                            ? t.translate("get_started")
                            : t.translate("next"),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}