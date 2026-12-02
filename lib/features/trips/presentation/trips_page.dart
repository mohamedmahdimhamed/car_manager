import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/domain/crud.dart';
import '../../../core/presentation/crud_controller.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../core/presentation/form_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../clients/domain/client.dart';
import '../domain/trip.dart';
import 'payment_chip.dart';
import 'trip_map_picker_page.dart';

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

Widget tripsPage(
  CrudController<Trip> trips,
  CrudController<Client> clients, {
  required void Function(BuildContext) onOpenClients,
}) =>
    _TripsPage(
      trips: trips,
      clients: clients,
      onOpenClients: onOpenClients,
    );

class _TripsPage extends StatefulWidget {
  const _TripsPage({
    required this.trips,
    required this.clients,
    required this.onOpenClients,
  });

  final CrudController<Trip> trips;
  final CrudController<Client> clients;
  final void Function(BuildContext) onOpenClients;

  @override
  State<_TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<_TripsPage> {
  static const _allClients = 'all';
  static const _noClient = 'none';
  String _selectedClient = _allClients;

  String _clientKey(Trip trip) {
    final registered = widget.clients.items.where((c) => c.id == trip.clientId);
    if (registered.isNotEmpty) return 'client:${registered.first.id}';
    final name = trip.clientName?.trim() ?? '';
    return name.isEmpty ? _noClient : 'manual:${name.toLowerCase()}';
  }

  String _clientName(Trip trip) {
    final registered = widget.clients.items.where((c) => c.id == trip.clientId);
    if (registered.isNotEmpty) return registered.first.name;
    return trip.clientName?.trim() ?? '';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([widget.clients, widget.trips]),
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          final clientOptions = <String, String>{
            _allClients: l10n.allClients,
            _noClient: l10n.noClient,
            for (final client in widget.clients.items)
              'client:${client.id}': client.name,
          };
          for (final trip in widget.trips.items) {
            final name = _clientName(trip);
            if (name.isNotEmpty && _clientKey(trip).startsWith('manual:')) {
              clientOptions.putIfAbsent(_clientKey(trip), () => name);
            }
          }
          final selected = clientOptions.containsKey(_selectedClient)
              ? _selectedClient
              : _allClients;

          return CrudPage<Trip>(
            title: l10n.trips,
            icon: Icons.route_outlined,
            emptyText: l10n.noTrips,
            controller: widget.trips,
            itemsFilter: (items) => selected == _allClients
                ? items
                : items.where((trip) => _clientKey(trip) == selected).toList(),
            filteredEmptyText: l10n.noTripsForSelectedClient,
            listHeaderBuilder: (context) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                value: selected,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.filterByClient,
                  prefixIcon: const Icon(Icons.filter_list),
                ),
                items: [
                  for (final entry in clientOptions.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _selectedClient = value ?? _allClients),
              ),
            ),
            actionsBuilder: (ctx) => [
              IconButton(
                tooltip: l10n.clients,
                icon: const Icon(Icons.business_center_outlined),
                onPressed: () => widget.onOpenClients(ctx),
              ),
            ],
            titleOf: (trip) => '${trip.from} → ${trip.to}',
            subtitleOf: (trip) => [
              DateFormat.yMMMd(l10n.localeName).format(trip.date),
              if (_clientName(trip).isNotEmpty) _clientName(trip),
              if (trip.driver.isNotEmpty) trip.driver,
            ].join('  ·  '),
            trailingBuilder: (ctx, trip) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.kilometers(trip.distanceKm.toStringAsFixed(0)),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (trip.fee != null) ...[
                  Text(
                    trip.fee!.toStringAsFixed(0),
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  PaymentChip(
                    paid: trip.paid,
                    onTap: () => togglePaid(ctx, widget.trips, trip),
                  ),
                ],
              ],
            ),
            onForm: (ctx, trip) async {
              final v = await showFormSheet(
                ctx,
                title: trip == null ? l10n.newTrip : l10n.editTrip,
                fields: [
                  Field('date', l10n.date, date: true),
                  Field(
                    'clientName',
                    l10n.clientName,
                    required: false,
                    suggestions: {
                      for (final client in widget.clients.items)
                        client.id: client.name,
                    },
                  ),
                  Field('from', l10n.from),
                  Field('to', l10n.to),
                  Field(
                    'km',
                    l10n.distanceKm,
                    type: numType,
                    actionLabel: l10n.calculateDistanceOnMap,
                    actionIcon: Icons.map_outlined,
                    onAction: (context, _) async {
                      final result = await Navigator.push<TripMapResult>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TripMapPickerPage(),
                        ),
                      );
                      if (result == null) return null;
                      return {
                        'from': result.from,
                        'to': result.to,
                        'km': result.distanceKm.toStringAsFixed(2),
                      };
                    },
                  ),
                  Field('fee', l10n.feeBilled, type: numType, required: false),
                  Field(
                    'paid',
                    l10n.payment,
                    required: false,
                    options: {'0': l10n.unpaid, '1': l10n.paid},
                  ),
                  Field('driver', l10n.driver, required: false),
                ],
                initial: trip == null
                    ? {'date': _iso(DateTime.now()), 'paid': '0'}
                    : {
                        'date': _iso(trip.date),
                        'clientName': _clientName(trip),
                        'from': trip.from,
                        'to': trip.to,
                        'km': '${trip.distanceKm}',
                        'fee': trip.fee == null ? '' : '${trip.fee}',
                        'paid': trip.paid ? '1' : '0',
                        'driver': trip.driver,
                      },
              );
              if (v == null) return null;

              final enteredName = v['clientName']!.trim();
              final matchingClient = widget.clients.items
                  .where((client) =>
                      client.name.trim().toLowerCase() ==
                      enteredName.toLowerCase())
                  .firstOrNull;
              return Trip(
                id: trip?.id ?? newId(),
                date: DateTime.parse(v['date']!),
                from: v['from']!,
                to: v['to']!,
                distanceKm: dbl(v['km']!),
                driver: v['driver']!,
                clientId: matchingClient?.id,
                clientName: enteredName.isEmpty ? null : enteredName,
                fee: v['fee']!.isEmpty ? null : dbl(v['fee']!),
                paid: v['paid'] == '1',
              );
            },
          );
        },
      );
}
