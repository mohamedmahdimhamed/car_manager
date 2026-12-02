import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/app_card.dart';
import '../../fuel/domain/fuel_calculations.dart';
import '../domain/expense.dart';
import 'expense_detail_page.dart';
import 'expense_form_page.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage(this.deps, {super.key});

  final AppDeps deps;

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  ExpenseCategory? _category;
  String? _vehicleId;
  DateTimeRange? _range;
  String _query = '';

  final _calculations = const FuelCalculations();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fuel & Expenses'),
        actions: [
          IconButton(
            tooltip: 'Add expense',
            icon: const Icon(Icons.add),
            onPressed: () async {
              final expense = await Navigator.push<Expense>(
                context,
                MaterialPageRoute(
                    builder: (_) => ExpenseFormPage(deps: widget.deps)),
              );
              if (expense != null) await widget.deps.expenses.save(expense);
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.deps.expenses, widget.deps.fuel]),
        builder: (context, _) {
          var expenses = [...widget.deps.expenses.items];
          if (_category != null) {
            expenses =
                expenses.where((item) => item.category == _category).toList();
          }
          if (_vehicleId != null) {
            expenses =
                expenses.where((item) => item.vehicleId == _vehicleId).toList();
          }
          if (_range != null) {
            expenses = expenses
                .where((item) =>
                    !item.date.isBefore(_range!.start) &&
                    !item.date
                        .isAfter(_range!.end.add(const Duration(days: 1))))
                .toList();
          }
          if (_query.trim().isNotEmpty) {
            final value = _query.toLowerCase().trim();
            expenses = expenses
                .where((item) =>
                    item.description.toLowerCase().contains(value) ||
                    item.supplier.toLowerCase().contains(value))
                .toList();
          }

          final fuel = widget.deps.fuel.items;
          final allExpenses = widget.deps.expenses.items;
          final totalFuel = _calculations.totalFuelCost(fuel);
          final totalExpenses = _calculations.totalExpenses(fuel, allExpenses);
          final averageConsumption = _calculations.averageConsumption(fuel);
          final costPerKm = _calculations.costPerKilometer(fuel, 0);
          final monthlyFuel = _calculations.monthlyFuelCost(fuel);
          final monthlyExpenses = _calculations.monthlyExpenses(allExpenses);
          final categoryTotals = _calculations.expensesByCategory(allExpenses);

          return LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                GridView.count(
                  crossAxisCount: wide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: wide ? 1.8 : 1.45,
                  children: [
                    _KpiCard(
                        'Total expenses',
                        totalExpenses.toStringAsFixed(2),
                        Icons.account_balance_wallet_outlined,
                        colorScheme.primary),
                    _KpiCard('Fuel cost', totalFuel.toStringAsFixed(2),
                        Icons.local_gas_station_outlined, Colors.orange),
                    _KpiCard(
                        'Average consumption',
                        averageConsumption == null
                            ? '—'
                            : '${averageConsumption.toStringAsFixed(1)} L/100km',
                        Icons.speed_outlined,
                        Colors.teal),
                    _KpiCard(
                        'Cost per km',
                        costPerKm == null ? '—' : costPerKm.toStringAsFixed(2),
                        Icons.route_outlined,
                        Colors.blue),
                  ],
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Monthly financial summary',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      if (monthlyFuel.isEmpty && monthlyExpenses.isEmpty)
                        const Text('No financial data yet.')
                      else
                        _MonthlyChart(monthlyFuel, monthlyExpenses),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Expenses by category',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      if (categoryTotals.isEmpty)
                        const Text('No expenses registered.')
                      else
                        for (final entry in categoryTotals.entries)
                          _CategoryRow(
                            label: expenseCategoryLabel(entry.key),
                            value: entry.value,
                            max: categoryTotals.values
                                .reduce((a, b) => a > b ? a : b),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search expense or supplier',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    DropdownMenu<String>(
                      width: wide ? 240 : 180,
                      hintText: 'Vehicle',
                      initialSelection: _vehicleId,
                      dropdownMenuEntries: [
                        const DropdownMenuEntry(
                            value: '', label: 'All vehicles'),
                        for (final vehicle in widget.deps.vehicles.items
                            .where((vehicle) => !vehicle.isArchived))
                          DropdownMenuEntry(
                              value: vehicle.id, label: vehicle.displayName),
                      ],
                      onSelected: (value) => setState(() => _vehicleId =
                          value == null || value.isEmpty ? null : value),
                    ),
                    DropdownMenu<ExpenseCategory>(
                      width: wide ? 220 : 180,
                      hintText: 'Category',
                      dropdownMenuEntries: ExpenseCategory.values
                          .map((category) => DropdownMenuEntry(
                              value: category,
                              label: expenseCategoryLabel(category)))
                          .toList(),
                      onSelected: (value) => setState(() => _category = value),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final range = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (range != null) setState(() => _range = range);
                      },
                      icon: const Icon(Icons.date_range),
                      label: Text(_range == null
                          ? 'Date range'
                          : '${DateFormat.MMMd().format(_range!.start)} – ${DateFormat.MMMd().format(_range!.end)}'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (expenses.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: Text('No expenses found')),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: expenses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final expense = expenses[index];
                      return AppCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExpenseDetailPage(
                              deps: widget.deps,
                              expenseId: expense.id,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorScheme.primaryContainer,
                              child: Icon(_categoryIcon(expense.category),
                                  color: colorScheme.onPrimaryContainer),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(expense.description,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(
                                      '${expenseCategoryLabel(expense.category)} · ${expense.vehicleName.isEmpty ? 'No vehicle' : expense.vehicleName}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(expense.amount.toStringAsFixed(2),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                Text(DateFormat.MMMd().format(expense.date),
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            );
          });
        },
      ),
    );
  }

  IconData _categoryIcon(ExpenseCategory category) => switch (category) {
        ExpenseCategory.fuel => Icons.local_gas_station_outlined,
        ExpenseCategory.repairs => Icons.build_outlined,
        ExpenseCategory.maintenance => Icons.handyman_outlined,
        ExpenseCategory.insurance => Icons.shield_outlined,
        ExpenseCategory.taxes => Icons.receipt_long_outlined,
        ExpenseCategory.tires => Icons.tire_repair_outlined,
        ExpenseCategory.spareParts => Icons.settings_outlined,
        ExpenseCategory.washing => Icons.local_car_wash_outlined,
        ExpenseCategory.tolls => Icons.toll_outlined,
        ExpenseCategory.other => Icons.more_horiz,
      };
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow(
      {required this.label, required this.value, required this.max});
  final String label;
  final double value;
  final double max;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : value / max;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label),
            Text(value.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart(this.fuel, this.expenses);
  final Map<DateTime, double> fuel;
  final Map<DateTime, double> expenses;

  @override
  Widget build(BuildContext context) {
    final months = <DateTime>{...fuel.keys, ...expenses.keys}.toList()..sort();
    if (months.isEmpty) return const Text('No financial data yet.');

    final max = [
      for (final month in months) fuel[month] ?? 0,
      for (final month in months) expenses[month] ?? 0,
    ].reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final month in months.take(6))
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 14,
                          height:
                              max == 0 ? 4 : 130 * ((fuel[month] ?? 0) / max),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 14,
                          height: max == 0
                              ? 4
                              : 130 * ((expenses[month] ?? 0) / max),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.tertiary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(DateFormat.MMM().format(month),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
