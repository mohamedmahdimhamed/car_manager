import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/di.dart';
import '../../../core/domain/crud.dart';
import '../domain/expense.dart';

class ExpenseFormPage extends StatefulWidget {
  const ExpenseFormPage({super.key, required this.deps, this.expense});

  final AppDeps deps;
  final Expense? expense;

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _amount;
  late final TextEditingController _supplier;
  late final TextEditingController _notes;

  DateTime _date = DateTime.now();
  String _vehicleId = '';
  String _vehicleName = '';
  ExpenseCategory _category = ExpenseCategory.other;
  ExpensePaymentMethod _paymentMethod = ExpensePaymentMethod.cash;
  String? _documentPath;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _description = TextEditingController(text: expense?.description ?? '');
    _amount = TextEditingController(text: expense?.amount.toString() ?? '');
    _supplier = TextEditingController(text: expense?.supplier ?? '');
    _notes = TextEditingController(text: expense?.notes ?? '');

    if (expense != null) {
      _date = expense.date;
      _vehicleId = expense.vehicleId;
      _vehicleName = expense.vehicleName;
      _category = expense.category;
      _paymentMethod = expense.paymentMethod;
      _documentPath = expense.documentPath;
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _supplier.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles();
    final path = result?.files.singleOrNull?.path;
    if (path != null) setState(() => _documentPath = path);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amount.text.replaceAll(',', '.'));
    if (amount == null || amount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }

    Navigator.pop(
      context,
      Expense(
        id: widget.expense?.id ?? newId(),
        date: _date,
        vehicleId: _vehicleId,
        vehicleName: _vehicleName,
        category: _category,
        description: _description.text.trim(),
        amount: amount,
        supplier: _supplier.text.trim(),
        paymentMethod: _paymentMethod,
        documentPath: _documentPath,
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = widget.deps.vehicles.items
        .where((vehicle) => !vehicle.isArchived)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add expense' : 'Edit expense'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Date: ${_date.toIso8601String().substring(0, 10)}'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _vehicleId.isEmpty ? null : _vehicleId,
              decoration: const InputDecoration(labelText: 'Vehicle'),
              items: vehicles
                  .map((vehicle) => DropdownMenuItem(
                        value: vehicle.id,
                        child: Text(
                            '${vehicle.displayName} · ${vehicle.registrationNumber}'),
                      ))
                  .toList(),
              onChanged: (value) {
                final vehicle =
                    vehicles.where((item) => item.id == value).firstOrNull;
                setState(() {
                  _vehicleId = value ?? '';
                  _vehicleName = vehicle?.displayName ?? '';
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExpenseCategory>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: ExpenseCategory.values
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(expenseCategoryLabel(category)),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Required';
                final amount = double.tryParse(value.replaceAll(',', '.'));
                if (amount == null || amount < 0) return 'Invalid amount';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _supplier,
              decoration: const InputDecoration(labelText: 'Supplier'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExpensePaymentMethod>(
              value: _paymentMethod,
              decoration: const InputDecoration(labelText: 'Payment method'),
              items: ExpensePaymentMethod.values
                  .map((method) => DropdownMenuItem(
                        value: method,
                        child: Text(expensePaymentMethodLabel(method)),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _paymentMethod = value!),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDocument,
              icon: const Icon(Icons.attach_file),
              label: Text(_documentPath == null
                  ? 'Attach supporting document'
                  : 'Supporting document attached'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
      ),
    );
  }
}
