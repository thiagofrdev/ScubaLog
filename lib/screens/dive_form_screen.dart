import 'package:flutter/material.dart';

import '../components/main_scaffold.dart';
import '../models/dive.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';
import '../units.dart';

/// Creates a new dive or edits an existing one (appState.editingDive).
/// Values are typed in the unit system chosen by the user and saved in metric.
class DiveFormScreen extends StatefulWidget {
  const DiveFormScreen({super.key});

  @override
  State<DiveFormScreen> createState() => _DiveFormScreenState();
}

class _DiveFormScreenState extends State<DiveFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Required
  final _locationController = TextEditingController();
  final _dateController = TextEditingController(); // only shows the date
  final _depthController = TextEditingController();
  final _bottomTimeController = TextEditingController();
  // Optional
  final _waterTempController = TextEditingController();
  final _visibilityController = TextEditingController();
  final _tankSizeController = TextEditingController();
  final _weightController = TextEditingController();
  final _startPressureController = TextEditingController();
  final _endPressureController = TextEditingController();
  final _buddyController = TextEditingController();
  final _equipmentController = TextEditingController();
  final _notesController = TextEditingController();

  String? _date; // ISO format (yyyy-MM-dd), chosen in the date picker
  String? _gasType;
  String? _seaConditions;

  // Starts disabled (no red fields before the first try). After a failed
  // save, the fields are checked again as the user types, so errors go away.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  // True while the dive is being sent to the server (the button waits)
  bool _saving = false;

  // Values saved in English, like in the JSON files (shown translated)
  static const _gasOptions = ['Air', 'Nitrox 32', 'Nitrox 36'];
  static const _seaOptions = ['Calm', 'Moderate', 'Rough'];

  @override
  void initState() {
    super.initState();
    final dive = appState.editingDive;
    if (dive == null) return; // new dive: empty form

    // Editing: fill the fields, converting to the unit system in use
    _locationController.text = dive.location;
    _date = dive.date;
    _dateController.text = formatDate(dive.date);
    _depthController.text = formatNumber(lengthToDisplay(dive.maxDepthMeters));
    _bottomTimeController.text = '${dive.bottomTimeMinutes}';
    _waterTempController.text = _show(
      dive.waterTempCelsius,
      temperatureToDisplay,
    );
    _visibilityController.text = _show(dive.visibilityMeters, lengthToDisplay);
    _tankSizeController.text = _show(dive.tankSizeLiters, (liters) => liters);
    _weightController.text = _show(dive.weightKg, weightToDisplay);
    if (dive.startPressureBar != null) {
      _startPressureController.text =
          '${pressureToDisplay(dive.startPressureBar!)}';
    }
    if (dive.endPressureBar != null) {
      _endPressureController.text =
          '${pressureToDisplay(dive.endPressureBar!)}';
    }
    _buddyController.text = dive.buddy ?? '';
    _equipmentController.text = dive.equipment ?? '';
    _notesController.text = dive.notes ?? '';
    _gasType = dive.gasType;
    _seaConditions = dive.seaConditions;
  }

  @override
  void dispose() {
    for (final controller in [
      _locationController,
      _dateController,
      _depthController,
      _bottomTimeController,
      _waterTempController,
      _visibilityController,
      _tankSizeController,
      _weightController,
      _startPressureController,
      _endPressureController,
      _buddyController,
      _equipmentController,
      _notesController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  // Empty text for null values, otherwise the converted number
  String _show(double? value, double Function(double) toDisplay) {
    if (value == null) return '';
    return formatNumber(toDisplay(value));
  }

  // Accepts "28.5" and also "28,5" (comma typed on the keyboard)
  double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date == null ? DateTime.now() : DateTime.parse(_date!),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(), // a dive cannot be in the future
    );
    if (picked == null || !mounted) return;

    setState(() {
      // Back to the ISO format used in the JSON files
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      _date = '${picked.year}-$month-$day';
      _dateController.text = formatDate(_date!);
    });
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  String? _validateText(String? value) {
    if (value == null || value.trim().isEmpty) return tr('requiredField');
    return null;
  }

  /// Empty is allowed for optional fields. When filled, it must be a valid
  /// number, greater than zero ([positive]) and not above [max].
  String? _validateNumber(
    String? value, {
    bool required = false,
    bool integer = false,
    bool positive = true,
    double? max,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return required ? tr('requiredField') : null;

    final number = _parse(text);
    if (number == null) return tr('invalidNumber');
    if (integer && number != number.roundToDouble()) return tr('invalidNumber');
    if (positive && number <= 0) return tr('mustBePositive');
    if (max != null && number > max) {
      return tr('maxValue', {'max': formatNumber(max)});
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Saving
  // ---------------------------------------------------------------------------

  String? _optionalText(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  double? _optionalNumber(
    TextEditingController controller,
    double Function(double) fromDisplay,
  ) {
    final number = _parse(controller.text);
    return number == null ? null : fromDisplay(number);
  }

  int? _optionalPressure(TextEditingController controller) {
    final number = _parse(controller.text);
    return number == null ? null : pressureFromDisplay(number.round());
  }

  Future<void> _save() async {
    // Runs every validator; stops if any field has an error
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    final editing = appState.editingDive;
    final dive = Dive(
      id: editing?.id ?? 0, // a new dive gets its id from the database
      location: _locationController.text.trim(),
      date: _date!,
      maxDepthMeters: lengthFromDisplay(_parse(_depthController.text)!),
      bottomTimeMinutes: _parse(_bottomTimeController.text)!.round(),
      notes: _optionalText(_notesController),
      waterTempCelsius: _optionalNumber(
        _waterTempController,
        temperatureFromDisplay,
      ),
      visibilityMeters: _optionalNumber(
        _visibilityController,
        lengthFromDisplay,
      ),
      gasType: _gasType,
      tankSizeLiters: _optionalNumber(_tankSizeController, (liters) => liters),
      startPressureBar: _optionalPressure(_startPressureController),
      endPressureBar: _optionalPressure(_endPressureController),
      buddy: _optionalText(_buddyController),
      equipment: _optionalText(_equipmentController),
      weightKg: _optionalNumber(_weightController, weightFromDisplay),
      seaConditions: _seaConditions,
      image: editing?.image ?? 'default_dive.jpg',
      ownerId: appState.user!.id,
    );

    // Taken before the await and the screen change, to show the message
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
    });
    try {
      if (editing == null) {
        await Api.addDive(dive);
        appState.diveAdded();
      } else {
        await Api.updateDive(dive);
        appState.diveUpdated();
      }
      messenger.showSnackBar(SnackBar(content: Text(tr('diveSaved'))));
    } catch (_) {
      // Stays on the form, so nothing typed is lost
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
      messenger.showSnackBar(SnackBar(content: Text(tr('saveError'))));
    }
  }

  // ---------------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isEditing = appState.editingDive != null;

    return MainScaffold(
      title: tr(isEditing ? 'editDive' : 'newDive'),
      onBack: appState.closeDiveForm,
      showPreferences: false,
      // SingleChildScrollView + Column instead of ListView on purpose:
      // ListView removes the fields that scroll out of the screen, and then
      // validate() would skip them (e.g. an empty "Location" at the top).
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('mainInfo'), style: textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  tr('location'),
                  Icons.place,
                  required: true,
                ),
                validator: _validateText,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                readOnly: true, // the date comes from the calendar, not typed
                onTap: _pickDate,
                decoration: _decoration(
                  tr('date'),
                  Icons.event,
                  required: true,
                ),
                validator: (_) => _date == null ? tr('requiredField') : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _depthController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoration(
                  tr('maxDepth'),
                  Icons.arrow_downward,
                  unit: lengthUnit(),
                  required: true,
                ),
                // Limit of 100 m, converted to the unit in use
                validator: (value) => _validateNumber(
                  value,
                  required: true,
                  max: lengthToDisplay(100),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bottomTimeController,
                keyboardType: TextInputType.number,
                decoration: _decoration(
                  tr('bottomTime'),
                  Icons.timer_outlined,
                  unit: 'min',
                  required: true,
                ),
                validator: (value) =>
                    _validateNumber(value, required: true, integer: true),
              ),
              const SizedBox(height: 8),
              Text(tr('requiredFields'), style: textTheme.bodySmall),
              const SizedBox(height: 24),
              Text(tr('optionalDetails'), style: textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                controller: _waterTempController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: _decoration(
                  tr('waterTemp'),
                  Icons.thermostat,
                  unit: temperatureUnit(),
                ),
                // Water can be at 0 °C or below, so no "positive" rule
                validator: (value) => _validateNumber(value, positive: false),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _visibilityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoration(
                  tr('visibility'),
                  Icons.visibility_outlined,
                  unit: lengthUnit(),
                ),
                validator: (value) => _validateNumber(value),
              ),
              const SizedBox(height: 12),
              _pair(
                _dropdown(
                  label: tr('gas'),
                  value: _gasType,
                  options: _gasOptions,
                  prefix: 'gas',
                  onChanged: (value) => _gasType = value,
                ),
                _dropdown(
                  label: tr('seaConditions'),
                  value: _seaConditions,
                  options: _seaOptions,
                  prefix: 'sea',
                  onChanged: (value) => _seaConditions = value,
                ),
              ),
              const SizedBox(height: 12),
              _pair(
                TextFormField(
                  controller: _tankSizeController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _decoration(tr('tankSize'), null, unit: 'L'),
                  validator: (value) => _validateNumber(value),
                ),
                TextFormField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _decoration(
                    tr('weight'),
                    null,
                    unit: weightUnit(),
                  ),
                  validator: (value) => _validateNumber(value),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _startPressureController,
                keyboardType: TextInputType.number,
                decoration: _decoration(
                  tr('startPressure'),
                  Icons.speed,
                  unit: pressureUnit(),
                ),
                validator: (value) => _validateNumber(value, integer: true),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _endPressureController,
                keyboardType: TextInputType.number,
                decoration: _decoration(
                  tr('endPressure'),
                  Icons.speed,
                  unit: pressureUnit(),
                ),
                validator: (value) => _validateNumber(value, integer: true),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _buddyController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(tr('buddy'), Icons.people_outline),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _equipmentController,
                decoration: _decoration(
                  tr('equipment'),
                  Icons.backpack_outlined,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration(tr('notes'), null),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(tr('save')),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Label like "Max depth (m) *": the unit is part of the label, so it is
  /// visible even before the user types.
  InputDecoration _decoration(
    String label,
    IconData? icon, {
    String? unit,
    bool required = false,
  }) {
    var text = label;
    if (unit != null) text += ' ($unit)';
    if (required) text += ' *';

    return InputDecoration(
      labelText: text,
      prefixIcon: icon == null ? null : Icon(icon),
      border: const OutlineInputBorder(),
      alignLabelWithHint: true, // label at the top of the notes field
    );
  }

  // Two short fields side by side
  Widget _pair(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }

  /// Dropdown with a "not informed" option (null) plus [options].
  /// [prefix] is used to translate the values (e.g. "sea" + "Calm").
  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> options,
    required String prefix,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: _decoration(label, null),
      items: [
        DropdownMenuItem(value: null, child: Text(tr('notInformed'))),
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(trValue(prefix, option))),
        // Keeps a value from the JSON that is not in the list
        if (value != null && !options.contains(value))
          DropdownMenuItem(value: value, child: Text(value)),
      ],
      onChanged: onChanged,
    );
  }
}
