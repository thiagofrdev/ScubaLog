import 'state_manager.dart';

enum UnitSystem { metric, imperial }

const _feetPerMeter = 3.28084;
const _poundsPerKg = 2.20462;
const _psiPerBar = 14.5038;

bool get _isImperial => appState.unitSystem == UnitSystem.imperial;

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

double _oneDecimal(double value) => (value * 10).round() / 10;

String lengthUnit() => _isImperial ? 'ft' : 'm';
String temperatureUnit() => _isImperial ? '°F' : '°C';
String weightUnit() => _isImperial ? 'lb' : 'kg';
String pressureUnit() => _isImperial ? 'psi' : 'bar';

String formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return formatDecimal(value);
}

String formatDecimal(double value) => value.toStringAsFixed(1);

String formatLength(double meters, {bool fixedDecimal = false}) {
  final value = lengthToDisplay(meters);
  final text = fixedDecimal ? formatDecimal(value) : formatNumber(value);
  return '$text ${lengthUnit()}';
}

String formatTemperature(double celsius) =>
    '${formatNumber(temperatureToDisplay(celsius))} ${temperatureUnit()}';

String formatWeight(double kg) =>
    '${formatNumber(weightToDisplay(kg))} ${weightUnit()}';

String formatPressure(int bar) => '${pressureToDisplay(bar)} ${pressureUnit()}';

String formatTankSize(double liters) => '${formatNumber(liters)} L';
