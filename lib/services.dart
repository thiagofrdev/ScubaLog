import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models/dive.dart';

// Address of the computer where the containers (folder backend/) are running.
// - Android emulator: the computer is seen through the special IP 10.0.2.2
// - Browser (flutter run -d chrome) or desktop: localhost
// - Real phone: replace it with the computer's IP on the network (ipconfig)
final String server =
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? '10.0.2.2'
        : 'localhost';

// One web service per container (see backend/docker-compose.yml)
final String divesUrl = 'http://$server:5101';
final String favoritesUrl = 'http://$server:5102';
final String usersUrl = 'http://$server:5103';
final String statisticsUrl = 'http://$server:5104';
final String filesUrl = 'http://$server:5105';

/// How long the app waits for an answer before showing an error.
const requestTimeout = Duration(seconds: 10);

/// Dives per page in the lazy-loaded lists. Small on purpose, so the next
/// pages arriving while scrolling can be seen.
const explorePageSize = 4;
const logbookPageSize = 4;

/// URL of a dive photo served by the nginx container ("files").
/// e.g. imageUrl('dive_1.jpg') -> http://10.0.2.2:5105/dive_1.jpg
String imageUrl(String file) => '$filesUrl/$file';

/// Client used by every request. The tests replace it with a fake one
/// (MockClient), so they run without the containers.
http.Client client = http.Client();

/// The service answered, but with an error status (404, 500...).
class ServerException implements Exception {
  final int statusCode;

  ServerException(this.statusCode);

  @override
  String toString() => 'ServerException($statusCode)';
}

/// Calls to the web services. Every method throws an exception when the
/// server cannot be reached or answers with an error; the screens catch it
/// and show a message with a "try again" button.
class Api {
  static const _jsonHeaders = {'Content-Type': 'application/json'};

  // The services send UTF-8 without saying so in the header, and the http
  // package would then read the text as Latin-1 (breaking the accents).
  // That is why the bytes are decoded by hand.
  static dynamic _decode(http.Response response) {
    if (response.statusCode != 200) {
      throw ServerException(response.statusCode);
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  static Future<dynamic> _get(String url) async {
    final response = await client.get(Uri.parse(url)).timeout(requestTimeout);
    return _decode(response);
  }

  static Future<dynamic> _send(
    String method,
    String url, [
    Map<String, dynamic>? body,
  ]) async {
    final uri = Uri.parse(url);
    final encoded = body == null ? null : jsonEncode(body);
    final Future<http.Response> request;
    switch (method) {
      case 'POST':
        request = client.post(uri, headers: _jsonHeaders, body: encoded);
      case 'PUT':
        request = client.put(uri, headers: _jsonHeaders, body: encoded);
      default:
        request = client.delete(uri);
    }
    return _decode(await request.timeout(requestTimeout));
  }

  static List<Dive> _toDives(dynamic items) {
    return (items as List).map((item) => Dive.fromJson(item)).toList();
  }

  /// Used by the splash screen: true when the dives service answers.
  static Future<bool> isAvailable() async {
    try {
      final response = await client
          .get(Uri.parse('$divesUrl/available'))
          .timeout(requestTimeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Dives
  // ---------------------------------------------------------------------------

  /// One page of the public feed (Explore). Paginated by cursor: [lastId] is
  /// the id of the last dive already received (0 for the first page).
  /// With [favoritesOf], only the favorites of that user.
  static Future<List<Dive>> publicDives(
    int lastId,
    int pageSize, {
    int? favoritesOf,
  }) async {
    var url = '$divesUrl/public/$lastId/$pageSize';
    if (favoritesOf != null) url += '/favorites/$favoritesOf';
    return _toDives(await _get(url));
  }

  /// One page of the user's logbook, most recent first. Paginated by offset:
  /// [offset] is how many dives were already received.
  static Future<List<Dive>> logbook(int userId, int offset, int pageSize) async {
    return _toDives(await _get('$divesUrl/logbook/$userId/$offset/$pageSize'));
  }

  /// A single dive, or null if it does not exist (anymore).
  static Future<Dive?> dive(int id) async {
    try {
      return Dive.fromJson(await _get('$divesUrl/dive/$id'));
    } on ServerException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Saves a new dive in the user's logbook and returns the id chosen by
  /// the database.
  static Future<int> addDive(Dive dive) async {
    final answer = await _send(
      'POST',
      '$divesUrl/dive/${dive.ownerId}',
      dive.toJson(),
    );
    return answer['id'];
  }

  static Future<void> updateDive(Dive dive) async {
    await _send('PUT', '$divesUrl/dive/${dive.ownerId}/${dive.id}', dive.toJson());
  }

  static Future<void> deleteDive(Dive dive) async {
    await _send('DELETE', '$divesUrl/dive/${dive.ownerId}/${dive.id}');
  }

  // ---------------------------------------------------------------------------
  // Favorites
  // ---------------------------------------------------------------------------

  /// Ids of the dives the user marked as favorite.
  static Future<Set<int>> favorites(int userId) async {
    final List<dynamic> ids = await _get('$favoritesUrl/favorites/$userId');
    return ids.map((id) => id as int).toSet();
  }

  static Future<void> addFavorite(int userId, int diveId) async {
    await _send('POST', '$favoritesUrl/favorite/$userId/$diveId');
  }

  static Future<void> removeFavorite(int userId, int diveId) async {
    await _send('DELETE', '$favoritesUrl/favorite/$userId/$diveId');
  }

  // ---------------------------------------------------------------------------
  // Statistics
  // ---------------------------------------------------------------------------

  /// Totals of the user's logbook, calculated by the database.
  static Future<Map<String, dynamic>> statistics(int userId) async {
    return await _get('$statisticsUrl/statistics/$userId');
  }

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  /// The logged user's data (id, name, email), or null when the e-mail or
  /// password is wrong (the service answers 401).
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    try {
      return await _send('POST', '$usersUrl/login', {
        'email': email,
        'password': password,
      });
    } on ServerException catch (error) {
      if (error.statusCode == 401) return null;
      rethrow;
    }
  }
}
