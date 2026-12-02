import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/domain/crud.dart';
import '../domain/expense.dart';

class ExpenseRepository extends CrudRepository<Expense> {
  ExpenseRepository(this._preferences) : _key = 'expenses';

  final SharedPreferences _preferences;
  final String _key;

  List<Expense> _read() {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .map((item) => _expenseFromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _write(List<Expense> expenses) async {
    await _preferences.setString(
      _key,
      jsonEncode(expenses.map(_expenseToMap).toList()),
    );
  }

  @override
  Future<List<Expense>> getAll() async {
    final expenses = _read();
    expenses.sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }

  @override
  Future<void> save(Expense item) async {
    final expenses = _read();
    final index = expenses.indexWhere((expense) => expense.id == item.id);
    if (index >= 0) {
      expenses[index] = item;
    } else {
      expenses.add(item);
    }
    await _write(expenses);
  }

  @override
  Future<void> delete(String id) async {
    await _write(_read()..removeWhere((expense) => expense.id == id));
  }

  Future<List<Expense>> search({
    String? query,
    ExpenseCategory? category,
    String? vehicle,
    DateTime? from,
    DateTime? to,
  }) async {
    var expenses = _read();

    if (category != null) {
      expenses =
          expenses.where((expense) => expense.category == category).toList();
    }
    if (vehicle != null && vehicle.trim().isNotEmpty) {
      final value = vehicle.toLowerCase().trim();
      expenses = expenses
          .where((expense) =>
              expense.vehicleName.toLowerCase().contains(value) ||
              expense.vehicleId == vehicle)
          .toList();
    }
    if (query != null && query.trim().isNotEmpty) {
      final value = query.toLowerCase().trim();
      expenses = expenses
          .where((expense) =>
              expense.description.toLowerCase().contains(value) ||
              expense.supplier.toLowerCase().contains(value))
          .toList();
    }
    if (from != null) {
      expenses = expenses
          .where((expense) =>
              !expense.date.isBefore(DateTime(from.year, from.month, from.day)))
          .toList();
    }
    if (to != null) {
      expenses = expenses
          .where((expense) => !expense.date
              .isAfter(DateTime(to.year, to.month, to.day, 23, 59)))
          .toList();
    }

    expenses.sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }
}

Expense _expenseFromMap(Map<String, dynamic> map) => Expense(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      vehicleId: map['vehicleId'] as String? ?? '',
      vehicleName: map['vehicleName'] as String? ?? '',
      category: ExpenseCategory.values.byName(map['category'] as String),
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      supplier: map['supplier'] as String? ?? '',
      paymentMethod: ExpensePaymentMethod.values
          .byName(map['paymentMethod'] as String? ?? 'cash'),
      documentPath: map['documentPath'] as String?,
      notes: map['notes'] as String? ?? '',
    );

Map<String, dynamic> _expenseToMap(Expense expense) => {
      'id': expense.id,
      'date': expense.date.toIso8601String(),
      'vehicleId': expense.vehicleId,
      'vehicleName': expense.vehicleName,
      'category': expense.category.name,
      'description': expense.description,
      'amount': expense.amount,
      'supplier': expense.supplier,
      'paymentMethod': expense.paymentMethod.name,
      'documentPath': expense.documentPath,
      'notes': expense.notes,
    };
