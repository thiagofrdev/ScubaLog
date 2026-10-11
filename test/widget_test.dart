import 'package:flutter_test/flutter_test.dart';

import 'package:scubalog/authenticator.dart';
import 'package:scubalog/models/dive.dart';
import 'package:scubalog/models/user.dart';
import 'package:scubalog/state_manager.dart';

void main() {
  // Needed to read the JSON assets (rootBundle) inside the tests
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => appState = StateManager());

  test('Dive.fromJson reads required and optional fields', () {
    final dive = Dive.fromJson({
      'id': 1,
      'location': 'Abrolhos, BA',
      'date': '2026-03-04',
      'maxDepthMeters': 18,
      'bottomTimeMinutes': 42,
      'waterTempCelsius': 25.5,
    }, ownerId: 7);

    expect(dive.maxDepthMeters, 18.0);
    expect(dive.waterTempCelsius, 25.5);
    expect(dive.buddy, isNull);
    expect(dive.image, 'default_dive.jpg');
    expect(dive.ownerId, 7);
    expect(dive.formattedDate, '04/03/2026');
  });

  test('formatNumber hides ".0" and keeps one decimal', () {
    expect(formatNumber(18.0), '18');
    expect(formatNumber(28.5), '28.5');
  });

  test('Authenticator accepts only the right credentials', () async {
    final user = await Authenticator.login('ana@scubalog.com', '123456');
    expect(user?.name, 'Ana Costa');

    expect(await Authenticator.login('ana@scubalog.com', 'wrong'), isNull);
  });

  test('JSON data is loaded and favorites need a logged user', () async {
    await appState.initialize();
    expect(appState.publicDives.length, 8);

    appState.toggleFavorite(101); // guest: nothing happens
    expect(appState.isFavorite(101), isFalse);

    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'));
    expect(appState.myDives.length, 7);
    expect(appState.myDives.first.date, '2026-07-19'); // most recent first

    appState.toggleFavorite(101);
    expect(appState.isFavorite(101), isTrue);

    // Favorites stay during the session, even after logout and login
    appState.logout();
    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'));
    expect(appState.isFavorite(101), isTrue);
  });
}
