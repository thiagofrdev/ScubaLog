import 'models/user.dart';
import 'services.dart';

class Authenticator {
  static Future<User?> login(String email, String password) async {
    final data = await Api.login(email.trim().toLowerCase(), password);
    if (data == null) return null;
    return User(data['id'], data['name'], data['email']);
  }

  static Future<void> logout() async {}
}
