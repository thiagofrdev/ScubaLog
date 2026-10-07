import 'state_manager.dart';

/// Measurement systems the user can choose. The data is always stored in
/// metric (meters, °C, kg, bar); imperial is only a conversion for display.
enum UnitSystem { metric, imperial }

const _feetPerMeter = 3.28084;
const _poundsPerKg = 2.20462;
const _psiPerBar = 14.5038;

bool get _isImperial => appState.unitSystem == UnitSystem.imperial;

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
  final value = _isImperial ? meters * _feetPerMeter : meters;
  final text = fixedDecimal ? formatDecimal(value) : formatNumber(value);
  return '$text ${lengthUnit()}';
}

/// "27 °C" or "80.6 °F".
String formatTemperature(double celsius) {
  if (_isImperial) return '${formatNumber(celsius * 9 / 5 + 32)} °F';
  return '${formatNumber(celsius)} °C';
}

/// "6 kg" or "13.2 lb".
String formatWeight(double kg) {
  if (_isImperial) return '${formatNumber(kg * _poundsPerKg)} lb';
  return '${formatNumber(kg)} kg';
}

/// "200 bar" or "2901 psi".
String formatPressure(int bar) {
  if (_isImperial) return '${(bar * _psiPerBar).round()} psi';
  return '$bar bar';
}

/// Tank size stays in liters in both systems: imperial divers use
/// "cubic feet of gas", which depends on the pressure, not a direct conversion.
String formatTankSize(double liters) => '${formatNumber(liters)} L';

String lengthUnit() => _isImperial ? 'ft' : 'm';
