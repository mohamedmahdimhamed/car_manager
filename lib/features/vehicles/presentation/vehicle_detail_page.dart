import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/toast.dart';
import '../../repairs/domain/repair.dart';
import '../domain/vehicle.dart';
import 'vehicle_form_page.dart';

class VehicleDetailPage extends StatelessWidget {
  const VehicleDetailPage(
      {super.key, required this.deps, required this.vehicleId});

  final AppDeps deps;
  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        deps.vehicles,
        deps.service,
        deps.fuel,
        deps.repairs,
      ]),
      builder: (context, _) {
        final match = deps.vehicles.items.where((item) => item.id == vehicleId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Vehicle not found')),
          );
        }

        final vehicle = match.first;
        final maintenance = deps.service.items
            .where((item) => item.id.isNotEmpty)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final fuel = deps.fuel.items
            .where((item) => item.id.isNotEmpty)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final matchingRepairs = deps.repairs.items
            .where((repair) =>
                repair.registration.toLowerCase() ==
                    vehicle.registrationNumber.toLowerCase() ||
                repair.vehicleName
                    .toLowerCase()
                    .contains(vehicle.brand.toLowerCase()))
            .toList()
          ..sort((a, b) => b.repairDate.compareTo(a.repairDate));
        final dateFormat = DateFormat.yMMMd();

        return Scaffold(
          appBar: AppBar(
            title: Text(vehicle.displayName),
            actions: [
              IconButton(
                tooltip: 'Edit vehicle',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final updated = await Navigator.push<Vehicle>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => VehicleFormPage(vehicle: vehicle)),
                  );
                  if (updated != null) {
                    await deps.vehicles.save(updated);
                    if (context.mounted) showToast(context, 'Vehicle saved');
                  }
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'archive') {
                    await deps.vehicles.remove(vehicle.id);
                    if (context.mounted) {
                      showToast(context, 'Vehicle archived');
                      Navigator.pop(context);
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'archive', child: Text('Archive vehicle')),
                ],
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
                      Row(children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.directions_car_filled,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                              size: 32),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(vehicle.displayName,
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              Text(vehicle.registrationNumber),
                              Text(
                                  '${vehicle.category} · ${fuelTypeLabel(vehicle.fuelType)}'),
                            ],
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        _Chip(vehicleStatusLabel(vehicle.status), Icons.circle),
                        _Chip('${vehicle.currentMileage} km',
                            Icons.speed_outlined),
                        _Chip('${vehicle.manufacturingYear}',
                            Icons.calendar_today_outlined),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'General and technical information',
                children: [
                  _InfoRow('Registration', vehicle.registrationNumber),
                  _InfoRow('VIN / chassis', vehicle.vin),
                  _InfoRow('Color', vehicle.color),
                  _InfoRow(
                      'Engine capacity',
                      vehicle.engineCapacity == null
                          ? '-'
                          : '${vehicle.engineCapacity} cc'),
                  _InfoRow(
                      'Horsepower',
                      vehicle.horsepower == null
                          ? '-'
                          : '${vehicle.horsepower} hp'),
                  _InfoRow(
                      'Transmission', transmissionLabel(vehicle.transmission)),
                  _InfoRow(
                      'Maximum authorized weight',
                      vehicle.maximumAuthorizedWeight == null
                          ? '-'
                          : '${vehicle.maximumAuthorizedWeight} kg'),
                  _InfoRow(
                      'Empty weight',
                      vehicle.emptyWeight == null
                          ? '-'
                          : '${vehicle.emptyWeight} kg'),
                  _InfoRow('Seats', vehicle.seats?.toString() ?? '-'),
                  _InfoRow(
                      'Fuel tank',
                      vehicle.fuelTankCapacity == null
                          ? '-'
                          : '${vehicle.fuelTankCapacity} L'),
                ],
              ),
              _Section(
                title: 'Document alerts',
                children: vehicle.documents.isEmpty
                    ? [const Text('No documents registered.')]
                    : vehicle.documents.map((document) {
                        final expiration = document.expiration;
                        final isExpired = expiration != null &&
                            expiration.isBefore(DateTime.now());
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              isExpired
                                  ? Icons.error_outline
                                  : Icons.description_outlined,
                              color: isExpired
                                  ? Theme.of(context).colorScheme.error
                                  : null,
                            ),
                            title: Text(document.name),
                            subtitle: Text(expiration == null
                                ? document.type
                                : '${document.type} · Expires ${dateFormat.format(expiration)}'),
                          ),
                        );
                      }).toList(),
              ),
              _Section(
                title: 'Maintenance history',
                children: maintenance.isEmpty
                    ? [const Text('No maintenance records.')]
                    : maintenance
                        .take(10)
                        .map((record) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(record.title),
                                subtitle: Text(
                                    '${dateFormat.format(record.date)} · ${record.odometer} km'),
                                trailing: Text(record.cost.toStringAsFixed(2)),
                              ),
                            ))
                        .toList(),
              ),
              _Section(
                title: 'Fuel consumption history',
                children: fuel.isEmpty
                    ? [const Text('No fuel records.')]
                    : fuel
                        .take(10)
                        .map((record) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(record.station.isEmpty
                                    ? 'Fuel fill-up'
                                    : record.station),
                                subtitle: Text(
                                    '${dateFormat.format(record.date)} · ${record.odometer} km'),
                                trailing: Text(
                                    '${record.liters.toStringAsFixed(1)} L'),
                              ),
                            ))
                        .toList(),
              ),
              _Section(
                title: 'Repair history',
                children: matchingRepairs.isEmpty
                    ? [const Text('No repair records.')]
                    : matchingRepairs
                        .take(10)
                        .map((repair) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(repair.problem),
                                subtitle: Text(
                                    '${dateFormat.format(repair.repairDate)} · ${repairCategoryLabel(repair.category)}'),
                                trailing:
                                    Text(repair.finalCost.toStringAsFixed(2)),
                              ),
                            ))
                        .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: children),
              ),
            ),
          ],
        ),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Text(label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
            Expanded(child: Text(value, textAlign: TextAlign.end)),
          ],
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.icon);
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Chip(
        avatar: Icon(icon, size: 14),
        label: Text(label),
      );
}
