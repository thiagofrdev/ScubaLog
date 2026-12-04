import 'package:flutter/material.dart'; // ChangeNotifier and ThemeMode

import 'models/dive.dart';
import 'models/user.dart';
import 'services.dart';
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

  // The dives are no longer kept here: each screen asks the back-end for the
  // data it shows. Only what connects the screens stays in the state.
  int _selectedDiveId = 0;
  // Screen that opened the details, so "back" returns to it
  InDisplay _detailsOrigin = InDisplay.explore;

  // Dive being edited in the form (null = the form creates a new dive)
  Dive? _editingDive;

  // Ids of the logged user's favorite dives. They are saved by the favorites
  // service and read again on every login; this copy paints the hearts.
  Set<int> _favoriteIds = {};
  // "Favorites only" filter of the Explore screen (kept here, so it is not
  // lost when the user opens a dive and comes back)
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

  // The form and the details screen already saved the change in the
  // back-end; these methods only choose the next screen. The screens load
  // their data again when they open, so they show the change.

  /// After a new dive is saved: back to the logbook, where it appears.
  void diveAdded() {
    _editingDive = null;
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  /// After a dive is edited: back to its details.
  void diveUpdated() {
    _editingDive = null;
    _display = InDisplay.diveDetails;
    notifyListeners();
  }

  /// After a dive is deleted. The database also removed it from the
  /// favorites, so the local copy does the same.
  void diveDeleted(int diveId) {
    _favoriteIds.remove(diveId);
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  /// [favoriteIds] come from the favorites service, read by the login screen.
  void login(User user, Set<int> favoriteIds) {
    _user = user;
    _favoriteIds = favoriteIds;
    _display = InDisplay.myLogbook;
    notifyListeners();
  }

  void logout() {
    _user = null;
    _favoriteIds = {};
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

  bool isFavorite(int diveId) => _favoriteIds.contains(diveId);

  /// Reads the favorites again from the server, which has the final word
  /// (they may have changed elsewhere since the login).
  Future<void> reloadFavorites() async {
    final user = _user;
    if (user == null) return;
    final favoriteIds = await Api.favorites(user.id);
    if (_user != user) return; // logged out while waiting
    _favoriteIds = favoriteIds;
    notifyListeners();
  }

  /// Favorites or unfavorites a dive in the favorites service.
  /// The heart changes at once and goes back if the server fails;
  /// returns false in that case, so the screen can show a message.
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
      // Only undo if the same user is still logged in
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

/// Global access to the state manager (same pattern used in class).
/// It is assigned in MainScreen.build.
late StateManager appState;
