import 'state_manager.dart';

/// Measurement systems the user can choose. The data is always stored in
/// metric (meters, °C, kg, bar); imperial is only a conversion for display.
enum UnitSystem { metric, imperial }

const _feetPerMeter = 3.28084;
const _poundsPerKg = 2.20462;
const _psiPerBar = 14.5038;

bool get _isImperial => appState.unitSystem == UnitSystem.imperial;

// ---------------------------------------------------------------------------
// Conversions: stored (metric) value <-> value shown to the user.
// Used by the screens to display data and by the form to save it.
// ---------------------------------------------------------------------------

double lengthToDisplay(double meters) =>
    _isImperial ? meters * _feetPerMeter : meters;
double lengthFromDisplay(double value) =>
    _isImperial ? _oneDecimal(value / _feetPerMeter) : value;

double temperatureToDisplay(double celsius) =>
    _isImperial ? celsius * 9 / 5 + 32 : celsius;
double temperatureFromDisplay(double value) =>
    _isImperial ? _oneDecimal((value - 32) * 5 / 9) : value;

double weightToDisplay(double kg) => _isImperial ? kg * _poundsPerKg : kg;
double weightFromDisplay(double value) =>
    _isImperial ? _oneDecimal(value / _poundsPerKg) : value;

int pressureToDisplay(int bar) =>
    _isImperial ? (bar * _psiPerBar).round() : bar;
int pressureFromDisplay(int value) =>
    _isImperial ? (value / _psiPerBar).round() : value;

// Avoids saving values like 18.000000001 after converting back to metric
double _oneDecimal(double value) => (value * 10).round() / 10;

String lengthUnit() => _isImperial ? 'ft' : 'm';
String temperatureUnit() => _isImperial ? '°F' : '°C';
String weightUnit() => _isImperial ? 'lb' : 'kg';
String pressureUnit() => _isImperial ? 'psi' : 'bar';

// ---------------------------------------------------------------------------
// Formatting
// ---------------------------------------------------------------------------

/// Shows "18" instead of "18.0", but keeps "28.5".
String formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return formatDecimal(value);
}

/// Always one decimal place: "16.0".
String formatDecimal(double value) => value.toStringAsFixed(1);

/// Depths and distances: "18 m" or "59.1 ft".
/// [fixedDecimal] always shows one decimal place (used for averages).
String formatLength(double meters, {bool fixedDecimal = false}) {
  final value = lengthToDisplay(meters);
  final text = fixedDecimal ? formatDecimal(value) : formatNumber(value);
  return '$text ${lengthUnit()}';
}

/// "27 °C" or "80.6 °F".
String formatTemperature(double celsius) =>
    '${formatNumber(temperatureToDisplay(celsius))} ${temperatureUnit()}';

/// "6 kg" or "13.2 lb".
String formatWeight(double kg) =>
    '${formatNumber(weightToDisplay(kg))} ${weightUnit()}';

/// "200 bar" or "2901 psi".
String formatPressure(int bar) => '${pressureToDisplay(bar)} ${pressureUnit()}';

/// Tank size stays in liters in both systems: imperial divers use
/// "cubic feet of gas", which depends on the pressure, not a direct conversion.
String formatTankSize(double liters) => '${formatNumber(liters)} L';
