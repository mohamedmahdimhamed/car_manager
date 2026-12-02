import 'package:flutter/material.dart';

import '../../../core/di.dart';
import '../../../core/presentation/app_card.dart';
import '../../../core/presentation/drawer_menu_button.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_calculations.dart';
import 'vehicle_form_page.dart';
import 'vehicle_detail_page.dart';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage(this.deps, {super.key});

  final AppDeps deps;

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  String _query = '';
  VehicleStatus? _status;
  FuelType? _fuelType;

  final _calculations = const VehicleCalculations();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: drawerMenuButton(context),
        title: const Text('Vehicles'),
        actions: [
          IconButton(
            tooltip: 'Add vehicle',
            icon: const Icon(Icons.add),
            onPressed: () async {
              final vehicle = await Navigator.push<Vehicle>(
                context,
                MaterialPageRoute(builder: (_) => VehicleFormPage()),
              );
              if (vehicle != null) await widget.deps.vehicles.save(vehicle);
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.deps.vehicles,
        builder: (context, _) {
          final vehicles = _calculations.searchAndFilter(
            widget.deps.vehicles.items,
            query: _query,
            status: _status,
            fuelType: _fuelType,
          );
          final alerts = _calculations.documentAlerts(
            widget.deps.vehicles.items,
            DateTime.now(),
          );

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
                        'Total vehicles',
                        '${widget.deps.vehicles.items.where((v) => !v.isArchived).length}',
                        Icons.directions_car_outlined,
                        colorScheme.primary),
                    _KpiCard(
                        'Active',
                        '${_calculations.countByStatus(widget.deps.vehicles.items, VehicleStatus.active)}',
                        Icons.check_circle_outline,
                        Colors.green),
                    _KpiCard(
                        'Maintenance',
                        '${_calculations.countByStatus(widget.deps.vehicles.items, VehicleStatus.maintenance)}',
                        Icons.build_circle_outlined,
                        Colors.orange),
                    _KpiCard('Document alerts', '${alerts.length}',
                        Icons.warning_amber_rounded, Colors.red),
                  ],
                ),
                if (alerts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Document alerts',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final alert in alerts.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded,
                                color: alert.severity ==
                                        VehicleAlertSeverity.expired
                                    ? colorScheme.error
                                    : Colors.orange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      '${alert.vehicle.displayName} · ${alert.document.name}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(_alertSubtitle(alert),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search vehicle, registration or VIN',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChip(
                        label: const Text('All statuses'),
                        selected: _status == null,
                        onSelected: (_) => setState(() => _status = null),
                      ),
                      const SizedBox(width: 8),
                      for (final status in VehicleStatus.values
                          .where((item) => item != VehicleStatus.archived)) ...[
                        FilterChip(
                          label: Text(vehicleStatusLabel(status)),
                          selected: _status == status,
                          onSelected: (_) => setState(() => _status = status),
                        ),
                        const SizedBox(width: 8),
                      ],
                      FilterChip(
                        label: const Text('All fuels'),
                        selected: _fuelType == null,
                        onSelected: (_) => setState(() => _fuelType = null),
                      ),
                      const SizedBox(width: 8),
                      for (final fuel in FuelType.values) ...[
                        FilterChip(
                          label: Text(fuelTypeLabel(fuel)),
                          selected: _fuelType == fuel,
                          onSelected: (_) => setState(() => _fuelType = fuel),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (vehicles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: Text('No vehicles found')),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: wide ? 2 : 1,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: wide ? 2.2 : 1.7,
                    ),
                    itemCount: vehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = vehicles[index];
                      return AppCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VehicleDetailPage(
                              deps: widget.deps,
                              vehicleId: vehicle.id,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: colorScheme.primaryContainer,
                                  child: Icon(Icons.directions_car_filled,
                                      color: colorScheme.onPrimaryContainer),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(vehicle.displayName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(vehicle.registrationNumber,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall),
                                    ],
                                  ),
                                ),
                                _StatusBadge(vehicle.status),
                              ],
                            ),
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              children: [
                                _VehicleMeta(Icons.calendar_today_outlined,
                                    '${vehicle.manufacturingYear}'),
                                _VehicleMeta(Icons.speed_outlined,
                                    '${vehicle.currentMileage} km'),
                                _VehicleMeta(Icons.local_gas_station_outlined,
                                    fuelTypeLabel(vehicle.fuelType)),
                                _VehicleMeta(
                                    Icons.category_outlined, vehicle.category),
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

  String _alertSubtitle(VehicleAlert alert) {
    final expiration = alert.document.expiration;
    if (expiration == null) return alert.document.name;
    if (alert.severity == VehicleAlertSeverity.expired) {
      return 'Expired on ${expiration.toIso8601String().substring(0, 10)}';
    }
    final days = expiration.difference(DateTime.now()).inDays;
    return 'Expires in $days day(s)';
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
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
  final VehicleStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      VehicleStatus.active => Colors.green,
      VehicleStatus.maintenance => Colors.orange,
      VehicleStatus.outOfService => Colors.red,
      VehicleStatus.archived => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(vehicleStatusLabel(status),
          style: TextStyle(
              color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }
}

class _VehicleMeta extends StatelessWidget {
  const _VehicleMeta(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}
