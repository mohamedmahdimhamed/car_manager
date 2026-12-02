import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/toast.dart';
import '../domain/expense.dart';
import 'expense_form_page.dart';

class ExpenseDetailPage extends StatelessWidget {
  const ExpenseDetailPage(
      {super.key, required this.deps, required this.expenseId});

  final AppDeps deps;
  final String expenseId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: deps.expenses,
      builder: (context, _) {
        final matches =
            deps.expenses.items.where((expense) => expense.id == expenseId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Expense not found')),
          );
        }

        final expense = matches.first;
        final dateFormat = DateFormat.yMMMd();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense details'),
            actions: [
              IconButton(
                tooltip: 'Edit expense',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final updated = await Navigator.push<Expense>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpenseFormPage(
                        deps: deps,
                        expense: expense,
                      ),
                    ),
                  );
                  if (updated != null) {
                    await deps.expenses.save(updated);
                    if (context.mounted) showToast(context, 'Expense saved');
                  }
                },
              ),
              IconButton(
                tooltip: 'Delete expense',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete expense?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await deps.expenses.remove(expense.id);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(expense.description,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(expense.amount.toStringAsFixed(2),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      Text(expenseCategoryLabel(expense.category)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    _DetailRow('Date', dateFormat.format(expense.date)),
                    _DetailRow(
                        'Vehicle',
                        expense.vehicleName.isEmpty
                            ? 'No vehicle'
                            : expense.vehicleName),
                    _DetailRow(
                        'Category', expenseCategoryLabel(expense.category)),
                    _DetailRow('Supplier', expense.supplier),
                    _DetailRow('Payment method',
                        expensePaymentMethodLabel(expense.paymentMethod)),
                    _DetailRow(
                        'Document',
                        expense.documentPath == null
                            ? 'No document'
                            : 'Document attached'),
                    _DetailRow('Notes', expense.notes),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 130,
              child: Text(label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
            Expanded(
                child: Text(value.isEmpty ? '-' : value,
                    textAlign: TextAlign.end)),
          ],
        ),
      );
}
