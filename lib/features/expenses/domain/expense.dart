import '../../../core/domain/crud.dart';

enum ExpenseCategory {
  fuel,
  repairs,
  maintenance,
  insurance,
  taxes,
  tires,
  spareParts,
  washing,
  tolls,
  other,
}

enum ExpensePaymentMethod { cash, card, bankTransfer, mobilePayment, other }

class Expense implements Entity {
  const Expense({
    required this.id,
    required this.date,
    required this.vehicleId,
    required this.vehicleName,
    required this.category,
    required this.description,
    required this.amount,
    required this.supplier,
    required this.paymentMethod,
    this.documentPath,
    this.notes = '',
  });

  @override
  final String id;
  final DateTime date;
  final String vehicleId;
  final String vehicleName;
  final ExpenseCategory category;
  final String description;
  final double amount;
  final String supplier;
  final ExpensePaymentMethod paymentMethod;
  final String? documentPath;
  final String notes;
}

String expenseCategoryLabel(ExpenseCategory category) => switch (category) {
      ExpenseCategory.fuel => 'Fuel',
      ExpenseCategory.repairs => 'Repairs',
      ExpenseCategory.maintenance => 'Maintenance',
      ExpenseCategory.insurance => 'Insurance',
      ExpenseCategory.taxes => 'Taxes',
      ExpenseCategory.tires => 'Tires',
      ExpenseCategory.spareParts => 'Spare parts',
      ExpenseCategory.washing => 'Washing',
      ExpenseCategory.tolls => 'Tolls',
      ExpenseCategory.other => 'Other expenses',
    };

String expensePaymentMethodLabel(ExpensePaymentMethod method) =>
    switch (method) {
      ExpensePaymentMethod.cash => 'Cash',
      ExpensePaymentMethod.card => 'Card',
      ExpensePaymentMethod.bankTransfer => 'Bank transfer',
      ExpensePaymentMethod.mobilePayment => 'Mobile payment',
      ExpensePaymentMethod.other => 'Other',
    };
