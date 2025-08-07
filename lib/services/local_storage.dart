// web_local_storage.dart
import 'dart:html' as html;

class WebLocalStorage {
  static void saveToken(String token) {
    print('Saving token to localStorage: $token');
    html.window.localStorage['auth_token'] = token;
  }

  static String? getToken() {
    final token = html.window.localStorage['auth_token'];
    print('Read token from localStorage: $token');
    return token;
  }

  static void deleteToken() {
    print('Deleting token from localStorage');
    html.window.localStorage.remove('auth_token');
  }
}
