import 'models/user.dart';

/// Mocked authentication: the accounts are hardcoded (there is no back-end yet).
class Authenticator {
  static final List<Map<String, dynamic>> _accounts = [
    {'id': 1, 'name': 'Ana Costa', 'email': 'ana@scubalog.com', 'password': '123456'},
    {'id': 2, 'name': 'Bruno Lima', 'email': 'bruno@scubalog.com', 'password': '123456'},
  ];

  /// Returns the user when the credentials are right, or null otherwise.
  static Future<User?> login(String email, String password) async {
    // Simulates the time a real server would take to answer
    await Future.delayed(const Duration(seconds: 1));

    for (final account in _accounts) {
      if (account['email'] == email.trim().toLowerCase() &&
          account['password'] == password) {
        return User(account['id'], account['name'], account['email']);
      }
    }
    return null;
  }

  static Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
