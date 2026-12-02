import 'package:flutter/material.dart';

import '../../../core/domain/crud.dart';
import '../domain/repair.dart';

class RepairFormPage extends StatefulWidget {
  const RepairFormPage({super.key, this.repair});

  final Repair? repair;

  @override
  State<RepairFormPage> createState() => _RepairFormPageState();
}

class _RepairFormPageState extends State<RepairFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _vehicle;
  late final TextEditingController _registration;
  late final TextEditingController _mileage;
  late final TextEditingController _problem;
  late final TextEditingController _diagnosis;
  late final TextEditingController _technician;
  late final TextEditingController _contact;
  late final TextEditingController _work;
  late final TextEditingController _duration;
  late final TextEditingController _hourlyRate;
  late final TextEditingController _expenses;
  late final TextEditingController _discount;
  late final TextEditingController _tax;
  late final TextEditingController _notes;

  RepairCategory _category = RepairCategory.mechanical;
  RepairStatus _status = RepairStatus.pending;
  RepairPaymentStatus _paymentStatus = RepairPaymentStatus.unpaid;
  DateTime _repairDate = DateTime.now();
  DateTime? _nextMaintenanceDate;
  final List<RepairMaterial> _materials = [];

  @override
  void initState() {
    super.initState();
    final repair = widget.repair;
    _vehicle = TextEditingController(text: repair?.vehicleName ?? '');
    _registration = TextEditingController(text: repair?.registration ?? '');
    _mileage = TextEditingController(text: repair?.mileage.toString() ?? '');
    _problem = TextEditingController(text: repair?.problem ?? '');
    _diagnosis = TextEditingController(text: repair?.diagnosis ?? '');
    _technician = TextEditingController(text: repair?.technicianName ?? '');
    _contact = TextEditingController(text: repair?.technicianContact ?? '');
    _work = TextEditingController(text: repair?.workDescription ?? '');
    _duration = TextEditingController(
        text: repair?.laborDurationHours.toString() ?? '');
    _hourlyRate =
        TextEditingController(text: repair?.hourlyRate.toString() ?? '');
    _expenses = TextEditingController(
        text: repair?.additionalExpenses.toString() ?? '0');
    _discount = TextEditingController(text: repair?.discount.toString() ?? '0');
    _tax = TextEditingController(text: repair?.taxPercent.toString() ?? '0');
    _notes = TextEditingController(text: repair?.notes ?? '');

    if (repair != null) {
      _category = repair.category;
      _status = repair.status;
      _paymentStatus = repair.paymentStatus;
      _repairDate = repair.repairDate;
      _nextMaintenanceDate = repair.nextMaintenanceDate;
      _materials.addAll(repair.materials);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _vehicle,
      _registration,
      _mileage,
      _problem,
      _diagnosis,
      _technician,
      _contact,
      _work,
      _duration,
      _hourlyRate,
      _expenses,
      _discount,
      _tax,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;

  Future<void> _pickDate(bool maintenance) async {
    final initial = maintenance
        ? (_nextMaintenanceDate ?? DateTime.now().add(const Duration(days: 30)))
        : _repairDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        if (maintenance) {
          _nextMaintenanceDate = date;
        } else {
          _repairDate = date;
        }
      });
    }
  }

  Future<void> _addMaterial() async {
    final material = await showModalBottomSheet<RepairMaterial>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _MaterialFormSheet(),
    );
    if (material != null) setState(() => _materials.add(material));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final repair = Repair(
      id: widget.repair?.id ?? newId(),
      vehicleName: _vehicle.text.trim(),
      registration: _registration.text.trim(),
      category: _category,
      repairDate: _repairDate,
      mileage: int.tryParse(_mileage.text.trim()) ?? 0,
      problem: _problem.text.trim(),
      diagnosis: _diagnosis.text.trim(),
      status: _status,
      technicianName: _technician.text.trim(),
      technicianContact: _contact.text.trim(),
      workDescription: _work.text.trim(),
      laborDurationHours: _number(_duration),
      hourlyRate: _number(_hourlyRate),
      materials: List<RepairMaterial>.from(_materials),
      additionalExpenses: _number(_expenses),
      discount: _number(_discount),
      taxPercent: _number(_tax),
      paymentStatus: _paymentStatus,
      notes: _notes.text.trim(),
      nextMaintenanceDate: _nextMaintenanceDate,
      beforePhotos: widget.repair?.beforePhotos ?? const [],
      afterPhotos: widget.repair?.afterPhotos ?? const [],
      documents: widget.repair?.documents ?? const [],
    );

    Navigator.pop(context, repair);
  }

  @override
  Widget build(BuildContext context) {
    final provisional = Repair(
      id: 'preview',
      vehicleName: '',
      registration: '',
      category: _category,
      repairDate: _repairDate,
      mileage: 0,
      problem: '',
      diagnosis: '',
      status: _status,
      technicianName: '',
      technicianContact: '',
      workDescription: '',
      laborDurationHours: _number(_duration),
      hourlyRate: _number(_hourlyRate),
      materials: _materials,
      additionalExpenses: _number(_expenses),
      discount: _number(_discount),
      taxPercent: _number(_tax),
      paymentStatus: _paymentStatus,
      notes: '',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.repair == null ? 'Create repair' : 'Edit repair'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _SectionTitle('General information'),
            _TextField(_vehicle, 'Vehicle', required: true),
            _TextField(_registration, 'Registration number', required: true),
            DropdownButtonFormField<RepairCategory>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Repair category'),
              items: RepairCategory.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(repairCategoryLabel(value)),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _pickDate(false),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                  'Repair date: ${_repairDate.toIso8601String().substring(0, 10)}'),
            ),
            const SizedBox(height: 12),
            _TextField(_mileage, 'Mileage at intervention',
                number: true, required: true),
            _TextField(_problem, 'Problem description',
                multiline: true, required: true),
            _TextField(_diagnosis, 'Diagnosis', multiline: true),
            DropdownButtonFormField<RepairStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Repair status'),
              items: RepairStatus.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(repairStatusLabel(value)),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _status = value!),
            ),
            const SizedBox(height: 20),
            _SectionTitle('Materials and spare parts'),
            if (_materials.isEmpty)
              const Text('No materials added.',
                  style: TextStyle(color: Colors.grey)),
            for (var i = 0; i < _materials.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(_materials[i].commonName),
                  subtitle: Text(
                      '${_materials[i].technicalName} · Qty ${_materials[i].quantity}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_materials[i].total.toStringAsFixed(2)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => _materials.removeAt(i)),
                      ),
                    ],
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _addMaterial,
              icon: const Icon(Icons.add),
              label: const Text('Add material'),
            ),
            const SizedBox(height: 20),
            _SectionTitle('Labor'),
            _TextField(_technician, 'Technician name'),
            _TextField(_contact, 'Technician contact'),
            _TextField(_work, 'Work description', multiline: true),
            Row(children: [
              Expanded(
                  child:
                      _TextField(_duration, 'Duration (hours)', number: true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _TextField(_hourlyRate, 'Hourly rate', number: true)),
            ]),
            const SizedBox(height: 20),
            _SectionTitle('Financial summary'),
            Row(children: [
              Expanded(
                  child: _TextField(_expenses, 'Additional expenses',
                      number: true)),
              const SizedBox(width: 12),
              Expanded(child: _TextField(_discount, 'Discount', number: true)),
            ]),
            _TextField(_tax, 'Tax (%)', number: true),
            DropdownButtonFormField<RepairPaymentStatus>(
              value: _paymentStatus,
              decoration: const InputDecoration(labelText: 'Payment status'),
              items: RepairPaymentStatus.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(repairPaymentStatusLabel(value)),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _paymentStatus = value!),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  _MoneyRow('Materials', provisional.materialsTotal),
                  _MoneyRow('Labor', provisional.laborTotal),
                  _MoneyRow(
                      'Additional expenses', provisional.additionalExpenses),
                  _MoneyRow('Tax', provisional.taxAmount),
                  const Divider(),
                  _MoneyRow('Final repair cost', provisional.finalCost,
                      emphasized: true),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            _SectionTitle('Additional information'),
            OutlinedButton.icon(
              onPressed: () => _pickDate(true),
              icon: const Icon(Icons.event_available_outlined),
              label: Text(_nextMaintenanceDate == null
                  ? 'Set next maintenance date'
                  : 'Next maintenance: ${_nextMaintenanceDate!.toIso8601String().substring(0, 10)}'),
            ),
            const SizedBox(height: 12),
            _TextField(_notes, 'Notes', multiline: true),
          ],
        ),
      ),
    );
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

class _TextField extends StatelessWidget {
  const _TextField(this.controller, this.label,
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
          validator: (value) =>
              required && (value == null || value.trim().isEmpty)
                  ? 'Required'
                  : null,
        ),
      );
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow(this.label, this.value, {this.emphasized = false});
  final String label;
  final double value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: emphasized
                    ? const TextStyle(fontWeight: FontWeight.w700)
                    : null),
            Text(value.toStringAsFixed(2),
                style: emphasized
                    ? Theme.of(context).textTheme.titleMedium
                    : null),
          ],
        ),
      );
}

class _MaterialFormSheet extends StatefulWidget {
  const _MaterialFormSheet();

  @override
  State<_MaterialFormSheet> createState() => _MaterialFormSheetState();
}

class _MaterialFormSheetState extends State<_MaterialFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _common = TextEditingController();
  final _technical = TextEditingController();
  final _reference = TextEditingController();
  final _brand = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _unitPrice = TextEditingController(text: '0');
  final _supplier = TextEditingController();
  final _warranty = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _common,
      _technical,
      _reference,
      _brand,
      _quantity,
      _unitPrice,
      _supplier,
      _warranty,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quantity = int.tryParse(_quantity.text) ?? 0;
    final unitPrice =
        double.tryParse(_unitPrice.text.replaceAll(',', '.')) ?? 0;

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
              Text('Add material',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _TextField(_common, 'Common name', required: true),
              _TextField(_technical, 'Technical name'),
              _TextField(_reference, 'Part reference / OEM number'),
              _TextField(_brand, 'Brand'),
              Row(children: [
                Expanded(
                    child: _TextField(_quantity, 'Quantity',
                        number: true, required: true)),
                const SizedBox(width: 12),
                Expanded(
                    child: _TextField(_unitPrice, 'Unit price',
                        number: true, required: true)),
              ]),
              _TextField(_supplier, 'Supplier'),
              _TextField(_warranty, 'Warranty information'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total price'),
                      Text(
                        (quantity * unitPrice).toStringAsFixed(2),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.pop(
                    context,
                    RepairMaterial(
                      id: newId(),
                      commonName: _common.text.trim(),
                      technicalName: _technical.text.trim(),
                      reference: _reference.text.trim(),
                      brand: _brand.text.trim(),
                      quantity: quantity,
                      unitPrice: unitPrice,
                      supplier: _supplier.text.trim(),
                      warranty: _warranty.text.trim(),
                    ),
                  );
                },
                child: const Text('Add material'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
