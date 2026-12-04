import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:scubalog/authenticator.dart';
import 'package:scubalog/components/lazy_dive_list.dart';
import 'package:scubalog/models/dive.dart';
import 'package:scubalog/models/user.dart';
import 'package:scubalog/services.dart';
import 'package:scubalog/state_manager.dart';
import 'package:scubalog/translations.dart';
import 'package:scubalog/units.dart';

/// Answer of the fake server, encoded in UTF-8 like the Flask services do.
http.Response jsonResponse(Object body, [int status = 200]) {
  return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
}

void main() {
  // tr() and the formatters read the language from the global appState
  setUp(() => appState = StateManager());

  test('Dive.fromJson reads required and optional fields', () {
    final dive = Dive.fromJson({
      'id': 1,
      'ownerId': 7,
      'location': 'Abrolhos, BA',
      'date': '2026-03-04',
      'maxDepthMeters': 18,
      'bottomTimeMinutes': 42,
      'waterTempCelsius': 25.5,
      'buddy': null,
    });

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

  group('Back-end (fake server)', () {
    // Every request goes to this list, so the tests can check the URLs
    late List<http.Request> requests;

    void fakeServer(http.Response Function(http.Request request) answer) {
      requests = [];
      client = MockClient((request) async {
        requests.add(request);
        return answer(request);
      });
    }

    test('Public feed asks for one page and keeps the accents', () async {
      fakeServer((request) => jsonResponse([
            {
              'id': 106,
              'ownerId': null,
              'diverName': 'Diego Prado',
              'location': 'Cozumel, México',
              'date': '2026-02-11',
              'maxDepthMeters': 25.0,
              'bottomTimeMinutes': 48,
              'image': 'dive_5.jpg',
            },
          ]));

      final dives = await Api.publicDives(105, 5, favoritesOf: 1);
      expect(requests.single.url.path, '/public/105/5/favorites/1');
      expect(dives.single.location, 'Cozumel, México');
      expect(dives.single.ownerId, isNull);
    });

    test('A new dive is sent as JSON to the owner logbook', () async {
      fakeServer((request) => jsonResponse({'status': 'ok', 'id': 121}));

      final id = await Api.addDive(Dive(
        id: 0,
        location: 'Ilha Grande, RJ',
        date: '2026-10-04',
        maxDepthMeters: 15,
        bottomTimeMinutes: 40,
        ownerId: 1,
      ));
      expect(id, 121); // chosen by the database
      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, '/dive/1');
      final body = jsonDecode(requests.single.body);
      expect(body['location'], 'Ilha Grande, RJ');
      expect(body['maxDepthMeters'], 15);
    });

    test('A dive that does not exist comes back as null', () async {
      fakeServer((request) => jsonResponse({'status': 'error'}, 404));
      expect(await Api.dive(999), isNull);
    });

    test('Authenticator accepts only the right credentials', () async {
      fakeServer((request) {
        final data = jsonDecode(request.body);
        if (data['password'] != '123456') {
          return jsonResponse({'status': 'error'}, 401);
        }
        return jsonResponse(
            {'id': 1, 'name': 'Ana Costa', 'email': 'ana@scubalog.com'});
      });

      final user = await Authenticator.login(' Ana@scubalog.com', '123456');
      expect(user?.name, 'Ana Costa');
      // The e-mail is sent without spaces and in lower case
      expect(jsonDecode(requests.first.body)['email'], 'ana@scubalog.com');

      expect(await Authenticator.login('ana@scubalog.com', 'wrong'), isNull);
    });

    test('Server down: the request throws, so the screen shows the error',
        () async {
      fakeServer((request) => throw http.ClientException('connection refused'));
      expect(Api.logbook(1, 0, 5), throwsA(isA<http.ClientException>()));
      expect(await Api.isAvailable(), isFalse);
    });

    test('Favorite is saved in the server and undone if it fails', () async {
      fakeServer((request) => jsonResponse({'status': 'ok'}));
      appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'), {101});

      expect(await appState.toggleFavorite(102), isTrue);
      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, '/favorite/1/102');
      expect(appState.isFavorite(102), isTrue);

      fakeServer((request) => jsonResponse({'status': 'error'}, 500));
      expect(await appState.toggleFavorite(101), isFalse);
      expect(requests.single.method, 'DELETE');
      expect(appState.isFavorite(101), isTrue); // back as it was
    });
  });

  test('Android back button returns like the back arrow', () {
    appState.showLogin();
    appState.goBack();
    expect(appState.display, InDisplay.explore);

    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'), {});
    appState.showDetails(1, InDisplay.myLogbook);
    appState.goBack();
    expect(appState.display, InDisplay.myLogbook); // where the details came from

    appState.showStatistics();
    appState.goBack();
    expect(appState.display, InDisplay.explore);
  });

  test('Favorites filter is turned off on logout', () {
    appState.login(User(1, 'Ana Costa', 'ana@scubalog.com'), {});
    appState.setOnlyFavorites(true);
    appState.logout();
    expect(appState.onlyFavorites, isFalse);
  });

  testWidgets('Lazy-loading: next page only when scrolling to the end',
      (tester) async {
    // A fake back-end with 10 dives, sent 4 at a time
    final allDives = [
      for (var id = 1; id <= 10; id++)
        Dive(
          id: id,
          location: 'Dive $id',
          date: '2026-01-01',
          maxDepthMeters: 10,
          bottomTimeMinutes: 30,
        ),
    ];
    final requests = <int>[]; // how many dives the app had on each request

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LazyDiveList(
          pageSize: 4,
          loadPage: (loaded) async {
            requests.add(loaded.length);
            return allDives.skip(loaded.length).take(4).toList();
          },
          origin: InDisplay.explore,
          loadingMessage: 'loading',
          empty: const Text('empty'),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // Only the first page was asked for, and the last dives are not there
    expect(requests, [0]);
    expect(find.text('Dive 1'), findsOneWidget);
    expect(find.text('Dive 10'), findsNothing);

    // Scrolling to the end asks for the next pages, one at a time
    for (var i = 0; i < 5; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
    }
    expect(requests, [0, 4, 8]); // the 3rd page had only 2 dives: the end
    expect(find.text('Dive 10'), findsOneWidget);
  });
}
