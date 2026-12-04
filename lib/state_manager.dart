import 'package:flutter/material.dart';

import 'models/dive.dart';
import 'models/user.dart';
import 'services.dart';
import 'translations.dart';
import 'units.dart';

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
  User? _user;
  AppLanguage _language = AppLanguage.pt;
  UnitSystem _unitSystem = UnitSystem.metric;
  ThemeMode _themeMode = ThemeMode.system;

  int _selectedDiveId = 0;
  InDisplay _detailsOrigin = InDisplay.explore;

  Dive? _editingDive;

  Set<int> _favoriteIds = {};
  bool _onlyFavorites = false;

  InDisplay get display => _display;
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  AppLanguage get language => _language;
  UnitSystem get unitSystem => _unitSystem;
  ThemeMode get themeMode => _themeMode;
  int get selectedDiveId => _selectedDiveId;
  Dive? get editingDive => _editingDive;
  bool get onlyFavorites => _onlyFavorites;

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
        break;
    }
  }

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

  void showDiveForm({Dive? dive}) {
    _editingDive = dive;
    _display = InDisplay.diveForm;
    notifyListeners();
  }

  void closeDiveForm() {
    _display = _editingDive == null ? InDisplay.myLogbook : InDisplay.diveDetails;
    _editingDive = null;
    notifyListeners();
  }

  void diveAdded() {
    _editingDive = null;
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void diveUpdated() {
    _editingDive = null;
    _display = InDisplay.diveDetails;
    notifyListeners();
  }

  void diveDeleted(int diveId) {
    _favoriteIds.remove(diveId);
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void login(User user, Set<int> favoriteIds) {
    _user = user;
    _favoriteIds = favoriteIds;
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void logout() {
    _user = null;
    _favoriteIds = {};
    _onlyFavorites = false;
    _display = InDisplay.explore;
    notifyListeners();
  }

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

  bool isFavorite(int diveId) => _favoriteIds.contains(diveId);

  Future<void> reloadFavorites() async {
    final user = _user;
    if (user == null) return;
    final favoriteIds = await Api.favorites(user.id);
    if (_user != user) return;
    _favoriteIds = favoriteIds;
    notifyListeners();
  }

  Future<bool> toggleFavorite(int diveId) async {
    final user = _user;
    if (user == null) return false;

    final wasFavorite = _favoriteIds.contains(diveId);
    _setFavorite(diveId, !wasFavorite);
    try {
      if (wasFavorite) {
        await Api.removeFavorite(user.id, diveId);
      } else {
        await Api.addFavorite(user.id, diveId);
      }
      return true;
    } catch (_) {
      if (_user == user) _setFavorite(diveId, wasFavorite);
      return false;
    }
  }

  void _setFavorite(int diveId, bool favorite) {
    if (favorite) {
      _favoriteIds.add(diveId);
    } else {
      _favoriteIds.remove(diveId);
    }
    notifyListeners();
  }
}

late StateManager appState;
