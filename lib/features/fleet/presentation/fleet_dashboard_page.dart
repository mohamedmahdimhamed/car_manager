import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/app_card.dart';
import '../../../core/presentation/drawer_menu_button.dart';
import '../../expenses/domain/expense.dart';
import '../../vehicles/domain/vehicle.dart';
import '../domain/fleet_insights.dart';

class FleetDashboardPage extends StatefulWidget {
  const FleetDashboardPage(this.deps, {super.key});

  final AppDeps deps;

  @override
  State<FleetDashboardPage> createState() => _FleetDashboardPageState();
}

class _FleetDashboardPageState extends State<FleetDashboardPage> {
  DateTimeRange? _range;
  String? _vehicleId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: drawerMenuButton(context),
        title: const Text('Fleet Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Date filter',
            icon: const Icon(Icons.date_range),
            onPressed: _pickRange,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.deps.vehicles,
          widget.deps.fuel,
          widget.deps.service,
          widget.deps.repairs,
          widget.deps.expenses,
          widget.deps.trips,
        ]),
        builder: (context, _) {
          var vehicles = widget.deps.vehicles.items;
          if (_vehicleId != null) {
            vehicles =
                vehicles.where((vehicle) => vehicle.id == _vehicleId).toList();
          }

          final snapshot = const BuildFleetSnapshot()(
            vehicles: vehicles,
            fuel: widget.deps.fuel.items,
            services: widget.deps.service.items,
            repairs: widget.deps.repairs.items,
            expenses: widget.deps.expenses.items,
            trips: widget.deps.trips.items,
            range: _range == null
                ? null
                : DateTimeRangeFilter(_range!.start, _range!.end),
          );

          return LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _FilterBar(
                  range: _range,
                  vehicleId: _vehicleId,
                  vehicles: widget.deps.vehicles.items,
                  onVehicleChanged: (value) =>
                      setState(() => _vehicleId = value),
                  onClearRange: () => setState(() => _range = null),
                  onPickRange: _pickRange,
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: wide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: wide ? 1.75 : 1.35,
                  children: [
                    _KpiCard(
                        'Total vehicles',
                        snapshot.totalVehicles.toString(),
                        Icons.directions_car_outlined,
                        colorScheme.primary),
                    _KpiCard(
                        'Active vehicles',
                        snapshot.activeVehicles.toString(),
                        Icons.check_circle_outline,
                        Colors.green),
                    _KpiCard(
                        'Under repair',
                        snapshot.vehiclesUnderRepair.toString(),
                        Icons.build_circle_outlined,
                        Colors.orange),
                    _KpiCard(
                        'Maintenance cost',
                        snapshot.maintenanceCost.toStringAsFixed(2),
                        Icons.handyman_outlined,
                        Colors.deepOrange),
                    _KpiCard(
                        'Fuel expenses',
                        snapshot.fuelCost.toStringAsFixed(2),
                        Icons.local_gas_station_outlined,
                        Colors.blue),
                    _KpiCard(
                        'Monthly expenses',
                        snapshot.monthlyExpenses.toStringAsFixed(2),
                        Icons.account_balance_wallet_outlined,
                        Colors.purple),
                    _KpiCard(
                        'Revenue',
                        snapshot.totalRevenue.toStringAsFixed(2),
                        Icons.payments_outlined,
                        Colors.teal),
                    _KpiCard(
                        'Unpaid invoices',
                        snapshot.unpaidInvoices.toStringAsFixed(2),
                        Icons.receipt_long_outlined,
                        Colors.red),
                  ],
                ),
                const SizedBox(height: 16),
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: _MonthlyCostChart(snapshot.monthlyCosts)),
                    const SizedBox(width: 12),
                    Expanded(child: _FuelChart(snapshot.fuelByMonth)),
                  ])
                else ...[
                  _MonthlyCostChart(snapshot.monthlyCosts),
                  const SizedBox(height: 12),
                  _FuelChart(snapshot.fuelByMonth),
                ],
                const SizedBox(height: 12),
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: _CategoryChart(snapshot.categoryCosts)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _OperatingCostChart(
                            snapshot.vehicleOperatingCosts)),
                  ])
                else ...[
                  _CategoryChart(snapshot.categoryCosts),
                  const SizedBox(height: 12),
                  _OperatingCostChart(snapshot.vehicleOperatingCosts),
                ],
                const SizedBox(height: 16),
                if (snapshot.alerts.isNotEmpty) ...[
                  Text('Alerts',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final alert in snapshot.alerts.take(8))
                    _AlertTile(alert),
                  const SizedBox(height: 8),
                ],
                if (snapshot.insights.isNotEmpty) ...[
                  Text('Intelligent insights',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final insight in snapshot.insights)
                    _InsightTile(insight),
                ],
              ],
            );
          });
        },
      ),
    );
  }

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (range != null) setState(() => _range = range);
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.range,
    required this.vehicleId,
    required this.vehicles,
    required this.onVehicleChanged,
    required this.onClearRange,
    required this.onPickRange,
  });

  final DateTimeRange? range;
  final String? vehicleId;
  final List<Vehicle> vehicles;
  final ValueChanged<String?> onVehicleChanged;
  final VoidCallback onClearRange;
  final VoidCallback onPickRange;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        DropdownMenu<String>(
          width: 220,
          hintText: 'Vehicle',
          initialSelection: vehicleId,
          dropdownMenuEntries: [
            const DropdownMenuEntry(value: '', label: 'All vehicles'),
            for (final vehicle in vehicles
                .where((item) => item.status != VehicleStatus.archived))
              DropdownMenuEntry(
                value: vehicle.id,
                label: '${vehicle.displayName} · ${vehicle.registrationNumber}',
              ),
          ],
          onSelected: (value) => onVehicleChanged(
            value == null || value.isEmpty ? null : value,
          ),
        ),
        OutlinedButton.icon(
          onPressed: onPickRange,
          icon: const Icon(Icons.date_range),
          label: Text(range == null
              ? 'Date range'
              : '${DateFormat.MMMd().format(range!.start)} – ${DateFormat.MMMd().format(range!.end)}'),
        ),
        if (range != null)
          TextButton(onPressed: onClearRange, child: const Text('Clear')),
      ],
    );
  }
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
            FittedBox(
              child: Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      );
}

class _MonthlyCostChart extends StatelessWidget {
  const _MonthlyCostChart(this.values);
  final Map<DateTime, double> values;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Monthly expenses',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _BarChart(values, Theme.of(context).colorScheme.primary),
        ]),
      );
}

class _FuelChart extends StatelessWidget {
  const _FuelChart(this.values);
  final Map<DateTime, double> values;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Fuel consumption',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _BarChart(values, Colors.blue),
        ]),
      );
}

class _BarChart extends StatelessWidget {
  const _BarChart(this.values, this.color);
  final Map<DateTime, double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList();
    final max = entries.isEmpty
        ? 0.0
        : entries.map((entry) => entry.value).reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 180,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (final entry in entries)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child:
                  Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Text(entry.value == 0 ? '' : entry.value.toStringAsFixed(0),
                    style: const TextStyle(fontSize: 10)),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 28,
                  height: max == 0 ? 4 : 130 * (entry.value / max),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(DateFormat.MMM().format(entry.key),
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _CategoryChart extends StatelessWidget {
  const _CategoryChart(this.values);
  final Map<ExpenseCategory, double> values;

  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Expenses by category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          const Text('No expense data')
        else
          for (final entry in entries.take(8))
            _ProgressRow(
                expenseCategoryLabel(entry.key),
                entry.value,
                entries
                    .map((item) => item.value)
                    .reduce((a, b) => a > b ? a : b)),
      ]),
    );
  }
}

class _OperatingCostChart extends StatelessWidget {
  const _OperatingCostChart(this.values);
  final List<VehicleOperatingCost> values;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Most expensive vehicles',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (values.isEmpty)
            const Text('No operating cost data')
          else
            for (final item in values.take(5))
              _ProgressRow(item.vehicle.registrationNumber, item.total,
                  values.first.total),
        ]),
      );
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow(this.label, this.value, this.max);
  final String label;
  final double value;
  final double max;

  @override
  Widget build(BuildContext context) {
    final double ratio =
        max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(label, overflow: TextOverflow.ellipsis)),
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
      ]),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile(this.alert);
  final FleetAlert alert;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final critical = alert.severity >= 3;
    final color =
        critical ? colorScheme.errorContainer : colorScheme.tertiaryContainer;
    final foreground = critical
        ? colorScheme.onErrorContainer
        : colorScheme.onTertiaryContainer;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(critical ? Icons.error_outline : Icons.warning_amber_rounded,
            color: foreground),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(alert.title,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(alert.detail,
              style: TextStyle(color: foreground.withValues(alpha: 0.9))),
        ])),
      ]),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile(this.insight);
  final FleetInsight insight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = insight.severity >= 2
        ? colorScheme.primaryContainer
        : colorScheme.secondaryContainer;
    final foreground = insight.severity >= 2
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSecondaryContainer;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(Icons.auto_awesome_outlined, color: foreground),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(insight.title,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(insight.detail,
              style: TextStyle(color: foreground.withValues(alpha: 0.9))),
        ])),
      ]),
    );
  }
}
