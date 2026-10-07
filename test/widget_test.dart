import 'package:flutter_test/flutter_test.dart';

import 'package:scubalog/authenticator.dart';
import 'package:scubalog/models/dive.dart';
import 'package:scubalog/models/user.dart';
import 'package:scubalog/state_manager.dart';
import 'package:scubalog/translations.dart';
import 'package:scubalog/units.dart';

void main() {
  // Needed to read the JSON assets (rootBundle) inside the tests
  TestWidgetsFlutterBinding.ensureInitialized();

  // tr() and the formatters read the language from the global appState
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
  });

  test('Dates follow the language', () {
    expect(formatDate('2026-03-04'), '04/03/2026');

    appState.setLanguage(AppLanguage.en);
    expect(formatDate('2026-03-04'), '03/04/2026');
  });

  test('Numbers use a decimal dot and hide ".0"', () {
    expect(formatNumber(18.0), '18');
    expect(formatNumber(28.5), '28.5');
    expect(formatDecimal(16), '16.0');
  });

  test('Units are converted only in the imperial system', () {
    expect(formatLength(18), '18 m');
    expect(formatTemperature(27), '27 °C');
    expect(formatPressure(200), '200 bar');

    appState.setUnitSystem(UnitSystem.imperial);
    expect(formatLength(18), '59.1 ft');
    expect(formatTemperature(27), '80.6 °F');
    expect(formatWeight(6), '13.2 lb');
    expect(formatPressure(200), '2901 psi');
    expect(formatTankSize(12), '12 L');
  });

  test('tr() translates, fills values and translates JSON codes', () {
    expect(tr('logout'), 'Sair');
    expect(tr('byDiver', {'name': 'Ana'}), 'por Ana');
    expect(trValue('sea', 'Calm'), 'Calmo');
    expect(trValue('gas', 'Nitrox 32'), 'Nitrox 32');

    appState.setLanguage(AppLanguage.es);
    expect(tr('logout'), 'Salir');
  });

  test('Every language has the same keys', () {
    final portugueseKeys = translationKeys(AppLanguage.pt);
    for (final language in AppLanguage.values) {
      expect(translationKeys(language), portugueseKeys, reason: '$language');
    }
  });

  test('Imperial values typed in the form go back to metric', () {
    appState.setUnitSystem(UnitSystem.imperial);
    expect(lengthFromDisplay(lengthToDisplay(21.5)), 21.5);
    expect(temperatureFromDisplay(80.6), 27.0);
    expect(weightFromDisplay(weightToDisplay(6)), 6.0);
    expect(pressureFromDisplay(2901), 200);
  });

  test('Add, update and delete a dive (only in memory)', () async {
    await appState.initialize(); // reads the JSON files from the assets
    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'));
    final before = appState.myDives.length;

    final newDive = Dive(
      id: appState.nextDiveId(),
      location: 'Ilha Grande, RJ',
      date: '2026-10-04',
      maxDepthMeters: 15,
      bottomTimeMinutes: 40,
      ownerId: 1,
    );
    expect(newDive.id, 109); // biggest id in the JSON files is 108 (public)

    appState.addDive(newDive);
    expect(appState.myDives.length, before + 1);
    expect(appState.myDives.first.location, 'Ilha Grande, RJ'); // newest

    appState.updateDive(Dive(
      id: newDive.id,
      location: 'Ilha Grande, RJ',
      date: '2026-10-04',
      maxDepthMeters: 15,
      bottomTimeMinutes: 55,
      ownerId: 1,
    ));
    expect(appState.myDives.first.bottomTimeMinutes, 55);

    appState.toggleFavorite(newDive.id);
    appState.deleteDive(newDive);
    expect(appState.myDives.length, before);
    expect(appState.isFavorite(newDive.id), isFalse);
  });

  test('Android back button returns like the back arrow', () {
    appState.showLogin();
    appState.goBack();
    expect(appState.display, InDisplay.explore);

    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'));
    appState.showDetails(1, InDisplay.myLogbook);
    appState.goBack();
    expect(appState.display, InDisplay.myLogbook); // where the details came from

    appState.showStatistics();
    appState.goBack();
    expect(appState.display, InDisplay.explore);
  });

  test('Favorites filter is turned off on logout', () {
    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'));
    appState.setOnlyFavorites(true);
    appState.logout();
    expect(appState.onlyFavorites, isFalse);
  });

  test('Authenticator accepts only the right credentials', () async {
    final user = await Authenticator.login('ana@scubalog.com', '123456');
    expect(user?.name, 'Ana Costa');

    expect(await Authenticator.login('ana@scubalog.com', 'wrong'), isNull);
  });
}
