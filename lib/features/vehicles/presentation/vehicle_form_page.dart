import 'package:flutter/material.dart';

import '../../../core/domain/crud.dart';
import 'package:file_picker/file_picker.dart';
import '../domain/vehicle.dart';

class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _registration;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _category;
  late final TextEditingController _vin;
  late final TextEditingController _color;
  late final TextEditingController _mileage;
  late final TextEditingController _engine;
  late final TextEditingController _horsepower;
  late final TextEditingController _maxWeight;
  late final TextEditingController _emptyWeight;
  late final TextEditingController _seats;
  late final TextEditingController _tank;
  late final TextEditingController _notes;

  FuelType _fuelType = FuelType.diesel;
  TransmissionType _transmission = TransmissionType.manual;
  VehicleStatus _status = VehicleStatus.active;
  final List<VehicleDocument> _documents = [];

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _registration =
        TextEditingController(text: vehicle?.registrationNumber ?? '');
    _brand = TextEditingController(text: vehicle?.brand ?? '');
    _model = TextEditingController(text: vehicle?.model ?? '');
    _year = TextEditingController(
        text: vehicle?.manufacturingYear.toString() ??
            DateTime.now().year.toString());
    _category = TextEditingController(text: vehicle?.category ?? '');
    _vin = TextEditingController(text: vehicle?.vin ?? '');
    _color = TextEditingController(text: vehicle?.color ?? '');
    _mileage =
        TextEditingController(text: vehicle?.currentMileage.toString() ?? '0');
    _engine =
        TextEditingController(text: vehicle?.engineCapacity?.toString() ?? '');
    _horsepower =
        TextEditingController(text: vehicle?.horsepower?.toString() ?? '');
    _maxWeight = TextEditingController(
        text: vehicle?.maximumAuthorizedWeight?.toString() ?? '');
    _emptyWeight =
        TextEditingController(text: vehicle?.emptyWeight?.toString() ?? '');
    _seats = TextEditingController(text: vehicle?.seats?.toString() ?? '');
    _tank = TextEditingController(
        text: vehicle?.fuelTankCapacity?.toString() ?? '');
    _notes = TextEditingController(text: vehicle?.notes ?? '');

    if (vehicle != null) {
      _fuelType = vehicle.fuelType;
      _transmission = vehicle.transmission;
      _status = vehicle.status;
      _documents.addAll(vehicle.documents);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _registration,
      _brand,
      _model,
      _year,
      _category,
      _vin,
      _color,
      _mileage,
      _engine,
      _horsepower,
      _maxWeight,
      _emptyWeight,
      _seats,
      _tank,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _optionalDouble(TextEditingController controller) =>
      controller.text.trim().isEmpty
          ? null
          : double.tryParse(controller.text.replaceAll(',', '.'));

  int? _optionalInt(TextEditingController controller) =>
      controller.text.trim().isEmpty
          ? null
          : int.tryParse(controller.text.trim());

  Future<void> _addDocument() async {
    final document = await showModalBottomSheet<VehicleDocument>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _DocumentFormSheet(),
    );
    if (document != null) setState(() => _documents.add(document));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final vehicle = Vehicle(
      id: widget.vehicle?.id ?? newId(),
      registrationNumber: _registration.text.trim(),
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      manufacturingYear: int.parse(_year.text.trim()),
      category: _category.text.trim(),
      vin: _vin.text.trim(),
      color: _color.text.trim(),
      fuelType: _fuelType,
      currentMileage: int.parse(_mileage.text.trim()),
      status: _status,
      engineCapacity: _optionalDouble(_engine),
      horsepower: _optionalInt(_horsepower),
      transmission: _transmission,
      maximumAuthorizedWeight: _optionalDouble(_maxWeight),
      emptyWeight: _optionalDouble(_emptyWeight),
      seats: _optionalInt(_seats),
      fuelTankCapacity: _optionalDouble(_tank),
      documents: List<VehicleDocument>.from(_documents),
      notes: _notes.text.trim(),
    );

    Navigator.pop(context, vehicle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vehicle == null ? 'Add vehicle' : 'Edit vehicle'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _SectionTitle('General information'),
            _Field(_registration, 'Registration number', required: true),
            _Field(_brand, 'Brand', required: true),
            _Field(_model, 'Model', required: true),
            Row(children: [
              Expanded(
                  child: _Field(_year, 'Manufacturing year',
                      number: true, required: true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _Field(_mileage, 'Current mileage',
                      number: true, required: true)),
            ]),
            _Field(_category, 'Vehicle category'),
            _Field(_vin, 'VIN / chassis number'),
            _Field(_color, 'Color'),
            DropdownButtonFormField<FuelType>(
              value: _fuelType,
              decoration: const InputDecoration(labelText: 'Fuel type'),
              items: FuelType.values
                  .map((value) => DropdownMenuItem(
                      value: value, child: Text(fuelTypeLabel(value))))
                  .toList(),
              onChanged: (value) => setState(() => _fuelType = value!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<VehicleStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Vehicle status'),
              items: VehicleStatus.values
                  .map((value) => DropdownMenuItem(
                      value: value, child: Text(vehicleStatusLabel(value))))
                  .toList(),
              onChanged: (value) => setState(() => _status = value!),
            ),
            const SizedBox(height: 20),
            _SectionTitle('Technical specifications'),
            Row(children: [
              Expanded(child: _Field(_engine, 'Engine capacity', number: true)),
              const SizedBox(width: 12),
              Expanded(child: _Field(_horsepower, 'Horsepower', number: true)),
            ]),
            DropdownButtonFormField<TransmissionType>(
              value: _transmission,
              decoration: const InputDecoration(labelText: 'Transmission'),
              items: TransmissionType.values
                  .map((value) => DropdownMenuItem(
                      value: value, child: Text(transmissionLabel(value))))
                  .toList(),
              onChanged: (value) => setState(() => _transmission = value!),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _Field(_maxWeight, 'Max authorized weight',
                      number: true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _Field(_emptyWeight, 'Empty weight', number: true)),
            ]),
            Row(children: [
              Expanded(child: _Field(_seats, 'Number of seats', number: true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _Field(_tank, 'Fuel tank capacity', number: true)),
            ]),
            const SizedBox(height: 20),
            _SectionTitle('Documents'),
            if (_documents.isEmpty)
              const Text('No documents added.',
                  style: TextStyle(color: Colors.grey)),
            for (var i = 0; i < _documents.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(_documents[i].name),
                  subtitle: Text(_documentSubtitle(_documents[i])),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _documents.removeAt(i)),
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _addDocument,
              icon: const Icon(Icons.attach_file),
              label: const Text('Add document'),
            ),
            const SizedBox(height: 20),
            _SectionTitle('Additional information'),
            _Field(_notes, 'Notes', multiline: true),
          ],
        ),
      ),
    );
  }

  String _documentSubtitle(VehicleDocument document) {
    final parts = <String>[];
    if (document.number.isNotEmpty) parts.add(document.number);
    if (document.expiration != null) {
      parts.add(
          'Expires ${document.expiration!.toIso8601String().substring(0, 10)}');
    }
    return parts.isEmpty
        ? document.type
        : '${document.type} · ${parts.join(' · ')}';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _Field extends StatelessWidget {
  const _Field(this.controller, this.label,
      {this.required = false, this.number = false, this.multiline = false});

  final TextEditingController controller;
  final String label;
  final bool required;
  final bool number;
  final bool multiline;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : (multiline ? TextInputType.multiline : TextInputType.text),
          maxLines: multiline ? 4 : 1,
          decoration: InputDecoration(labelText: label),
          validator: (value) {
            if (required && (value == null || value.trim().isEmpty)) {
              return 'Required';
            }
            if (number && value != null && value.trim().isNotEmpty) {
              final parsed = int.tryParse(value.trim()) ??
                  double.tryParse(value.replaceAll(',', '.'));
              if (parsed == null) return 'Invalid number';
            }
            return null;
          },
        ),
      );
}

class _DocumentFormSheet extends StatefulWidget {
  const _DocumentFormSheet();

  @override
  State<_DocumentFormSheet> createState() => _DocumentFormSheetState();
}

class _DocumentFormSheetState extends State<_DocumentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _number = TextEditingController();
  String _type = 'Registration certificate';
  DateTime? _expiration;
  String? _filePath;

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  Future<void> _pickExpiration() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expiration ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _expiration = date);
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    final path = result?.files.singleOrNull?.path;
    if (path != null) setState(() => _filePath = path);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add document',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Document type'),
                items: const [
                  'Registration certificate',
                  'Insurance',
                  'Technical inspection',
                  'Road tax',
                  'Other applicable document',
                ]
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(() => _type = value!),
              ),
              const SizedBox(height: 12),
              _Field(_name, 'Document name', required: true),
              _Field(_number, 'Document number'),
              OutlinedButton.icon(
                onPressed: _pickExpiration,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(_expiration == null
                    ? 'Set expiration date'
                    : 'Expires ${_expiration!.toIso8601String().substring(0, 10)}'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: Text(_filePath == null
                    ? 'Attach document'
                    : 'Document attached'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.pop(
                    context,
                    VehicleDocument(
                      type: _type,
                      name: _name.text.trim(),
                      number: _number.text.trim(),
                      expiration: _expiration,
                      filePath: _filePath,
                    ),
                  );
                },
                child: const Text('Add document'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
