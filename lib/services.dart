import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models/dive.dart';

final String server =
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? '10.0.2.2'
        : 'localhost';

final String divesUrl = 'http://$server:5101';
final String favoritesUrl = 'http://$server:5102';
final String usersUrl = 'http://$server:5103';
final String statisticsUrl = 'http://$server:5104';
final String filesUrl = 'http://$server:5105';

const requestTimeout = Duration(seconds: 10);

const explorePageSize = 4;
const logbookPageSize = 4;

String imageUrl(String file) => '$filesUrl/$file';

http.Client client = http.Client();

class ServerException implements Exception {
  final int statusCode;

  ServerException(this.statusCode);

  @override
  String toString() => 'ServerException($statusCode)';
}

class Api {
  static const _jsonHeaders = {'Content-Type': 'application/json'};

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

  static Future<List<Dive>> publicDives(
    int lastId,
    int pageSize, {
    int? favoritesOf,
  }) async {
    var url = '$divesUrl/public/$lastId/$pageSize';
    if (favoritesOf != null) url += '/favorites/$favoritesOf';
    return _toDives(await _get(url));
  }

  static Future<List<Dive>> logbook(int userId, int offset, int pageSize) async {
    return _toDives(await _get('$divesUrl/logbook/$userId/$offset/$pageSize'));
  }

  static Future<Dive?> dive(int id) async {
    try {
      return Dive.fromJson(await _get('$divesUrl/dive/$id'));
    } on ServerException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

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

  static Future<Map<String, dynamic>> statistics(int userId) async {
    return await _get('$statisticsUrl/statistics/$userId');
  }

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
