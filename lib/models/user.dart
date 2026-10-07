/// A logged user. The password is not stored here, only in the Authenticator.
class User {
  final int _id;
  final String _name;
  final String _email;

  User(this._id, this._name, this._email);

  int get id => _id;
  String get name => _name;
  String get email => _email;
}
