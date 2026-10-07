import 'dart:convert';

import 'package:flutter/material.dart'; // ChangeNotifier and ThemeMode
import 'package:flutter/services.dart';

import 'models/dive.dart';
import 'models/user.dart';
import 'translations.dart';
import 'units.dart';

/// Which screen is being shown. There is no Navigator: changing this value
/// and calling notifyListeners() is what switches screens.
enum InDisplay {
  splash,
  explore,
  diveDetails,
  login,
  myLogbook,
  statistics,
  diveForm,
}

class StateManager extends ChangeNotifier {
  InDisplay _display = InDisplay.splash;
  User? _user; // null = guest
  AppLanguage _language = AppLanguage.pt;
  UnitSystem _unitSystem = UnitSystem.metric;
  ThemeMode _themeMode = ThemeMode.system; // follows the phone by default

  // Data loaded from the JSON files. Changes stay only in memory.
  List<Dive> _publicDives = [];
  final Map<int, List<Dive>> _userDives = {}; // userId -> dives

  int _selectedDiveId = 0;
  // Screen that opened the details, so "back" returns to it
  InDisplay _detailsOrigin = InDisplay.explore;

  // Dive being edited in the form (null = the form creates a new dive)
  Dive? _editingDive;

  // userId -> ids of the favorite dives. Kept during the whole session,
  // so the favorites are still there after a logout and a new login.
  final Map<int, Set<int>> _favorites = {};
  // "Favorites only" filter of the Explore screen (kept here, so it is not
  // lost when the user opens a dive and comes back)
  bool _onlyFavorites = false;

  InDisplay get display => _display;
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  AppLanguage get language => _language;
  UnitSystem get unitSystem => _unitSystem;
  ThemeMode get themeMode => _themeMode;
  List<Dive> get publicDives => _publicDives;
  Dive? get editingDive => _editingDive;
  bool get onlyFavorites => _onlyFavorites;

  /// Dives of the logged user, most recent first.
  List<Dive> get myDives {
    if (_user == null) return [];
    final dives = List<Dive>.from(_userDives[_user!.id] ?? []);
    // ISO dates (yyyy-MM-dd) can be compared as plain strings
    dives.sort((a, b) => b.date.compareTo(a.date));
    return dives;
  }

  List<Dive> get _allDives => [
        ..._publicDives,
        for (final dives in _userDives.values) ...dives,
      ];

  Dive? get selectedDive {
    for (final dive in _allDives) {
      if (dive.id == _selectedDiveId) return dive;
    }
    return null;
  }

  /// Id for a new dive: the biggest id of all lists + 1, so it never
  /// collides with another dive (or with the favorites, which use ids).
  int nextDiveId() {
    var maxId = 0;
    for (final dive in _allDives) {
      if (dive.id > maxId) maxId = dive.id;
    }
    return maxId + 1;
  }

  /// Reads the JSON files into memory. Called once by the splash screen.
  Future<void> initialize() async {
    final publicData = json.decode(
      await rootBundle.loadString('assets/json/public_dives.json'),
    );
    final List<dynamic> publicItems = publicData['dives'];
    _publicDives = publicItems.map((item) => Dive.fromJson(item)).toList();

    final userData = json.decode(
      await rootBundle.loadString('assets/json/user_dives.json'),
    );
    final List<dynamic> users = userData['users'];
    for (final userEntry in users) {
      final int userId = userEntry['userId'];
      final List<dynamic> diveItems = userEntry['dives'];
      _userDives[userId] = diveItems
          .map((item) => Dive.fromJson(item, ownerId: userId))
          .toList();
    }
    notifyListeners();
  }

  void showExplore() {
    _display = InDisplay.explore;
    notifyListeners();
  }

  void showDetails(int diveId, InDisplay origin) {
    _selectedDiveId = diveId;
    _detailsOrigin = origin;
    _display = InDisplay.diveDetails;
    notifyListeners();
  }

  /// Android back button: does the same as the back arrow of each screen.
  /// Tabs go back to Explore. (On Explore the app closes; see MainScreen.)
  void goBack() {
    switch (_display) {
      case InDisplay.diveDetails:
        closeDetails();
      case InDisplay.diveForm:
        closeDiveForm();
      case InDisplay.login:
      case InDisplay.myLogbook:
      case InDisplay.statistics:
        showExplore();
      case InDisplay.splash:
      case InDisplay.explore:
        break; // nothing to do while loading / the app closes on Explore
    }
  }

  /// Back button of the details screen.
  void closeDetails() {
    _display = _detailsOrigin;
    notifyListeners();
  }

  void showLogin() {
    _display = InDisplay.login;
    notifyListeners();
  }

  void showMyLogbook() {
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void showStatistics() {
    _display = InDisplay.statistics;
    notifyListeners();
  }

  /// Opens the form. With a [dive] it edits that dive, without it creates one.
  void showDiveForm({Dive? dive}) {
    _editingDive = dive;
    _display = InDisplay.diveForm;
    notifyListeners();
  }

  /// Back button of the form: returns to where the form was opened from.
  void closeDiveForm() {
    _display = _editingDive == null ? InDisplay.myLogbook : InDisplay.diveDetails;
    _editingDive = null;
    notifyListeners();
  }

  // The changes below stay only in memory: the JSON files are never written,
  // so restarting the app brings back the original data.

  void addDive(Dive dive) {
    _userDives.putIfAbsent(dive.ownerId!, () => []).add(dive);
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void updateDive(Dive dive) {
    final dives = _userDives[dive.ownerId]!;
    final index = dives.indexWhere((item) => item.id == dive.id);
    dives[index] = dive;
    _editingDive = null;
    _display = InDisplay.diveDetails; // back to the details of the same dive
    notifyListeners();
  }

  void deleteDive(Dive dive) {
    _userDives[dive.ownerId]!.removeWhere((item) => item.id == dive.id);
    // A deleted dive cannot stay in anyone's favorites
    for (final favorites in _favorites.values) {
      favorites.remove(dive.id);
    }
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void login(User user) {
    _user = user;
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void logout() {
    _user = null;
    _onlyFavorites = false; // guests have no favorites
    _display = InDisplay.explore;
    notifyListeners();
  }

  /// Every screen reads its texts with tr(), so rebuilding is enough
  /// to show them in the new language.
  void setLanguage(AppLanguage language) {
    _language = language;
    notifyListeners();
  }

  void setUnitSystem(UnitSystem unitSystem) {
    _unitSystem = unitSystem;
    notifyListeners();
  }

  void setThemeMode(ThemeMode themeMode) {
    _themeMode = themeMode;
    notifyListeners();
  }

  void setOnlyFavorites(bool value) {
    _onlyFavorites = value;
    notifyListeners();
  }

  bool isFavorite(int diveId) {
    if (_user == null) return false;
    return _favorites[_user!.id]?.contains(diveId) ?? false;
  }

  void toggleFavorite(int diveId) {
    if (_user == null) return;
    final favorites = _favorites.putIfAbsent(_user!.id, () => <int>{});
    if (favorites.contains(diveId)) {
      favorites.remove(diveId);
    } else {
      favorites.add(diveId);
    }
    notifyListeners();
  }
}

/// Global access to the state manager (same pattern used in class).
/// It is assigned in MainScreen.build.
late StateManager appState;
