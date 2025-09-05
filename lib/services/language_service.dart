import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String _languageKey = 'app_language';

  // اللغة الحالية (افتراضي: English)
  static String currentLanguage = 'English';

  // تحميل اللغة من التخزين المحلي عند بدء التطبيق
  static Future<void> loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    currentLanguage = prefs.getString(_languageKey) ?? 'English';
  }

  // تعيين اللغة وحفظها
  static Future<void> setLanguage(String language) async {
    currentLanguage = language;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
  }
}
