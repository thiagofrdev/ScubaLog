import 'models/user.dart';
import 'services.dart';

/// Login through the "users" web service. The accounts and their passwords
/// (as SHA-256 hashes) are in the database, no longer in the app's code.
class Authenticator {
  /// Returns the user when the credentials are right, or null otherwise.
  /// Throws an exception when the server cannot be reached.
  static Future<User?> login(String email, String password) async {
    final data = await Api.login(email.trim().toLowerCase(), password);
    if (data == null) return null;
    return User(data['id'], data['name'], data['email']);
  }

  /// The server keeps no session, so logging out only forgets the user
  /// in the app (see StateManager.logout).
  static Future<void> logout() async {}
}
